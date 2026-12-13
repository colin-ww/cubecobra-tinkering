# cubecobra-tinkering

MTG data for cube tinkering: every card (from Scryfall) in one table, with how popular it is in cubes
(from CubeCobra's public data dump: every public cube, plus CubeCobra's card stats). All of it as tidy
Parquet tables, ready for questions like "which cards are in the most cubes?" or "how much do two cubes
overlap?".

## Status

[![CubeCobra + Scryfall -> Parquet](https://github.com/colin-ww/cubecobra-tinkering/actions/workflows/cubecobra-sync.yml/badge.svg)](https://github.com/colin-ww/cubecobra-tinkering/actions/workflows/cubecobra-sync.yml)

<!-- status:start: each run rewrites this table (scripts/status.R), so edits here get overwritten -->
| | as of 2026-12-13 |
|---|---|
| Last good run | 2026-12-13 (a local run). Runs monthly and by hand; the badge above shows the latest run |
| Data | CubeCobra: cube export of 2026-11-10, card info of 2026-05-20. Scryfall: 2026-12-12 |
| Cubes | 234,998 public cubes, 219,540 of them not empty. `pop` counts the 20,714 with 150–1,000 cards and ≥ 1 follower |
| Cards | 39,412, every card on Scryfall (one row each in `cards`). 39,288 known to the cube export, 37,256 with CubeCobra card info |
| All vintage legal + restricted cards? | **Yes, all 32,504 are in `cards`** (32,452 legal + 52 restricted). Known to the cube export: 32,495 (missing 9, released 2026-11-30, all after the export). With CubeCobra card info: 30,918 (missing 1,586, released 2026-06-19 to 2026-11-30, all after the card info) |
| … printed up to the end of 2025 (last full year) | 30,028. Known to the cube export: 30,028 (none missing). With CubeCobra card info: 30,028 (none missing) |
| … restricted only | 52. Known to the cube export: 52 (none missing). With CubeCobra card info: 51 (missing 1: The Fantasticar, released 2026-06-26, after the card info) |
<!-- status:end -->

## What you get

Each run makes 8 Parquet tables, about 230 MB zipped. They are kept 90 days as a download on the run's
page (Actions → latest run → Artifacts → `cubecobra-parquet`).

**`cards`** is the one to start with: one row per card, every card on Scryfall (39,412 on 2026-12-12).

| columns | what |
|---|---|
| `oid2` | my short card id: 1, 2, 3, ..., oldest cards first. A card keeps its number from run to run ([`ids/oid2.csv`](ids/oid2.csv)) |
| `name`, `type_line`, `mana_cost`, `mana_value`, `colors`, `color_identity`, `oracle_text`, `power`, `toughness`, ... | the card. Double-faced cards: the front face's stats and colours, both faces' cost and text |
| `first_printed`, `first_set`, `rarity_first`, `rarity_min`, `n_printings` | from all its printings. `rarity_min` common or uncommon = peasant |
| `usd_min`, `tix_min` | its cheapest copy: USD (any finish), MTGO tix |
| `legal_vintage`, `legal_legacy`, `legal_pauper`, ... (every format) | legal / restricted / banned / not_legal |
| `pop`, `n_cubes` | share and number of the core cubes (150–1,000 cards, ≥ 1 follower) that play the card. `pop_all`, `n_cubes_all`: all public cubes. Empty = the cube export can't list the card yet |
| `cc_elo`, `cc_picks`, `cc_cube_count` | CubeCobra's own stats (they lag: see the card info date above) |
| `reserved`, `game_changer`, `edhrec_rank`, `oracle_id`, `scryfall_uri`, ... | and the rest |

The other 7 are CubeCobra's files, as they come:

| table | rows | one row per |
|---|--:|---|
| `cubes` | 234,998 | public cube: name, owner, followers, card list (mainboard), ... |
| `carddict` | 115,308 | printing: name, set, type, colours, mana value, prices, ... |
| `metadatadict` | 37,474 | card: CubeCobra stats (ELO, picks, cube count, ...) |
| `oracle_to_id` | 37,474 | card: its printings |
| `export_index_to_oracle` | 39,290 | card number used in `cubes`: which card it is |
| `oracle_tag_dict`, `oracle_tag_names` | 34,766 / 5,190 | Scryfall's oracle tags ("removal", "ramp", ...) |

## Sources

- **Scryfall** bulk data, refreshed daily: `oracle_cards` (every card: text, types, legality, ranks) and
  `default_cards` (every printing: dates, rarities, prices). The base of `cards`.
- **CubeCobra** public export (the `cubecobra-public` S3 bucket, free, no login). `cubes.json` holds all
  public cubes, mainboard only (no maybeboard, no private cubes). `cards/*` holds CubeCobra's card data
  and stats. The export is rebuilt every 3–4 months (2026-07-20, then 2026-11-10); the card files last
  changed 2026-05-20.
- Maybe later: CubeCobra's API (my own cubes, with maybeboard) and decklist data (e.g. Legacy meta %).

## How it works, briefly

A GitHub Actions workflow, monthly (2nd of the month) and by hand: it downloads about 890 MB with curl
(CubeCobra's JSON, Scryfall's gzipped files), converts it in R, uploads the Parquet and updates the status
above. About 4 minutes. No data is kept in the repo, except the card ids (`ids/oid2.csv`, 1.7 MB).

Tools: R with arrow (Parquet), DuckDB (reads Scryfall's files), RcppSimdJson (fast JSON), dplyr, tidyr,
purrr, vctrs, readr and testthat; curl and jq.
How to run it, test it and work on it: [`.claude/CLAUDE.md`](https://github.com/colin-ww/cubecobra-tinkering/blob/0-claude/.claude/CLAUDE.md)
on branch `0-claude`.

## Plans

Goals, status, to-do and ideas: [`.claude/STATUS.md`](https://github.com/colin-ww/cubecobra-tinkering/blob/0-claude/.claude/STATUS.md)
on branch `0-claude` (Claude keeps it current). The chats this repo grew out of: [`docs/chats/`](docs/chats/).

Focus here: **data**. Search tools live in `mtg-search`, CubeCobra code contributions in `fork--cubecobra`.

### My notes (Jul 2025)

#### overlap between (my) cubes
- Just this? Card name in a cube but not in "uniques"
- Weekly reports: Mon 4p, Wed 4p, Sat 8a - MT Edmonton Canada

#### check dupes
- Same weekly sched as above
- all: in both mb/main, or >1 copy mb
- uniques addt rule: across all >1 copy
