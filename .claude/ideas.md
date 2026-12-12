# Ideas: the detail behind STATUS

Proposals unless marked *measured* or *verified*. A1–A9 = the avenues in [STATUS §3](STATUS.md#s3),
O1–O9 = its open decisions ([§4](STATUS.md#s4)), Q1–Q6 = its questions ([§6](STATUS.md#s6)).

**Sections:** [1 Layout](#s1) · [2 Avenues in detail](#s2) · [3 Formats](#s3) · [4 Packages](#s4) ·
[5 Sketches](#s5) · [6 Workflow](#s6) · [7 Data checks](#s7) · [8 Where to borrow](#s8) ·
[9 R gotchas from the port](#s9) · [10 Links](#s10)


## <a name="s1"></a>1. Layout (planned)

```
DESCRIPTION              R dependencies (not a package; pak and setup-r-dependencies read it)
scripts/                 one script per job, run with Rscript
  download_raw.sh        CubeCobra export (+ Scryfall bulk, A1)
  convert_to_parquet.R   CubeCobra export -> Parquet
  cards.R                A1: Scryfall + CubeCobra -> cards.parquet (one row per card)
  status.R               A1: numbers for the README status table
  popularity.R           A2
  fetch_cubes.R          A7: my cubes from the API
tests/testthat/          offline; real-response fixtures in tests/testthat/fixtures/
config/cubes.yml         my cubes for A4/A5/A7 (YAML allows comments)
.claude/                 0-claude only
```
Stay as scripts. When a third script needs shared code (API client, `oid2`), move the functions to `R/`
and make the repo a package (`DESCRIPTION` is there already). Not before.


## <a name="s2"></a>2. Avenues in detail

| # | PR | done when |
|---|---|---|
| A1 | `cards.R`: Scryfall `oracle_cards` + `default_cards` (first printed) + CubeCobra (`metadatadict`, `pop` from A2's count) → `cards.parquet`; `status.R` rewrites the README table between `<!-- status:start -->` and `<!-- status:end -->`; weekly cron; the status commit only on scheduled/manual runs on `main` | README shows last run, counts and vintage coverage, written by the run; `cards` has one row per vintage-legal card |
| A2 | `pop` = share of cubes with ≥ 1 copy; top N tables; change vs the previous export | top 360 matches what cube players would expect; `pop` in `cards` |
| A3 | per-cube and per-owner tables (the Sep 4 list) + exclusion flow table | one table per step: cubes in, reason, cubes out |
| A4 | weighted Jaccard: mine vs all, then top-k neighbours within the filtered set | my cubes' 20 nearest cubes, with shared cards |
| A5 | shortlist: `log(pop + ε) + Σ log f_i`, factors in `config/`; exclude cards in my cube and already reviewed | top 1–2k list; overlap with the user's curated 1000 (Jun 2 chat) |
| A6 | swipe page (below) + reading its votes | 50 swipes change the factor estimates |
| A7 | API fetcher (httr2) → `my_cubes`, `my_cubes_cards`; the two reports ([§5](#s5)) | live run on 2 public cubes; mainboard rows == the cube's card count |
| A8 | a recipe in `CLAUDE.md`: download the latest artifact, DuckDB views, answer, save to `.claude/queries/` | 3 real questions answered |
| A9 | source + terms checked first; then a decklist table (event, date, deck, card, copies) | Legacy meta % per card per year for one source |

**A1 card table, one row per oracle id:** `oid2` (int), `oracle_id`, `name`, `layout`, `type_line`, `mana_value`,
`colors`, `color_identity`, `rarity` (first printing), `first_printed` (date), `legal_vintage`,
`legal_legacy`, `legal_pauper`, ... (legal / restricted / banned / not_legal), `usd_min` (cheapest paper
printing), `edhrec_rank`, `pop`, `cc_elo`, `cc_picks`, `cc_cube_count`. *Peasant* = commons + uncommons:
derive it from the rarities of all printings (`default_cards`).

**`oid2` that stays put (O4):** sorting oracle ids and numbering them shifts ids whenever a card is added.
Either keep an append-only file `oid2,oracle_id` (~40k rows, ~1.5 MB, committed by the run) or reuse
CubeCobra's export index, if it is append-only: compare two exports' `indexToOracleMap.json` first.

**A6 swipe page:** a page on the phone shows one card (Scryfall image) with yes / no / maybe buttons or
swipes, fed by A5's list. A claude.ai artifact can store the votes in its own small database, which a later
session reads and turns into better factors (in the end a logistic regression of "did I keep it?", as the
Jun 2 chat suggested). Alternative: GitHub Pages + an exported CSV of the votes.

**A9 sources to check** (*unverified*, look at each one's terms first): Wizards' published MTGO decklists
(Challenges, Leagues), community caches of them on GitHub, MTGTop8, MTGGoldfish.


## <a name="s3"></a>3. Formats

- **Tables: Parquet** via `arrow::write_parquet()`. The default is snappy; zstd is smaller. *Measured* on
  the R output: `carddict` −38 %, `cubes` −13 %, `metadatadict` −7 % (0.7 to 7 s to write).
- **Integer width changes nothing on disk** (*measured* with pyarrow: int32 and int64 gave the same size).
- Timestamps in UTC. List columns (`tags`, `colors`) are fine in Parquet; never mix element types in one.
- Answer to the Sep 4 question "2d array with mostly blank cells vs list": a list column (or a long
  table: one row per cube and card) beats a wide table with 1000 mostly empty columns.
- Partitioning: not worth it at this size (< 250 MB); maybe `snapshot_date=` folders if snapshots are
  ever kept, read with `open_dataset()`.
- **Config: YAML** (`yaml::read_yaml()`); **fixtures:** small trimmed JSON from a real response;
  **reports:** Markdown (job summaries, issues, Pages).


## <a name="s4"></a>4. Packages

| need | now | maybe later | why |
|---|---|---|---|
| JSON | RcppSimdJson | DuckDB `read_json`, yyjsonr | *Measured* on `cubes.json`: jsonlite 190 s / 10.8 GB, RcppSimdJson 7.5 s / 2.6 GB, yyjsonr 7.0 s / 2.0 GB. yyjsonr's defaults bite: a dict of dicts comes back as a data frame with the ids as columns (`obj_of_arrs_to_df = FALSE` fixes it), big ints as strings (`int64 = "bit64"`). Scryfall's JSONL: DuckDB reads it directly (*verified* Dec 11) |
| HTTP | curl (shell) | httr2 | `req_throttle()`, `req_retry()`, `req_perform_parallel()` (*verified* in 1.3.0) for the API (A7) |
| tables | dplyr + arrow | duckdb, dbplyr | `open_dataset()` filters lazily; DuckDB for big joins and SQL |
| similarity | | Matrix | sparse cube × card matrix; `crossprod()` gives all intersections (A4) |
| iteration, types | purrr, vctrs | | `list_c()`, `vec_cast()`, `vec_ptype()` carry `as_col()` |
| validation | `stopifnot()` | pointblank | schema and row checks |
| reports | Markdown strings | gt, ggplot2, Quarto | |
| tests | testthat | | |
| style | styler (new scripts) | lintr + `.lintr` | lintr's defaults flag dplyr's bare column names, so configure it |
| dependencies | `DESCRIPTION` + pak | renv | |


## <a name="s5"></a>5. Sketches

**`pop` (A2)**, from the long table of cube × card:
```r
cube_cards <-
  read_parquet("processed/cubes.parquet", col_select = c(key, cards)) |>
  tidyr::unnest_longer(cards, values_to = "index") |>
  filter(index >= 0) |>
  distinct(key, index)

pop <-
  cube_cards |>
  count(index, name = "n_cubes") |>
  mutate(pop = n_cubes / n_distinct(cube_cards$key))
```

**Weighted Jaccard (A4)**, weights from the Sep 4 chat, `w = 1 + 5 * exp(-0.3 * pop_pct)`:
`J(A, B) = Σ_{A∩B} w / Σ_{A∪B} w`, and `Σ_{A∪B} w = Σ_A w + Σ_B w − Σ_{A∩B} w`. With a sparse 0/1 matrix
`X` (cubes × cards) and weights `w`: `inter <- X %*% (w * t(X_mine))` gives every cube's weighted
overlap with mine in one product; `row_w <- X %*% w` gives each cube's own total.

**My cubes (A7)**, the README's rules taken literally (Q1–Q3), with "uniques" = a cube flagged `uniques`
in the config. *Verified* on a hand-made 3-cube example (arrow 25 + dplyr 1.2); the same queries in SQL
gave the same rows in DuckDB.
```r
cubes <- read_parquet("processed/my_cubes.parquet")
cards <- read_parquet("processed/my_cubes_cards.parquet")

# dupes: same card on main and maybe of one cube, or >1 copy on the maybeboard
cards |>
  summarise(
    name    = first(name),
    n_main  = sum(board == "mainboard"),
    n_maybe = sum(board == "maybeboard"),
    .by     = c(cube_id, card_key)
  ) |>
  filter((n_main > 0 & n_maybe > 0) | n_maybe > 1)

# overlap: on a mainboard of a normal cube but not on the uniques mainboard
mains <-
  cards |>
  filter(board == "mainboard") |>
  inner_join(select(cubes, cube_id, label, uniques), by = "cube_id")

mains |>
  filter(!uniques, !card_key %in% mains$card_key[mains$uniques]) |>
  summarise(name = first(name), in_cubes = list(sort(unique(label))), .by = card_key)
```
The "uniques: across all >1 copy" rule is `count(card_key) |> filter(n > 1)` over all cubes and boards.


## <a name="s6"></a>6. Workflow

- `cubecobra-sync.yml` uses `r-lib/actions/setup-r` and `setup-r-dependencies` (reads `DESCRIPTION`,
  installs Posit Package Manager binaries, caches the library). Inline R steps use `shell: Rscript {0}`.
- **Status commit (A1, built in PR #14):** the build job writes README + `ids/oid2.csv` into an artifact;
  a second job (`needs`, main only, not on PRs, `permissions: contents: write`) checks out, downloads it,
  commits if changed and pushes. GITHUB_TOKEN pushes trigger no workflows, so no loops. The commit is
  repo activity, which keeps the 60-day scheduled-workflow auto-disable away (public repos).
- **Change detection:** dropped (D7): monthly runs are cheap. If ever: `curl -sI` each file, compare
  `ETag` / `Last-Modified` with the last run's; `curl -R` already keeps `Last-Modified` as the file date.
- `concurrency:` group, so a slow run can't overlap the next (in since PR #14).
- Fail loudly: `if-no-files-found: error` on uploads; `set -euo pipefail` in shell scripts.
- A/B pattern, for the next time two implementations must agree: the parallel run's workflow is in history
  (`git show 3793e71:.github/workflows/cubecobra-sync-r.yml`). It reused the old workflow as a job with
  `workflow_call`, uploaded each result as its own artifact and diffed them in a last job.


## <a name="s7"></a>7. Data checks

- Have: source rows == Parquet rows (the converter prints `[OK]`); the MATCH/MISMATCH line for the two index maps.
- Next: commit the expected schema (names + types per table) and fail if it changes. The parity checker
  that did this while Python was around is in history (`git show 3793e71:scripts/compare_parquet.R`), a template.
- Add: count of `-1` card slots (0.08 % now) so a jump is noticed; no null `oracle_id`/`name` in `cards`;
  vintage coverage in the status (A1).
- **Canary for A7:** keep a real `cubejson` response as a fixture, and assert the same fields weekly on one small cube.


## <a name="s8"></a>8. Where to borrow

- `colin-ww/fork--cubecobra` (upstream `dekkerglen/CubeCobra`): `packages/jobs/src/export_cubes.ts` (how
  `cubes.json` is built: public only, mainboard only, `|| -1`); `.../routes/cube/api/cubeJSON.ts`
  (rate limit, `?date=`); `packages/cardUpdateMonitorLambda/src/exportTasks.ts` (the 90-day rule);
  `packages/docs/maintenance/analytics.md` (overview of the exports).
- `colin-ww/mtg-search`, `ROADMAP.txt` v0 "prep data": the same Scryfall → Parquet need. One pipeline here
  can feed it ([mtg-search #9](https://github.com/colin-ww/mtg-search/issues/9)).
- Google Sheets work in the chats (`docs/chats/`): the overlap formula with weights (Aug 15) and the
  ranking model (Jun 2) are the specs for A4 and A5.
- Scryfall's own repos (`scryfall/api-types`) for field names; `ahmattox/cube-cobra-google-sheets`.


## <a name="s9"></a>9. R gotchas from the port (all hit for real)

- **arrow in R is strict about types.** Named-list cells can't be converted at all; an empty `list()`
  cell in a list of strings fails ("Expecting a character vector"); a data frame column becomes a struct,
  a list of data frames a `list<struct>`; `bit64::integer64` becomes int64 while a plain double stays a
  double. That is why `as_col()` exists.
- **RcppSimdJson options:** `max_simplify_lvl = "list"` keeps JSON arrays as lists (a one-element array
  is never mistaken for a scalar), `empty_array = list()` keeps `[]` apart from `null`,
  `int64_policy = "integer64"` keeps big ints exact. `fload()` swallows unknown arguments: a wrong name
  (`int64_r_type`) does nothing and says nothing.
- **Closures per cell are slow.** The first `as_col()` used a purrr closure per value and was still
  running after 10 minutes. Whole-vector calls (`lengths()`, `list_c()`, `lapply()` over primitives)
  brought all seven files to ~1 min on a runner.
- `if (sys.nframe() == 0) main()` lets a script be `source()`d by tests without running it.
- `jsonlite::fromJSON()` is fine for small files and unusable for the 490 MB one.
- DuckDB's JSON schema inference: a key that never appears (e.g. `card_faces[].oracle_id` in
  `oracle_cards`) can't be selected, even with `sample_size = -1`. Fix: `read_json(columns = {...})`.
- **DuckDB 2.0** (R package 2.0.1, Dec 2026): the arrow lambda `x -> ...` is an error now; write
  `lambda x: ...`. `card_faces.mana_cost` on a list of structs fails: `list_transform(card_faces, lambda
  f: f.mana_cost)`; `card_faces[1].power` is fine (1-based).
- R's duckdb doesn't bundle the JSON extension: the first `read_json` downloads it from
  extensions.duckdb.org into `~/.duckdb` (fine on runners). Each new driver prints a note about
  `~/.duckdb`: `suppressMessages(duckdb::duckdb())`.
- duckdb → R: STRUCT = data-frame column, LIST = list column, UUID = character, BIGINT = double
  (`count(*)` too: cast with `::integer` when an int is wanted), DATE = Date.


## <a name="s10"></a>10. Links

- R: [arrow](https://arrow.apache.org/docs/r/), [dplyr](https://dplyr.tidyverse.org/), [purrr](https://purrr.tidyverse.org/),
  [vctrs](https://vctrs.r-lib.org/), [RcppSimdJson](https://dirk.eddelbuettel.com/code/rcpp.simdjson.html),
  [httr2](https://httr2.r-lib.org/), [Matrix](https://cran.r-project.org/package=Matrix)
- Tooling: [testthat](https://testthat.r-lib.org/), [lintr](https://lintr.r-lib.org/), [styler](https://styler.r-lib.org/),
  [pak](https://pak.r-lib.org/), [pointblank](https://rstudio.github.io/pointblank/)
- DuckDB: [R client](https://duckdb.org/docs/stable/clients/r.html), [JSON](https://duckdb.org/docs/stable/data/json/overview.html)
- Scryfall: [bulk data](https://scryfall.com/docs/api/bulk-data) (*unverified* from here), [API](https://scryfall.com/docs/api)
- GitHub Actions: [events incl. schedule](https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows)
- [CubeCobra](https://cubecobra.com/)
