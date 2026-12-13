#!/usr/bin/env Rscript
# Drafted by LLM (2026-Dec), the README status table, rewritten by each run.
#
#   Rscript scripts/status.R      # after scripts/cards.R: rewrites the table in README.md and prints it
#
# Numbers from processed/cards.parquet and cubes.parquet. Dates: CubeCobra's from the downloaded files
# (curl keeps the server's Last-Modified), Scryfall's from its bulk file info. The run from GitHub
# Actions' environment. The table sits between the status markers in the README; anything outside them
# is left alone.

suppressPackageStartupMessages({
  library(dplyr)
  library(purrr)
})

README <- "README.md"
MARKERS <- c("<!-- status:start", "<!-- status:end")

fmt <- \(x) format(x, big.mark = ",", trim = TRUE, scientific = FALSE)

# Up to `n` names, then "and k more"
some_names <- function(x, n = 5) {
  more <- length(x) - n
  paste0(paste(head(x, n), collapse = ", "), if (more > 0) sprintf(" and %s more", fmt(more)))
}

# The cards a source misses: how many (named if few), when they came out, and whether that was after the
# source's date (expected) or before it (a real gap: named)
gap <- function(missing, cutoff, source) {
  n <- nrow(missing)
  if (n == 0) {
    return("none missing")
  }
  early <- filter(missing, first_printed < cutoff)
  paste0(
    "missing ", fmt(n), if (n <= 3) paste0(": ", some_names(missing$name)),
    ", released ", paste(unique(range(missing$first_printed, na.rm = TRUE)), collapse = " to "),
    if (nrow(early) == 0) {
      paste0(if (n > 1) ", all after the " else ", after the ", source)
    } else {
      sprintf("; %s before the %s: %s", fmt(nrow(early)), source, some_names(early$name))
    }
  )
}

# The Markdown table. cards: name, first_printed, legal_vintage, in_cc_export, in_cc_cards;
# totals: cube_totals(); dates: export, card_info, scryfall, today; run: text for the last run
status_table <- function(cards, totals, dates, run) {
  vintage <- filter(cards, legal_vintage %in% c("legal", "restricted"))
  restricted <- filter(vintage, legal_vintage == "restricted")
  # "Last full year": flips to the new year in January, so the row keeps asking the question that matters
  last_year <- as.integer(format(dates$today, "%Y")) - 1L
  to_last_year <- filter(vintage, first_printed <= as.Date(paste0(last_year, "-12-31")))
  in_both <- \(x) sprintf(
    "Known to the cube export: %s (%s). With CubeCobra card info: %s (%s)",
    fmt(sum(x$in_cc_export)), gap(filter(x, !in_cc_export), dates$export, "export"),
    fmt(sum(x$in_cc_cards)), gap(filter(x, !in_cc_cards), dates$card_info, "card info")
  )

  c(
    sprintf("| | as of %s |", dates$today),
    "|---|---|",
    sprintf("| Last good run | %s. Runs monthly and by hand; the badge above shows the latest run |", run),
    sprintf(
      "| Data | CubeCobra: cube export of %s, card info of %s. Scryfall: %s |",
      dates$export, dates$card_info, dates$scryfall
    ),
    sprintf(
      "| Cubes | %s public cubes, %s of them not empty. `pop` counts the %s with %s–%s cards and ≥ %s follower |",
      fmt(totals$n_public), fmt(totals$n_all), fmt(totals$n_core),
      fmt(CORE_SIZE[1]), fmt(CORE_SIZE[2]), CORE_MIN_FOLLOWERS
    ),
    sprintf(
      "| Cards | %s, every card on Scryfall (one row each in `cards`). %s known to the cube export, %s with CubeCobra card info |",
      fmt(nrow(cards)), fmt(sum(cards$in_cc_export)), fmt(sum(cards$in_cc_cards))
    ),
    sprintf(
      "| All vintage legal + restricted cards? | **Yes, all %s are in `cards`** (%s legal + %s restricted). %s |",
      fmt(nrow(vintage)), fmt(nrow(vintage) - nrow(restricted)), fmt(nrow(restricted)), in_both(vintage)
    ),
    sprintf(
      "| … printed up to the end of %s (last full year) | %s. %s |",
      last_year, fmt(nrow(to_last_year)), in_both(to_last_year)
    ),
    sprintf("| … restricted only | %s. %s |", fmt(nrow(restricted)), in_both(restricted))
  )
}

# Swap the lines between the markers (the markers stay). Missing markers stop the run, so an edit to the
# README can't switch the status off unnoticed.
splice <- function(lines, table) {
  at <- map_int(MARKERS, \(m) match(TRUE, startsWith(lines, m)))
  stopifnot("README status markers missing or out of order" = !anyNA(at) && at[1] < at[2])
  c(lines[seq_len(at[1])], table, lines[at[2]:length(lines)])
}

source_dates <- function(raw) {
  day <- \(file) as.Date(file.mtime(file.path(raw, file)))
  list(
    export = day("cubes.json"),
    card_info = day("carddict.json"),
    scryfall = as.Date(substr(RcppSimdJson::fload(file.path(raw, "scryfall_oracle_cards.json"))$updated_at, 1, 10)),
    today = Sys.Date()
  )
}

run_label <- function(env = Sys.getenv()) {
  if (is.na(env["GITHUB_RUN_ID"])) {
    return(paste(Sys.Date(), "(a local run)"))
  }
  sprintf(
    "%s ([run %s](%s/%s/actions/runs/%s))",
    Sys.Date(), env[["GITHUB_RUN_ID"]], env[["GITHUB_SERVER_URL"]], env[["GITHUB_REPOSITORY"]], env[["GITHUB_RUN_ID"]]
  )
}

# Needs scripts/cards.R loaded (RAW, OUT, CORE_*, cube_totals())
update_status <- function(readme = README, raw = RAW, processed = OUT) {
  table <- status_table(
    cards = arrow::read_parquet(
      file.path(processed, "cards.parquet"),
      col_select = c(name, first_printed, legal_vintage, in_cc_export, in_cc_cards)
    ),
    totals = cube_totals(file.path(processed, "cubes.parquet")),
    dates = source_dates(raw),
    run = run_label()
  )
  readr::read_lines(readme) |>
    splice(table) |>
    readr::write_lines(readme)
  writeLines(table)
}

if (sys.nframe() == 0) { # run as a script, not when source()d (e.g. by tests)
  source("scripts/cards.R")
  update_status()
}
