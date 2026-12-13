env <- new.env(parent = globalenv())
sys.source(test_path("../../scripts/cards.R"), envir = env)
sys.source(test_path("../../scripts/status.R"), envir = env)

cards <- tibble::tibble(
  name = c("Bolt", "New", "Lotus", "Gap"),
  first_printed = as.Date(c("1993-08-05", "2026-11-30", "1993-08-05", "2020-01-01")),
  legal_vintage = c("legal", "legal", "restricted", "legal"),
  in_cc_export = c(TRUE, FALSE, TRUE, FALSE),
  in_cc_cards = c(TRUE, FALSE, TRUE, TRUE)
)
export <- as.Date("2026-11-10")

test_that("gap: none, after the source's date (expected), or before it (named)", {
  expect_identical(env$gap(cards[0, ], export, "export"), "none missing")
  expect_identical(
    env$gap(filter(cards, name == "New"), export, "export"),
    "missing 1: New, released 2026-11-30, after the export"
  )
  expect_identical(
    env$gap(filter(cards, !in_cc_export), export, "export"),
    "missing 2: New, Gap, released 2020-01-01 to 2026-11-30; 1 before the export: Gap"
  )
  many <- tibble::tibble(name = letters[1:7], first_printed = as.Date("2026-12-01") + 0:6)
  expect_identical(
    env$gap(many, export, "export"),
    "missing 7, released 2026-12-01 to 2026-12-07, all after the export"
  )
})

test_that("status_table: the rows the README shows", {
  table <- env$status_table(
    cards,
    totals = list(n_public = 10, n_all = 8, n_core = 2),
    dates = list(export = export, card_info = as.Date("2026-05-20"), scryfall = as.Date("2026-12-12"), today = as.Date("2026-12-12")),
    run = "2026-12-12 (a local run)"
  )
  expect_identical(table[1:2], c("| | as of 2026-12-12 |", "|---|---|"))
  expect_match(table, "Last good run | 2026-12-12 (a local run)", fixed = TRUE, all = FALSE)
  expect_match(table, "cube export of 2026-11-10, card info of 2026-05-20. Scryfall: 2026-12-12", fixed = TRUE, all = FALSE)
  expect_match(table, "`pop` counts the 2 with 150–1,000 cards and ≥ 1 follower", fixed = TRUE, all = FALSE)
  expect_match(table, "**Yes, all 4 are in `cards`** (3 legal + 1 restricted)", fixed = TRUE, all = FALSE)
  expect_match(table, "Known to the cube export: 2 (missing 2: New, Gap,", fixed = TRUE, all = FALSE)
  expect_match(table, "| … restricted only | 1. Known to the cube export: 1 (none missing)", fixed = TRUE, all = FALSE)
  # last full year before 2026-12-12 = 2025: Bolt, Lotus and Gap count, New (2026) doesn't
  expect_match(
    table,
    "| … printed up to the end of 2025 (last full year) | 3. Known to the cube export: 2 (missing 1: Gap, released 2020-01-01; 1 before the export: Gap)",
    fixed = TRUE, all = FALSE
  )
})

test_that("status_table: the last full year moves on in January", {
  table <- env$status_table(
    cards,
    totals = list(n_public = 10, n_all = 8, n_core = 2),
    dates = list(export = export, card_info = as.Date("2026-05-20"), scryfall = as.Date("2027-01-02"), today = as.Date("2027-01-02")),
    run = "x"
  )
  expect_match(table, "| … printed up to the end of 2026 (last full year) | 4. ", fixed = TRUE, all = FALSE)
})

test_that("splice: swaps only the lines between the markers; stops without them", {
  lines <- c("# x", "<!-- status:start: a note -->", "old", "<!-- status:end -->", "rest")
  expect_identical(
    env$splice(lines, c("a", "b")),
    c("# x", "<!-- status:start: a note -->", "a", "b", "<!-- status:end -->", "rest")
  )
  expect_error(env$splice(c("# x", "rest"), "a"), "markers")
  expect_error(env$splice(rev(lines), "a"), "markers")
})

test_that("run_label: links the run in GitHub Actions", {
  gha <- c(GITHUB_RUN_ID = "42", GITHUB_SERVER_URL = "https://github.com", GITHUB_REPOSITORY = "o/r")
  expect_match(env$run_label(gha), "([run 42](https://github.com/o/r/actions/runs/42))", fixed = TRUE)
  expect_match(env$run_label(c(HOME = "/home")), "(a local run)", fixed = TRUE)
})

test_that("update_status: rewrites the README table from the run's files", {
  raw <- withr::local_tempdir()
  processed <- withr::local_tempdir()
  readme <- withr::local_tempfile(lines = c("# t", "<!-- status:start -->", "<!-- status:end -->", "notes"))
  arrow::write_parquet(cards, file.path(processed, "cards.parquet"))
  arrow::write_parquet(
    tibble::tibble(cards = list(1:200, integer()), following = list("u", character())),
    file.path(processed, "cubes.parquet")
  )
  file.create(file.path(raw, c("cubes.json", "carddict.json")))
  Sys.setFileTime(file.path(raw, "cubes.json"), as.POSIXct("2026-11-10 04:34:41", tz = "UTC"))
  Sys.setFileTime(file.path(raw, "carddict.json"), as.POSIXct("2026-05-20 19:58:15", tz = "UTC"))
  writeLines('{"updated_at": "2026-12-12T10:02:36.717+00:00"}', file.path(raw, "scryfall_oracle_cards.json"))

  expect_output(env$update_status(readme, raw, processed), "as of")
  out <- readr::read_lines(readme)
  expect_identical(out[c(1:2, length(out) - 1:0)], c("# t", "<!-- status:start -->", "<!-- status:end -->", "notes"))
  expect_match(out, "| Cubes | 2 public cubes, 1 of them not empty. `pop` counts the 1 with", fixed = TRUE, all = FALSE)
  expect_match(out, "cube export of 2026-11-10, card info of 2026-05-20. Scryfall: 2026-12-12", fixed = TRUE, all = FALSE)
})
