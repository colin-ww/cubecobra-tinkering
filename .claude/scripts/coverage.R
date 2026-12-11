# Drafted by LLM (2026-Dec), for the README status table
# Are all vintage legal + restricted cards (Scryfall, today) in CubeCobra's data?
#
#   Rscript .claude/scripts/coverage.R <dir>
#
# <dir> caches the inputs (downloaded when missing): Scryfall's oracle cards (gzipped JSON Lines, ~25 MB),
# CubeCobra's export/indexToOracleMap.json (the cards the cube export can refer to) and
# cards/oracleToId.json (the cards that have CubeCobra card details).
# Prints the numbers for the README and the cards that are missing.

suppressPackageStartupMessages({
  library(dplyr)
  library(purrr)
})

dir <- commandArgs(trailingOnly = TRUE)[1]
ua <- c(`User-Agent` = "cubecobra-tinkering (github.com/colin-ww/cubecobra-tinkering)")

fetch <- function(url, file = basename(url)) {
  path <- file.path(dir, file)
  if (!file.exists(path)) download.file(url, path, quiet = TRUE, headers = ua)
  path
}


## inputs ----

# Scryfall asks for a User-Agent and an Accept header on API calls; bulk files are JSON Lines now
bulk <- tempfile(fileext = ".json")
download.file(
  url = "https://api.scryfall.com/bulk-data/oracle-cards",
  destfile = bulk,
  quiet = TRUE,
  headers = c(ua, Accept = "application/json")
)

scryfall <-
  jsonlite::read_json(bulk)$jsonl_download_uri |>
  fetch()

cards <-
  duckdb::dbConnect(duckdb::duckdb()) |>
  DBI::dbGetQuery(sprintf(
    "select oracle_id, name, set, released_at, legalities.vintage as vintage
     from read_json('%s', format = 'newline_delimited')",
    scryfall
  )) |>
  tibble::as_tibble()

s3 <- "https://cubecobra-public.s3.amazonaws.com"

in_export <-
  fetch(file.path(s3, "export/indexToOracleMap.json")) |>
  RcppSimdJson::fload() |>
  unlist()

in_details <-
  fetch(file.path(s3, "cards/oracleToId.json")) |>
  RcppSimdJson::fload(max_simplify_lvl = "list") |>
  names()


## coverage ----

vintage <-
  cards |>
  filter(vintage %in% c("legal", "restricted")) |>
  mutate(
    in_export  = oracle_id %in% in_export,
    in_details = oracle_id %in% in_details
  )

cat(
  sprintf(
    "Scryfall (%s): %d cards, vintage legal %d + restricted %d = %d\n",
    basename(scryfall), nrow(cards), sum(vintage$vintage == "legal"),
    sum(vintage$vintage == "restricted"), nrow(vintage)
  ),
  sprintf(
    "CubeCobra: %d cards in the export's card list, %d with card details\n",
    n_distinct(in_export), length(in_details)
  ),
  sprintf(
    "vintage legal + restricted: %d in the export's card list, %d with card details\n",
    sum(vintage$in_export), sum(vintage$in_details)
  ),
  sep = ""
)

missing <- list(
  `not in the export's card list` = filter(vintage, !in_export),
  `no card details` = filter(vintage, !in_details)
)

missing |>
  iwalk(\(df, label) {
    cat(sprintf("\n%s: %d, by release month (newest first)\n", label, nrow(df)))
    df |>
      count(month = format(released_at, "%Y-%m")) |>
      arrange(desc(month)) |>
      print(n = 12)
    df |>
      filter(vintage == "restricted") |>
      select(name, set, released_at) |>
      print()
  })
