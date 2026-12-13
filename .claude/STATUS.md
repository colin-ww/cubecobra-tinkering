# STATUS: cubecobra-tinkering (living doc, Claude-owned)

**Sections:** [⭐ Next](#next) · [1 Goals, in your words](#s1) · [2 Where it stands](#s2) · [3 Avenues](#s3) · [4 Plan + decisions](#s4) · [5 To-do](#s5) ([need](#s5-need), [should](#s5-should), [nice](#s5-nice)) · [6 Questions for you](#s6) · [7 Your MTG repos + chats](#s7) · [8 How this doc works](#s8) · [Log](#log)

- **Synced:** `0-claude` = `origin/main` @ `cdece3a` (Dec 12) + `.claude/`.
- **Sizes:** S = < ½ day · M = ½–2 days · L = > 2 days.
- How the data works → [`data-overview.md`](data-overview.md). Rules + how to run → [`CLAUDE.md`](CLAUDE.md). Detail → [`ideas.md`](ideas.md).


## <a name="next"></a>⭐ Next (Dec 13)

1. ✅ [PR #13](https://github.com/colin-ww/cubecobra-tinkering/pull/13) merged Dec 12: README = what it makes, sources, status; chats in `docs/chats/`.
2. **Merge [PR #14](https://github.com/colin-ww/cubecobra-tinkering/pull/14)** (A1): the `cards` table (Scryfall + CubeCobra, `oid2`, `pop`), the README status table rewritten by each run (now with a "printed up to the last full year" row: 30,028 cards, none missing), monthly runs. Then Claude runs it once on main, so the table shows a real run.
3. **A2 + movers** (my pick for next, S–M): top cards by colour / type / year, and what rose or fell between the Jul 20 and Nov 10 exports ([core-cubes.md](core-cubes.md#movers)). **Time-limited:** the Jul 20 export only survives as the Oct 18 run's artifact, which expires **2027-01-16**. First step: a tiny `pop` history file (S8).
4. **Q7** ([§6](#s6)): the study ([core-cubes.md](core-cubes.md)) says keep the core rule as is: tick or say otherwise.
5. **Answer Q1–Q4** whenever you want the "my cubes" reports (A7) and "your cubes vs all" (A4). Nothing else waits on them.


## <a name="s1"></a>1. Goals, in your words

Quotes, oldest first. Sources: the README notes, the chats in `docs/chats/` (main), your Dec 10 message.

- **Jul 2025** (README): overlap between (my) cubes: "Card name in a cube but not in 'uniques'"; dupes: "in both mb/main, or >1 copy mb"; "uniques addt rule: across all >1 copy"; weekly reports Mon 4p, Wed 4p, Sat 8a (MT).
- **Jun 2, 2026** (card ranking): "Want develop data driven way shortlist cards to review for inclusion in mtg cube. Baseline input x is pct of cubes on cube cobra each card is in." Factors (rarity, first printed < 2000, EDHREC rank, price, word count, ...) adjust it. "Shortlist maybe want 1-2k? Many will excl bc already reviewed, in cube or maybe board". Compare with "my current curated cube shortlist 1000".
- **Jun 29 – Jul 1** (cube overlap): a summary score for the overlap of 2 cubes; "match on less common card worth more than popular one"; lands left out ("lands is another dimension of cube design"); your duplicates count ×1.5; your cubes share 5–20 % and have 280–450 cards.
- **Sep 3–4** (S3 → Parquet, the chat behind the old `llm-convo.json`): "Basically want most card data, except not IMG illus or combo or non eng. For export/ just want cubes.json"; "I like oid2... Use that not any other id in processed data"; a few runs a year is enough. Then the wish list (Sep 4):
  - every pair of cubes: weighted Jaccard of their unique cards, `wgt = 1 + 5 * exp(-0.3 * pct.cubes)`; save that table
  - per cube: n cards, n unique, % pauper legal, % peasant legal, % commander-ish cards, 10/25/50/75/90th percentiles of `pct.cubes`, of year first printed and of weighted Jaccard vs the other cubes
  - per user with 1+ cube: n cubes, n with 0 followers, cubes by number of followers, percentiles of size, followers and median `pct.cubes`: "Trying to find weird patterns, ppl spamming or using cc for other things, to cut from future analysis. Eg maybe only going to use cubes w 1+ followers"
  - exclusions (e.g. cube size outside 150–1000) as a table, "like clinical trial"; "var names maybe pop= pct.cubes"
- **Dec 13**: the non-vintage cards you like ([non-vintage.md](non-vintage.md)); ideas for which cubes `pop` should count (size 150–800, distinct cards ≥ 40 %, no "clone" names, per-user h-index, lands 0–20 %, image / description / age signals, "if a rule cuts many 10+ follower cubes that's a red flag", an exclusion flow "from least to most controversial") → [core-cubes.md](core-cubes.md); "really don't mind non vint" except as a top-100 curiosity; "does this db have all vint legal cards printed 2025 or earlier?" (yes: 30,028, none missing; now a README row); trending older cube cards, "after control for year pub".
- **Dec 12**: "yes build the card table" · "really don't mind recency, every 90d grab scryfall and cc?"
- **Dec 10** (your message): "Maybe want general and useful mtg data bulk first, then do stuff with it?" · "Gonna grab bulk scryfall and cobra data and merge?" · "Top cube cards, overlap between cubes/boards? Dupes?" · "Cube card recommender for me? I can swipe cards say no yes like tinder???" · "place I could ask Claude to run mtg tinkering queries for me? Or maybe build my own little search or filter tool?? And or enhance data add cols I wanted to?? Like meta % of each card per yr in legacy???" · "Focus this repo is on data not search I think, nor cube cobra contribute to/pr work". In the README you want "when last ran and runs are working and how many cards identified and got all vintage legal or vint restricted cards", plus the sources and high-level stuff; how it runs is for Claude.
- **Claude's memory of you** (Oct 2026): "building a suite of data-driven tools to support cube curation and comparison ... Success looks like actionable ranked shortlists, meaningful similarity metrics between cubes, and eventually shareable web tools for the broader MTG community".

**My one-line reading:** a personal MTG data hub (CubeCobra + Scryfall, refreshed on its own) that answers cube questions: what's popular, how cubes compare, what to try in my cube. Tools on top come later.


## <a name="s2"></a>2. Where it stands (Dec 13)

**Done**
- CubeCobra export → 7 Parquet tables in R, GitHub Actions, green on main again Dec 12 (run 49029053249): 234,998 cubes, 39,290 cards in the export's card list. Ported from Python and checked identical on 2 exports (#4, #7, #12).
- Vintage coverage checked by hand against Scryfall (Dec 10): 32,495 of 32,504 legal + restricted cards are in the export's card list, but only 30,918 have CubeCobra card details (CubeCobra's `cards/*` are from May). Script: `.claude/scripts/coverage.R`. Dec 13: all 30,028 vintage legal + restricted cards printed up to 2025 are in both sources.
- Repo reorg: this branch, PR #13, mtg-search #9 (chats for it), fork--cubecobra #12 (gist).
- **In PR #14** (Dec 12, A1): `cards` = every Scryfall card (39,412) + CubeCobra (`pop`, ELO, picks), numbered with `oid2` (`ids/oid2.csv`, append-only); `scripts/status.R` rewrites the README status table each run (vintage coverage included, so `coverage.R` can go); monthly schedule + status commit. 86 tests; Dec 13: a "last full year" coverage row.

- Dec 13 studies, on `0-claude` only: [core-cubes.md](core-cubes.md) (which cubes `pop` counts, exclusion flow, red-flag check, six definitions compared, movers preview) and [non-vintage.md](non-vintage.md) (your handful, conspiracy / draft matters, top 100). Scripts: `core_defs.sql`, `movers.sql`, `non_vintage.R`.

**Not done** (goal → gap)
- No analysis yet: top cards, overlap, cube stats, shortlist, my-cubes reports.
- Cube card lists still use CubeCobra's index numbers, not `oid2` ("use oid2 not any other id in processed data", Sep 3).


## <a name="s3"></a>3. Avenues (ranked; my rec in bold)

| # | What | Why (your words) | Size |
|---|---|---|---|
| **A1** ✔ #14 | **Card hub:** Scryfall `oracle_cards` (+ first printed, from `default_cards`) merged with CubeCobra by oracle id. One row per card: `oid2`, name, type, colours, mana value, rarity, first printed, legalities (vintage, legacy, pauper, ...), price, `pop`, CubeCobra ELO and picks. Each run also rewrites the README status table; weekly schedule | "general and useful mtg data bulk first"; "got all vintage legal or vint restricted"; the base for everything below | M |
| A2 | **Popularity + top cards:** `pop` per card from `cubes`; top N overall and by colour, type, year; **movers** between exports (paired cubes; preview in [core-cubes.md](core-cubes.md#movers)) | "Top cube cards"; feeds weights and shortlists | S |
| A3 | **Cube stats + exclusion flow:** the Sep 4 per-cube and per-user tables; which cubes to drop (spam, size, 0 followers). *Flow done once, by hand: [core-cubes.md](core-cubes.md); tables not built* | Sep 4 wish list | S–M |
| A4 | **Cube similarity** (weighted Jaccard). All pairs of 235k cubes is ~2.8e10 pairs, so: *your cubes vs all* first (seconds), then top-k neighbours within the filtered set (sparse matrix product, in chunks) | Jun–Jul chats + Sep 4 | M |
| A5 | **Shortlist / recommender:** `log(pop) + Σ log(factor)` (the Jun 2 model): ranked candidates not in your cube | Jun 2 | S–M |
| A6 | **Swipe** (yes / no, Tinder-style): a phone page showing A5's cards one at a time; your swipes are saved, and Claude reads them and re-tunes the factors | Dec 10 | M |
| A7 | **My cubes:** fetch them via CubeCobra's API (with maybeboard): overlap with "uniques", dupes, weekly | Jul 2025 README | M, waits on Q1–Q3 |
| A8 | **Ask-Claude query room:** a session on `0-claude` downloads the latest artifact and answers questions with dplyr or DuckDB; useful answers saved in `.claude/queries/` | Dec 10 | S |
| A9 | **Legacy meta %** per card per year: needs decklists (MTGO results, MTGTop8, ...). Check each source's terms first | Dec 10 | M–L, source TBD |
| — | Search / filter tool | belongs in `mtg-search`; this repo can feed it data (A1) | — |
| — | Static "card → `pop`" file published per run, for Sheets or web tools | Claude's memory of your goals | S, after A2 |

From the Cowork chat (Oct 1): a cube-swap review (in/out ideas for your cube from recent sets) and a spoiler-season watch. Both are A5 with a "new cards only" filter.


## <a name="s4"></a>4. Plan + decisions

**Decided**
- **D1** (Oct 18): R, not Python. Python retired Dec 10 (#12).
- **D2**: Parquet out, as a GitHub artifact (90 days); no data in the repo.
- **D3** (Sep 3): `oid2` = your own short integer card id (1 to ~40k) in processed data; `pop` = share of cubes that play a card.
- **D4** (Dec 10): focus on data. Search → `mtg-search`; CubeCobra PRs → `fork--cubecobra`.
- **D5** (Dec 10): `0-claude` + `.claude/`, as in `sc-nts-sample`. README = what, sources, status; `.claude/CLAUDE.md` = how.
- **D6** (Dec 12, O1): first build = A1 ("yes build the card table").
- **D7** (Dec 12, O2): **monthly** (2nd, 09:37 UTC) + by hand. You said every 90 days is enough; monthly because GitHub switches a schedule off after 60 quiet days (public repo) and artifacts expire after 90. No change detection: not worth it at this cadence.
- **D8** (Dec 12, O3): each run on main commits the README status table (and new card ids), from a separate job with `contents: write`.
- **D9** (Dec 12, O4): `oid2` = append-only `ids/oid2.csv` in git (1.7 MB); new cards get the next numbers, oldest first. First numbering: by first printed, then name (Black Lotus 18, Lightning Bolt 145).
- **D10** (Dec 12): `pop` = share of core cubes (150–1,000 cards, ≥ 1 follower: your Sep 4 steps 1–2; 20,714 cubes); `pop_all` = all non-empty public cubes. A card counts once per cube. Q7 checks this with you; the Dec 13 study says keep it ([core-cubes.md](core-cubes.md)).

**Open** (my lean in italics)
- **O5** what "uniques" means, card identity, which boards: Q1–Q3.
- **O6** where reports go (job summary, issue, push to phone, Pages). *Job summary + issue first.*
- **O7** history. *Store nothing yet: the API's `?date=` returns a cube as it was.*
- **O8** licence: none yet. *Permissive, as in the ban-history chat.*
- **O9** fix the two mislabelled keys (`metadatadict` → `oracle_id`, `oracleTagDict` → `card_index`). *Do it with A1.*


## <a name="s5"></a>5. To-do

### <a name="s5-need"></a>Need

| # | What | Who | Size |
|---|---|---|---|
| N1 | ✅ Merge PR #13 (Dec 12) | you | S |
| N2 | ✅ Say go for A1 (Dec 12) | you | S |
| N3 | ✅ A1: card table + self-updating status + monthly schedule: PR #14 | Claude | M |
| N5 | Merge PR #14 | you | S |
| N6 | After #14: run it on main; drop `.claude/scripts/coverage.R` (status.R does it); CLAUDE.md layout + how-to | Claude | S |
| N4 | Q1–Q3, before any my-cubes report | you | S |

### <a name="s5-should"></a>Should
- **S1** A2 top cards (`pop` is in `cards` now).
- **S8** `pop` history, committed by the monthly job: per export one small file (oracle id, export date, `n_cubes`, `n_cubes_all`, the totals; ~1.5 MB), seeded with the Jul 20 export from the Oct 18 artifact. Counts only, no cube lists, so it fits the "no data in the repo" rule the same way `ids/oid2.csv` does: *say if you disagree*. Needed for movers over time.
- **S7** cube card lists as `oid2` (a list column in `cubes`, or a long cube × card table), so nobody touches CubeCobra's index numbers again.
- **S2** O9 key names; integer index columns (now strings: "0", "1", ...).
- **S4** a licence file (O8).
- **S5** convert `cards/indexToOracle.json` too, so `oracle_tag_dict` can be decoded.
- **S6** archive or delete the empty `cubecobra-top-cubes` and `cubecobra-card-rank` ([§7](#s7)).

### <a name="s5-nice"></a>Nice
- A3–A9 ([§3](#s3)).
- a schema snapshot test (names + types per table): nothing compares R to a reference any more.
- `.lintr`, if lint noise starts to matter.


## <a name="s6"></a>6. Questions for you

1. **Q1 "uniques"** (Jul 2025 notes): a cube of yours called "uniques"? The cards you own one copy of? Your de-duplicated card list (the Jun 30 chat calls that "my unique col")?
2. **Q2** "same card" = oracle id, any printing? *My lean: yes.*
3. **Q3 boards:** overlap on mainboards only; dupes = mainboard vs maybeboard, plus >1 copy on the maybeboard?
4. **Q4** your cube(s) on CubeCobra: ids or links? Needed for A4 (yours vs all), A5 and A7.
5. **Q5** Legacy meta %: which source would you trust (MTGO results, MTGTop8, MTGGoldfish, ...)?
6. ~~**Q6** weekly runs, with a commit per run?~~ You: every 90 days is enough. Done as monthly + a commit per run (D7, D8): say if you'd rather have fewer commits.
7. **Q7** `pop` counts only "core" cubes: 150–1,000 cards and ≥ 1 follower (your Sep 4 steps 1–2), 20,714 of 234,998 (8.8 %). Too strict? **Study (Dec 13): no, keep.** The follower rule is almost all of it (130k of 150k sized cubes have none); 150–800, no clone names, a distinct-cards floor and per-user h-index rules all give the same ranking (ρ ≥ 0.998); dropping the follower rule moves levels ~3 points, ranks stay close (ρ 0.97); lands / image / size rules cut well-followed cubes ([core-cubes.md](core-cubes.md#red)). `pop_all` = all non-empty cubes is there too.
8. **Q8** your Dec 13 message ended "Session originally built from -" and stopped. What came after?
9. **Q9** "half" in your non-vintage list: the four Unstable `Half-X, Half-Y` cards? ([non-vintage.md](non-vintage.md))


## <a name="s7"></a>7. Your MTG repos + chats (Dec 11)

| repo | vis. | what | state |
|---|---|---|---|
| `cubecobra-tinkering` | public | this: MTG data hub | active |
| `mtg-search` | private | Scryfall-like search tool (parser, data, UI) | 7 open PRs + issue #8 (Oct 16); its chat list: [#9](https://github.com/colin-ww/mtg-search/issues/9) |
| `fork--cubecobra` | public | your CubeCobra fork, for upstream PRs | PRs #2, #3, #11 and issues #4–#10 open; gist: [#12](https://github.com/colin-ww/fork--cubecobra/issues/12) |
| `mtg-ban-history` | public | banned/restricted history dataset (Aug 2026) | last push Sep 6 |
| `mtg-house-rules` | public | house rules | not relevant here (you said) |
| `mtg` | private | "cubes, links, misc." | README only (Sep 24) |
| `cubecobra-top-cubes` | public | empty: title-only README | 1 commit (2025-07-17), no PRs, no Claude sessions |
| `cubecobra-card-rank` | public | empty: title-only README | same |

- `cubecobra-top-cubes` and `cubecobra-card-rank` match A2/A4 and A5 here. *Suggest: archive them and keep it all in this repo.*
- No "cube differ" repo exists. The closest thing is A4 here (and CubeCobra's own cube compare page).
- Gist: you have one (probably CubeCobra fork notes). This session can't list gists, so fork--cubecobra #12 asks you for the link.
- Chats: the 9 about this repo are in `docs/chats/` (main), with links to the MTG ones that came up but aren't about it. mtg-search's list is its issue #9.


## <a name="s8"></a>8. How this doc works

- Claude owns it, on `0-claude` only. Update at the end of each session: tick items, add new ones, one log line.
- Your words go in §1 as quotes with a date; don't paraphrase them away.
- Numbers (rows, sizes, dates) come from a run or a script, with their date.


## <a name="log"></a>Log

- **2026-12-13** · same session · Your Dec 13 message: filed the non-vintage cards ([non-vintage.md](non-vintage.md)); tried your cube-definition ideas ([core-cubes.md](core-cubes.md): exclusion flow, red-flag check, six definitions: keep the rule); checked vintage coverage up to 2025 (30,028, none missing) and added it as a README row in PR #14 (`2afcbc5`); found the Jul 20 export in the Oct 18 artifact (expires Jan 16): movers preview. PR #14 still open, green.
- **2026-12-12** · same session · A1 built, [PR #14](https://github.com/colin-ww/cubecobra-tinkering/pull/14): `cards` (39,412 cards, 61 columns), `oid2` file, status table written by each run, monthly runs. Badge was red because the last run *on main* was the Oct 18 crash: ran it on main, green. Your "Session orig built" question: couldn't find the phrase; guessed the log's "same session" (= this one Claude Code session, started Oct 18).
- **2026-12-12** · same session · PR #13: you asked card list vs card details, and whether the 1,586 are post-May 20 (yes, all of them). Answered on the PR; the README now says "known to the cube export" vs "CubeCobra card info" (0056824). You merged it the same day (`cdece3a`); `0-claude` synced.
- **2026-12-11** · [session](https://claude.ai/code/session_01SGKVomhw6Mi82eknXejwQg) · Reorg: README for outputs, sources and status (PR #13); 9 chats copied to `docs/chats/`; `0-claude` + `.claude/` created (roadmap → STATUS + data-overview, implementation ideas → ideas); vintage coverage checked against Scryfall (`scripts/coverage.R`); MTG repos surveyed; issues mtg-search #9 (chats) and fork--cubecobra #12 (gist).
- **2026-10-18 → 12-10** · same session · Python crash fixed (#4); R port + parallel parity runs (#7); docs (#6); Python retired (#12). Parity: 7 of 7 tables identical on the Jul and Nov exports.
