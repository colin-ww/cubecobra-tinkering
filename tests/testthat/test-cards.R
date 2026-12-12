env <- new.env(parent = globalenv())
sys.source(test_path("../../scripts/cards.R"), envir = env)

fixture <- \(file) test_path("fixtures", file)

ids <- c(
  bolt = "4457ed35-7c10-48c8-9776-456485fdf070",
  lotus = "5089ec1a-f881-4d55-af14-5d996171203b",
  fire_ice = "ae92942b-919c-4ea9-b693-85fcef765d5a",
  delver = "edd531b9-f615-4399-8c8c-1c5e18c4acbf",
  baron = "24e3d781-88a2-485f-b86a-3078594ba331" # Secret Lair, 2026-11-30: after the cube export
)

# raw/: the two Scryfall fixtures, gzipped like the real files
write_raw <- function(dir) {
  for (type in c("oracle_cards", "default_cards")) {
    readr::read_lines(fixture(paste0("scryfall_", type, ".jsonl"))) |>
      readr::write_lines(file.path(dir, paste0("scryfall_", type, ".jsonl.gz")))
  }
}

# processed/: CubeCobra's tables, tiny. 4 cubes:
# - core: 150 cards (Bolt twice, Lotus, an unknown card, Fire // Ice 146 times), 1 follower
# - no_followers: 150 cards (Bolt, Delver 149 times)
# - small: Bolt, a custom card (index 0) and a voucher
# - empty
# CubeCobra's card stats know Bolt, Lotus and Fire // Ice, not Delver.
write_cubecobra <- function(dir) {
  arrow::write_parquet(
    tibble::tibble(
      index = as.character(0:5),
      value = c("custom-card", "voucher", unname(ids[c("bolt", "lotus", "fire_ice", "delver")]))
    ),
    file.path(dir, "export_index_to_oracle.parquet")
  )
  arrow::write_parquet(
    tibble::tibble(
      id = c("core", "no_followers", "small", "empty"),
      cards = list(c(2L, 2L, 3L, -1L, rep(4L, 146)), c(2L, rep(5L, 149)), c(2L, 0L, 1L), integer()),
      following = list("u1", character(), "u2", character())
    ),
    file.path(dir, "cubes.parquet")
  )
  arrow::write_parquet(
    tibble::tibble(
      id = unname(ids[c("bolt", "lotus", "fire_ice")]),
      elo = c(1300, 1500, 1250), picks = c(10L, 20L, 5L), cubes = c(900L, 800L, 100L)
    ),
    file.path(dir, "metadatadict.parquet")
  )
}

test_that("read_oracle_cards: one row per card; faces fill in cost, text, colours and stats", {
  cards <- env$read_oracle_cards(fixture("scryfall_oracle_cards.jsonl"))
  expect_setequal(cards$oracle_id, ids)

  delver <- filter(cards, oracle_id == ids[["delver"]]) # transform: all of it on the faces
  expect_identical(delver$mana_cost, "{U}") # the back face's empty cost is dropped
  expect_identical(delver$colors[[1]], "U")
  expect_identical(delver$power, "1")
  expect_match(delver$oracle_text, "transform this creature.\n//\nFlying", fixed = TRUE)

  fire <- filter(cards, oracle_id == ids[["fire_ice"]]) # split: cost on top, text on the faces
  expect_identical(fire$mana_cost, "{1}{R} // {1}{U}")
  expect_match(fire$oracle_text, "^Fire deals .*\n//\nTap target permanent")

  expect_identical(filter(cards, oracle_id == ids[["lotus"]])$legal_vintage, "restricted")
  expect_contains(names(cards), c("legal_vintage", "legal_legacy", "legal_pauper"))
  expect_true(all(is.na(cards$penny_rank))) # not in the fixture: empty, no error
})

test_that("summarise_printings: first printing on paper (promos lose ties), lowest rarity, cheapest copy", {
  p <-
    env$read_printings(fixture("scryfall_default_cards.jsonl")) |>
    env$summarise_printings()
  expect_setequal(p$oracle_id, ids) # the reversible card (oracle ids on its faces) is skipped

  bolt <- filter(p, oracle_id == ids[["bolt"]])
  expect_identical(bolt$first_printed, as.Date("1993-08-05"))
  expect_identical(bolt$first_set, "lea") # not the earlier digital one, not the promo on the same day
  expect_identical(bolt$n_printings, 4L)
  expect_identical(bolt$usd_min, 0.99) # etched, cheaper than any nonfoil
  expect_identical(bolt$tix_min, 0.02)

  expect_identical(filter(p, oracle_id == ids[["lotus"]])$rarity_min, "rare") # bonus ranks above rare
  fire <- filter(p, oracle_id == ids[["fire_ice"]])
  expect_identical(c(fire$rarity_first, fire$rarity_min), c("uncommon", "common"))
  baron <- filter(p, oracle_id == ids[["baron"]])
  expect_identical(c(baron$usd_min, baron$tix_min), c(NA_real_, NA_real_))
})

test_that("cube_totals, cube_counts: core cubes; a card counts once per cube; -1 is skipped", {
  dir <- withr::local_tempdir()
  write_cubecobra(dir)
  cubes <- file.path(dir, "cubes.parquet")

  expect_equal(unlist(env$cube_totals(cubes)), c(n_public = 4, n_all = 3, n_core = 1))

  counts <- env$cube_counts(cubes, file.path(dir, "export_index_to_oracle.parquet"))
  get <- \(card) unlist(filter(counts, oracle_id == ids[[card]])[c("n_cubes", "n_cubes_all", "pop", "pop_all")])
  expect_equal(get("bolt"), c(n_cubes = 1, n_cubes_all = 3, pop = 1, pop_all = 1))
  expect_equal(get("delver"), c(n_cubes = 0, n_cubes_all = 1, pop = 0, pop_all = 1 / 3))
})

test_that("add_ids: known cards keep their number, new ones get the next, oldest first", {
  known <- tibble::tibble(oid2 = 1:3, oracle_id = c("bolt", "gone", "lotus"))
  cards <- tibble::tibble(
    oracle_id = c("lotus", "new_b", "bolt", "new_a"),
    name = c("Lotus", "B", "Bolt", "A"),
    first_printed = as.Date(c("1993-08-05", "2026-01-01", "1993-08-05", "2026-01-01"))
  )
  out <- env$add_ids(known, cards)
  expect_identical(out$oid2, 1:5)
  expect_identical(out$oracle_id, c("bolt", "gone", "lotus", "new_a", "new_b")) # "gone" keeps its 2
  expect_identical(env$add_ids(out, cards), out)
  expect_identical(env$add_ids(env$read_ids(tempfile()), cards)$oid2, 1:4) # no id file yet
})

test_that("main: the card table, end to end; oid2 stays put between runs", {
  raw <- withr::local_tempdir()
  processed <- withr::local_tempdir()
  ids_file <- file.path(withr::local_tempdir(), "ids", "oid2.csv")
  write_raw(raw)
  write_cubecobra(processed)
  run <- \() suppressMessages(env$main(raw, processed, ids_file))

  expect_output(run(), "cards=      5 new_oid2=    5 [OK]", fixed = TRUE)
  cards <- arrow::read_parquet(file.path(processed, "cards.parquet"))
  expect_identical(cards$oid2, 1:5)
  expect_identical(cards$name[1:2], c("Black Lotus", "Lightning Bolt")) # oldest first, then by name
  expect_identical(readr::read_csv(ids_file, col_types = "ic"), cards[c("oid2", "oracle_id")])

  baron <- filter(cards, oracle_id == ids[["baron"]])
  expect_identical(c(baron$in_cc_export, baron$in_cc_cards), c(FALSE, FALSE))
  expect_identical(c(baron$pop, baron$n_cubes), c(NA_real_, NA_real_)) # the export can't list it yet
  delver <- filter(cards, oracle_id == ids[["delver"]])
  expect_identical(c(delver$in_cc_export, delver$in_cc_cards), c(TRUE, FALSE))
  expect_identical(c(delver$pop, delver$pop_all), c(0, 1 / 3))
  expect_identical(filter(cards, oracle_id == ids[["lotus"]])$cc_elo, 1500)

  expect_output(run(), "new_oid2=    0", fixed = TRUE)
  expect_identical(arrow::read_parquet(file.path(processed, "cards.parquet"))$oid2, 1:5)
})
