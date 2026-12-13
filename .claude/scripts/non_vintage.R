# Drafted by LLM (2026-Dec), the most-played cards that are NOT vintage legal or restricted
#
#   Rscript .claude/scripts/non_vintage.R <processed dir> [n = 100]   # prints a Markdown table
#
# Reads processed/cards.parquet (scripts/cards.R makes it). `% cubes` = share of all non-empty public cubes
# that play the card (pop_all); `% core` = share of the core cubes (pop). Output pasted into non-vintage.md.

suppressPackageStartupMessages(library(dplyr))

args <- commandArgs(trailingOnly = TRUE)
n <- if (length(args) >= 2) as.integer(args[2]) else 100L

file.path(args[1], "cards.parquet") |>
  arrow::read_parquet(col_select = c(oid2, name, type_line, first_set, legal_vintage, pop_all, pop)) |>
  filter(!legal_vintage %in% c("legal", "restricted"), !is.na(pop_all)) |>
  slice_max(pop_all, n = n) |>
  transmute(
    `#` = row_number(),
    oid2,
    card = name,
    type = sub(" —.*", "", type_line),
    set = first_set,
    vintage = legal_vintage,
    `% cubes` = sprintf("%.2f", 100 * pop_all),
    `% core` = sprintf("%.2f", 100 * pop)
  ) |>
  knitr::kable(format = "pipe") |>
  writeLines()
