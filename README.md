# cubecobra-tinkering

MTG data for cube tinkering. It takes CubeCobra's public data dump (every public cube, plus CubeCobra's
card stats) and turns it into tidy Parquet tables, ready for questions like "which cards are in the most
cubes?" or "how much do two cubes overlap?".

## Status

[![CubeCobra export -> Parquet](https://github.com/colin-ww/cubecobra-tinkering/actions/workflows/cubecobra-sync.yml/badge.svg)](https://github.com/colin-ww/cubecobra-tinkering/actions/workflows/cubecobra-sync.yml)

| | as of 2026-12-10 |
|---|---|
| Last run | 2026-12-10, green ([run](https://github.com/colin-ww/cubecobra-tinkering/actions/runs/48663153128)). Runs by hand for now, no schedule yet |
| CubeCobra data | cube export of 2026-11-10; card info of 2026-05-20 (not updated since) |
| Cubes | 234,998 public cubes |
| Cards | 39,290 known to the cube export (just ids, so cubes can list them); 37,474 with CubeCobra card info (name, type, prices, stats; 115,308 printings) |
| All vintage legal + restricted cards? | Scryfall lists 32,504 today. **32,495** are known to the cube export: the 9 missing are Secret Lair cards from 2026-11-30, after the export. Only 30,918 have CubeCobra card info: the other 1,586 all came out after 2026-05-20 (2026-06-26 to Jan 2027 previews; 1 restricted: The Fantasticar). Scryfall has info for all of them |

Filled in by hand for now. The plan is for each run to update this table itself.

## What you get

Each run makes 7 Parquet tables, about 220 MB zipped. They are kept 90 days as a download on the run's
page (Actions → latest run → Artifacts → `cubecobra-parquet`).

| table | rows | one row per |
|---|--:|---|
| `cubes` | 234,998 | public cube: name, owner, followers, tags, dates, card list (mainboard) |
| `carddict` | 115,308 | printing: name, set, type, colours, mana value, prices, ... |
| `metadatadict` | 37,474 | card: CubeCobra stats (ELO, picks, cube count, ...) |
| `oracle_to_id` | 37,474 | card: its printings |
| `export_index_to_oracle` | 39,290 | card number used in `cubes`: which card it is |
| `oracle_tag_dict`, `oracle_tag_names` | 34,766 / 5,190 | Scryfall's oracle tags ("removal", "ramp", ...) |

## Sources

- **CubeCobra** public export (the `cubecobra-public` S3 bucket, free, no login). `cubes.json` holds all
  public cubes, mainboard only (no maybeboard, no private cubes). `cards/*` holds CubeCobra's card data
  and stats. The export is rebuilt every 3–4 months (2026-07-20, then 2026-11-10); the card files last
  changed 2026-05-20.
- **Scryfall** bulk data (every card, legality, rarity, prices; refreshed daily). Used for the vintage
  check above; next step: merge it in as one card table.
- Maybe later: CubeCobra's API (my own cubes, with maybeboard) and decklist data (e.g. Legacy meta %).

## How it works, briefly

A GitHub Actions workflow, run by hand for now: it downloads about 780 MB of JSON with curl, converts it
in R and uploads the Parquet. 2–3 minutes; no data is stored in the repo.

Tools: R with arrow (Parquet), RcppSimdJson (fast JSON), dplyr, purrr, vctrs and testthat; curl.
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
