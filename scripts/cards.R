#!/usr/bin/env Rscript
# Drafted by LLM (2026-Dec), the card table: Scryfall + CubeCobra, one row per card (Scryfall oracle id).
#
#   Rscript scripts/cards.R
#
# Reads raw/scryfall_*.jsonl.gz (scripts/download_raw.sh), processed/cubes, export_index_to_oracle and
# metadatadict (scripts/convert_to_parquet.R) and ids/oid2.csv. Writes processed/cards.parquet and adds
# new cards to ids/oid2.csv.
#
# - Scryfall: text, types, legalities and ranks from oracle_cards (one object per card); first printing,
#   rarities and the cheapest copy from default_cards (every printing). DuckDB reads the gzipped JSON
#   Lines directly.
# - CubeCobra: `pop` = share of cubes that play the card, from the cube export; ELO, picks and cube count
#   from CubeCobra's own card stats (metadatadict, which lags: see the README status).
# - `oid2` = my short card id. ids/oid2.csv is append-only, so a card keeps its number from run to run.

suppressPackageStartupMessages({
  library(dplyr)
  library(purrr)
})

RAW <- "raw"
OUT <- "processed"
IDS <- "ids/oid2.csv"

# Cubes that count for `pop`: steps 1 and 2 of the exclusion flow planned in Sep 2026
CORE_SIZE <- c(150L, 1000L)
CORE_MIN_FOLLOWERS <- 1L

RARITIES <- c("common", "uncommon", "rare", "mythic", "special", "bonus") # lowest first

# One query on a throwaway in-memory DuckDB
duck <- function(sql) {
  con <- DBI::dbConnect(suppressMessages(duckdb::duckdb())) # quiet: its "storing extensions" note
  on.exit(DBI::dbDisconnect(con))
  DBI::dbGetQuery(con, sql) |>
    tibble::as_tibble()
}

# min() that gives NA (of the right type), not Inf and a warning, when there's nothing to compare
min_na <- function(x) if (all(is.na(x))) x[NA_integer_] else min(x, na.rm = TRUE)


## Scryfall ----

# The fields we take from Scryfall's files, with their types. Naming them (instead of letting DuckDB infer
# the schema from the whole file) is faster, and a field Scryfall drops comes back empty instead of
# stopping the run.
CARD_FIELDS <- c(
  oracle_id = "UUID", name = "VARCHAR", layout = "VARCHAR", type_line = "VARCHAR",
  mana_cost = "VARCHAR", cmc = "DOUBLE", colors = "VARCHAR[]", color_identity = "VARCHAR[]",
  oracle_text = "VARCHAR", power = "VARCHAR", toughness = "VARCHAR", loyalty = "VARCHAR",
  defense = "VARCHAR", keywords = "VARCHAR[]", produced_mana = "VARCHAR[]", reserved = "BOOLEAN",
  game_changer = "BOOLEAN", edhrec_rank = "INTEGER", penny_rank = "INTEGER", id = "UUID",
  scryfall_uri = "VARCHAR",
  card_faces = paste(
    "STRUCT(mana_cost VARCHAR, oracle_text VARCHAR, colors VARCHAR[], power VARCHAR,",
    "toughness VARCHAR, loyalty VARCHAR, defense VARCHAR)[]"
  )
)
PRINTING_FIELDS <- c(
  oracle_id = "UUID", released_at = "DATE", set = "VARCHAR", rarity = "VARCHAR",
  digital = "BOOLEAN", promo = "BOOLEAN",
  prices = "STRUCT(usd VARCHAR, usd_foil VARCHAR, usd_etched VARCHAR, tix VARCHAR)"
)

# A gzipped (or plain) JSON Lines file as a DuckDB table
jsonl <- function(path, fields) {
  sprintf(
    "read_json('%s', format = 'newline_delimited', columns = {%s})",
    path, paste0(names(fields), ": '", fields, "'", collapse = ", ")
  )
}

# One row per card. Cards with faces (transform, modal_dfc, adventure, ...) keep some fields on the faces
# only: take the front face's stats and colours, and join the faces' costs and text with "//".
# Legalities come as a map, so a new format becomes a new `legal_` column without a code change.
read_oracle_cards <- function(path) {
  legal <-
    sprintf(
      "select oracle_id::varchar as oracle_id, unnest(map_entries(legalities), recursive := true) from %s",
      jsonl(path, c(oracle_id = "UUID", legalities = "MAP(VARCHAR, VARCHAR)"))
    ) |>
    duck() |>
    tidyr::pivot_wider(names_from = key, values_from = value, names_prefix = "legal_")

  sprintf(
    "select
       oracle_id::varchar as oracle_id, name, layout, type_line,
       coalesce(mana_cost, nullif(array_to_string(list_filter(
         list_transform(card_faces, lambda f: f.mana_cost), lambda x: x <> ''), ' // '), '')) as mana_cost,
       cmc as mana_value,
       coalesce(colors, card_faces[1].colors) as colors,
       color_identity,
       coalesce(oracle_text, array_to_string(
         list_transform(card_faces, lambda f: f.oracle_text), chr(10) || '//' || chr(10))) as oracle_text,
       coalesce(power, card_faces[1].power) as power,
       coalesce(toughness, card_faces[1].toughness) as toughness,
       coalesce(loyalty, card_faces[1].loyalty) as loyalty,
       coalesce(defense, card_faces[1].defense) as defense,
       keywords, produced_mana, reserved, game_changer, edhrec_rank, penny_rank,
       id::varchar as scryfall_id, scryfall_uri
     from %s",
    jsonl(path, CARD_FIELDS)
  ) |>
    duck() |>
    left_join(legal, by = "oracle_id")
}

# Every printing, a few fields each. Reversible cards keep their oracle ids on the faces only: skipped,
# they are reprints of cards with other printings.
read_printings <- function(path) {
  sprintf(
    "select
       oracle_id::varchar as oracle_id, released_at, set, rarity, digital, promo,
       least(try_cast(prices.usd as double), try_cast(prices.usd_foil as double),
             try_cast(prices.usd_etched as double)) as usd,
       try_cast(prices.tix as double) as tix
     from %s
     where oracle_id is not null",
    jsonl(path, PRINTING_FIELDS)
  ) |>
    duck()
}

# Per card: its first printing (paper before digital-only, then by date; a promo loses a tie), its lowest
# rarity (common or uncommon = peasant), how often it was printed and its cheapest copy (USD any finish,
# MTGO tix)
summarise_printings <- function(printings) {
  printings |>
    arrange(digital, released_at, promo, set) |>
    summarise(
      first_printed = first(released_at),
      first_set = first(set),
      rarity_first = first(rarity),
      rarity_min = RARITIES[min_na(match(rarity, RARITIES))],
      n_printings = n(),
      usd_min = min_na(usd),
      tix_min = min_na(tix),
      .by = oracle_id
    )
}


## CubeCobra ----

# A core cube, in SQL on cubes.parquet
CORE_SQL <- sprintf(
  "coalesce(len(cards) between %d and %d and len(following) >= %d, false)",
  CORE_SIZE[1], CORE_SIZE[2], CORE_MIN_FOLLOWERS
)

# Public cubes in the export: all, not empty, core
cube_totals <- function(cubes) {
  sprintf(
    "select count(*) as n_public, count(*) filter (where len(cards) > 0) as n_all,
            count(*) filter (where %s) as n_core
     from read_parquet('%s')",
    CORE_SQL, cubes
  ) |>
    duck()
}

# Cubes list cards by position in export_index_to_oracle; -1 = unknown or custom card. A card counts once
# per cube, however many copies. pop = share of the core cubes, pop_all = of all non-empty public cubes.
cube_counts <- function(cubes, index_map) {
  totals <- cube_totals(cubes)
  sprintf(
    "select m.value as oracle_id,
            count(*) filter (where core)::integer as n_cubes,
            count(*)::integer as n_cubes_all
     from (
       select unnest(list_distinct(list_filter(cards, lambda x: x >= 0))) as idx, %s as core
       from read_parquet('%s')
     ) u
     join read_parquet('%s') m on m.index::integer = u.idx
     group by m.value",
    CORE_SQL, cubes, index_map
  ) |>
    duck() |>
    mutate(pop = n_cubes / totals$n_core, pop_all = n_cubes_all / totals$n_all)
}

cc_stats <- function(metadatadict) {
  arrow::read_parquet(metadatadict, col_select = c(id, elo, picks, cubes)) |>
    rename(oracle_id = id, cc_elo = elo, cc_picks = picks, cc_cube_count = cubes)
}


## oid2 ----

read_ids <- function(path) {
  if (file.exists(path)) {
    readr::read_csv(path, col_types = "ic")
  } else {
    tibble::tibble(oid2 = integer(), oracle_id = character())
  }
}

# Known cards keep their number; new cards get the next ones, oldest first. Numbers are never reused,
# even if Scryfall drops a card.
add_ids <- function(ids, cards) {
  new <-
    cards |>
    anti_join(ids, by = "oracle_id") |>
    arrange(first_printed, name, oracle_id)
  ids |>
    bind_rows(tibble::tibble(
      oid2 = max(0L, ids$oid2) + seq_len(nrow(new)),
      oracle_id = new$oracle_id
    ))
}


## all together ----

build_cards <- function(raw = RAW, processed = OUT) {
  p <- \(file) file.path(processed, file)
  in_export <- arrow::read_parquet(p("export_index_to_oracle.parquet"))$value
  cc <- cc_stats(p("metadatadict.parquet"))

  file.path(raw, "scryfall_oracle_cards.jsonl.gz") |>
    read_oracle_cards() |>
    left_join(
      file.path(raw, "scryfall_default_cards.jsonl.gz") |>
        read_printings() |>
        summarise_printings(),
      by = "oracle_id"
    ) |>
    left_join(cube_counts(p("cubes.parquet"), p("export_index_to_oracle.parquet")), by = "oracle_id") |>
    left_join(cc, by = "oracle_id") |>
    mutate(
      in_cc_export = oracle_id %in% in_export, # cubes in the export can list it
      in_cc_cards = oracle_id %in% cc$oracle_id, # has CubeCobra card stats
      # 0 = in no cube; NA = the export can't list it (it came out later)
      across(c(n_cubes, n_cubes_all, pop, pop_all), \(x) if_else(in_cc_export, coalesce(x, 0L), NA))
    ) |>
    relocate(
      first_printed:tix_min, reserved, game_changer, edhrec_rank, penny_rank,
      n_cubes, n_cubes_all, pop, pop_all, in_cc_export, in_cc_cards, starts_with("cc_"),
      .after = produced_mana
    ) |>
    relocate(starts_with("legal_"), scryfall_id, scryfall_uri, .after = last_col())
}

# Build the card table, number it with oid2 (adding new cards to the id file) and write both
main <- function(raw = RAW, processed = OUT, ids_file = IDS) {
  started <- Sys.time()
  cards <- build_cards(raw, processed)
  known <- read_ids(ids_file)
  ids <- add_ids(known, cards)

  cards <-
    cards |>
    inner_join(ids, by = "oracle_id") |>
    relocate(oid2) |>
    arrange(oid2)
  arrow::write_parquet(cards, file.path(processed, "cards.parquet"))
  dir.create(dirname(ids_file), showWarnings = FALSE)
  readr::write_csv(ids, ids_file)

  cat(sprintf(
    "%-30s -> %-25s cards=%7d new_oid2=%5d [%s]\n",
    "scryfall + cubecobra", "cards.parquet", nrow(cards), nrow(ids) - nrow(known),
    if (anyDuplicated(cards$oracle_id) == 0) "OK" else "DUPLICATES"
  ))
  message(sprintf("  %.1f s", as.numeric(Sys.time() - started, units = "secs")))
}

if (sys.nframe() == 0) main() # run as a script, not when source()d (e.g. by tests)
