# CLAUDE.md

Notes for Claude/LLMs (and humans) working on this repo.
- **Goals, status, plan, to-do: [`.claude/STATUS.md`](STATUS.md).** Read it first (⭐); keep it current.
- **How the data works** (CubeCobra export, API, Scryfall, ids, gotchas): [`.claude/data-overview.md`](data-overview.md). Look things up there before re-deriving them; fix it when the data says otherwise.
- Detailed ideas (packages, formats, sketches, links, R gotchas): [`.claude/ideas.md`](ideas.md).
- Studies: which cubes `pop` counts → [`core-cubes.md`](core-cubes.md); non-vintage cards the user likes + top 100 → [`non-vintage.md`](non-vintage.md).

**Branch `0-claude`** = `main` + Claude-only files in `.claude/` (same setup as `colin-ww/sc-nts-sample`).
- `.claude/CLAUDE.md` is loaded at session start like a root `CLAUDE.md`, but only on this branch: start sessions on `0-claude`
- sync: `git checkout 0-claude && git fetch origin main && git merge origin/main`
- Claude commits `.claude/` changes **straight to `0-claude`** (no PR) and pushes only `0-claude`, not the session's own `ccr-*` branch
- PRs to `main`: branch from `origin/main`, best in a worktree (`git worktree add ../<name> -b claude/<name> origin/main`), so `.claude/` never lands on `main`


## What this is

**Public** repo: MTG data for cube tinkering (the user drafts cubes and plays Legacy).
- now: CubeCobra's public export (S3) → 7 Parquet tables, in R, by a GitHub Actions workflow (run by hand)
- next: Scryfall merged in as one card table, then analyses (popularity, cube overlap, shortlists) ([STATUS §3](STATUS.md#s3))
- focus is **data**. Search tools → `colin-ww/mtg-search`; CubeCobra code contributions → `colin-ww/fork--cubecobra`
- the user doesn't care how it works. `README.md` (main) = what it makes, sources, status (they care about: last run, runs green, how many cards, all vintage legal + restricted cards in); this file = how


## Layout (main, Dec 11)

- `scripts/convert_to_parquet.R`: the converter (RcppSimdJson parses, `as_col()` types, arrow writes); `scripts/download_raw.sh`: the 9 files, 4 curls at a time
- `tests/testthat/test-convert.R`: 27 expectations on tiny fixtures (incl. the leaked ObjectID)
- `.github/workflows/cubecobra-sync.yml`: tests → download → MATCH/MISMATCH check → convert → artifact `cubecobra-parquet` (90 days). Runs by hand and on PRs that touch `scripts/`, `tests/`, `DESCRIPTION` or itself. `blank.yml` = GitHub's "CI" starter; `dependabot.yml` = github-actions only
- `DESCRIPTION`: R dependencies for pak / `setup-r-dependencies` (not a package)
- `docs/chats/`: the user's chats this repo grew out of (copied, thinking + memory blocks removed; PR #13)
- **`.claude/`** (this branch): `STATUS.md` (living, Claude-owned), `data-overview.md` (reference), `ideas.md`, `core-cubes.md`, `non-vintage.md` (studies), `scripts/` (Claude's helpers: `coverage.R` = vintage coverage vs Scryfall, the numbers in the README status; `core_defs.sql`, `movers.sql` = DuckDB, run from a checkout with `processed/`; `non_vintage.R`)
- history: the Python converter and the parallel parity workflow, until Dec 10: `git show 3793e71:<path>`


## How to run and test

```sh
scripts/download_raw.sh                    # ~780 MB into raw/ (git-ignored)
Rscript scripts/convert_to_parquet.R       # -> processed/*.parquet, one [OK] line per file
Rscript -e 'testthat::test_dir("tests/testthat", stop_on_failure = TRUE)'
Rscript .claude/scripts/coverage.R <dir>   # vintage coverage; <dir> caches its downloads
```
- dependencies: `DESCRIPTION`. The cloud env has no RcppSimdJson: `install.packages("RcppSimdJson")` (binary from PPM, seconds)
- the whole conversion: ~1 min on a GitHub runner, 2–3 min in a sandbox; peak RAM ~3 GB (`cubes.json`)
- CI by hand: Actions → "CubeCobra export -> Parquet" → Run workflow, or `gh api -X POST repos/colin-ww/cubecobra-tinkering/actions/workflows/cubecobra-sync.yml/dispatches -f ref=main`
- results: the job log prints the `[OK]` lines and file sizes; the artifact is on the run's page


## Conventions

- R; **tidyverse strongly preferred** over base, native pipe `|>` (magrittr `%>%` only when `.` saves a lot of typing). DRY, long pipe chains, few intermediate objects; `\(x)` for short lambdas
- attach dplyr, purrr, vctrs as the scripts do; everything else `pkg::fn()`. Comments say why
- the user's layout: assignment alone on its line with the chain below it; 1 argument per line when a call doesn't fit; name the args of multi-arg calls; header `# Drafted by LLM (YYYY-Mon), ...` on Claude's files
- styler on new scripts only, never on existing files unprompted
- testthat, tiny hand-made fixtures, offline
- names the user chose: **`oid2`** = their own short integer card id in processed data (Sep 2026), **`pop`** = share of cubes that play a card. Use them


## Session routine

- start: read `STATUS.md` (⭐ first); fetch and merge `origin/main` if `0-claude` is behind
- end: update `STATUS.md` (tick/add items, one log line with the session link), commit to `0-claude`, push


## In a cloud session

- R 4.6 + tidyverse + arrow + duckdb preinstalled; RcppSimdJson isn't (see above)
- network: the user's env has full internet (CubeCobra S3, Scryfall). Scryfall API calls need a User-Agent and `Accept: application/json`; bulk files are gzipped JSON Lines (`jsonl_download_uri`)
- GitHub: `gh api` REST only (no GraphQL). Gist and user-level endpoints are blocked, and so are writes to repo settings (e.g. code scanning)


## Don't

- commit data (`raw/`, `processed/`, Parquet), or anything personal or work-related: **this repo is public**. Chats copied in: drop thinking and memory blocks, scan the rest for personal details first
- let `.claude/` into a PR to `main`
- mix CubeCobra's two card-index spaces ([data-overview §1](data-overview.md#s1))
- build the "my cubes" reports before the user answers STATUS Q1–Q3
