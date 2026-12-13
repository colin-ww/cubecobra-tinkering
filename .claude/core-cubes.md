# Which cubes should `pop` count? (study, Dec 13)

Your Dec 13 ideas, tried on the 2026-11-10 export. Re-run: `duckdb -c ".read .claude/scripts/core_defs.sql"`
(from a checkout with `processed/`, ~1 min). Movers section: `.claude/scripts/movers.sql`.

**Sections:** [Short answer](#short) · [What the export has](#has) · [Exclusion flow](#flow) · [Red-flag check](#red) · [Signals](#signals) · [Definitions compared](#defs) · [Movers](#movers)


## <a name="short"></a>Short answer

- **Keep the rule as is** (150–1,000 cards, ≥ 1 follower). Every follower-based variant gives the same card ranking (Spearman ≥ 0.998 against today's, top-100 overlap 99). 150–800 drops 398 cubes, "no clone name + distinct ≥ 40 %" another 770; the median card in the top 360 moves 0.00 and 0.14 points.
- **The follower rule is nearly the whole rule.** 20,714 = 8.8 % of the 234,998 public cubes (9.4 % of the non-empty). 22,314 cubes have ≥ 1 follower at any size; the size rule only removes 1,600 of them. 130k of the 150k properly sized cubes have 0 followers.
- **Dropping it** (117,500 cubes that look clean) shifts levels by ~3 points in the top 360 (Bolt 56.5 → 53.4 %), ranks stay close (ρ 0.972, top-100 overlap 94). Not worth a second column: `pop_all` already shows the wide view.
- **Composition rules fail your red-flag test** (below): lands > 20 % cuts `100 Ornithopters` (3rd most followed cube), size ≤ 800 cuts `Tom's Commander Cube` (1,055 followers). Don't add them.
- **Spam isn't the main issue.** Empty + clone-named + mostly-duplicate cubes = 38,059 (16.2 % of all). Of the 146,948 cubes with 150–800 cards, 117,500 (80 %) pass every composition filter, and 99,222 of those (84 %) have 0 followers: friend-group and abandoned cubes. The export can't tell "played" from "never opened".


## <a name="has"></a>What the export has (and doesn't)

| Idea | In the export? |
|---|---|
| size, followers, name ("clone"), image, last edit, owner id | yes (`cubes`) |
| distinct cards / cards, lands %, colour shares, share of cards in the top-10 % most played | yes, from the card lists (cheap) |
| owner h-index, owner follows any cube, several cubes by one owner | yes, from `owner_id` + `following` |
| created date, edited after day 1, owner existed before the cube | **only for old ids**: Mongo ids (24 hex) start with a timestamp; 28 % of cubes (66,578) have one, the other 72 % have random UUIDs |
| short url / nickname, description, number of edits, profile images, user's own followed cubes beyond `following`, number of drafts | **no** (drafts live in `decks/`, `picks/`, `cubeInstances/`: 2+ GB per 1,000 files, not downloaded) |

Owners almost never follow their own cube (210 of 20,714), so "≥ 1 follower" means someone else.


## <a name="flow"></a>Exclusion flow (all public cubes, least → most controversial)

| Step | Removed | Left |
|---|---:|---:|
| all public cubes | | 234,998 |
| empty | 15,458 | 219,540 |
| 1–149 cards | 64,265 | 155,275 |
| > 800 cards | 8,327 | 146,948 |
| "clone" in the name (17,217 start with "Clone of") | 15,619 | 131,329 |
| distinct cards < 40 % of cards | 2,502 | 128,827 |
| lands > 20 % or < 10 % of cards among the top-10 % most played | 11,327 | 117,500 |
| **0 followers** | 99,222 | **18,278** |

Today's core (150–1,000, ≥ 1 follower) = 20,714, which is 2,436 more than the 18,278: cubes with followers that the size cap (801–1,000 cards) or a composition rule (clone name, duplicates, land-heavy, off-meta set cubes) would cut.


## <a name="red"></a>Red-flag check

Your test: a rule that cuts many well-followed cubes is suspect. Top 1,000 = 19+ followers; 1,920 cubes have 10+.

| Rule (alone) | Cut | of top 1,000 | of 10+ followers | of any follower | Verdict |
|---|---:|---:|---:|---:|---|
| empty | 15,458 | 0 | 0 | 23 | safe |
| name has "clone" | 17,662 | 1 | 1 | 591 | safe |
| distinct < 40 % of cards | 5,384 | 11 | 19 | 347 | safe |
| top-10 % cards < 10 % of the cube | 15,570 | 19 | 45 | 626 | borderline (set cubes: `Final Fantasy Set Cube`, `Unplayables Cube`) |
| > 800 cards | 8,327 | 34 | 66 | 868 | cuts `Tom's Commander Cube` (1,055) |
| < 150 cards | 64,265 | 43 | 92 | 1,107 | cuts `Battle Box` (560), `Nomad Micro` (253) |
| default image (top 2 of the image urls) | 123,618 | 40 | 102 | 5,163 | **fails**: 6 % of default-image cubes have followers |
| lands > 20 % | 19,219 | 70 | 125 | 1,084 | **fails**: `100 Ornithopters` (1,642), `Neoclassical Cube`, `Hypercube` |


## <a name="signals"></a>Signals: share of 150–1,000-card cubes with ≥ 1 follower

| Signal | Share followed | Reading |
|---|---|---|
| overall | 13.7 % | |
| clone in name | 3.5 % (vs 15.0 %) | clones are copies; rarely followed |
| old-style id (created before ~2023) | 21.0 % (vs 10.2 %) | age: old cubes had time to collect followers. The core is 50 % old ids vs 33 % of all sized cubes: a mild lean to older cubes |
| owner follows a cube | 19.7 % (vs 8.9 %) | engaged users; partly circular (they follow each other) |
| edited after day 1 (old ids only) | 25.5 % (vs 8.7 %) | the strongest cheap signal, but only for 28 % of cubes |
| owner older than 1 day when the cube was made | 20.9 % (vs 21.2 %) | **no signal**, drop |
| owner has 1 / 2 / 3 / 6+ cubes | 12.4 / 13.3 / 13.6 / 14.2 % | weak |
| default image | 6.3 % and 9.1 % (the two most used images) | the next 8 images (~1,500 cubes each) sit at 2–5 %; the 3rd most used image is the MTGO Vintage Cube's (clones copy it) |
| distinct ÷ cards | 11–13 % for ≥ 0.6, 5–8 % below 0.4 | histogram: 113,535 cubes at 1.0, 52,173 at 0.9–1.0, 5,384 below 0.4 |
| top-10 % share | 9 % below 10 %, 15–17 % above 60 % | weak; and circular: clones of popular cubes inflate which cards are "top" |

Exact duplicates: 746 core cubes share their card list with another core cube (261 lists), 3.6 %.


## <a name="defs"></a>Definitions compared (vintage legal + restricted cards)

| | Rule | Cubes | Also in today's core | Not in it | Spearman vs today | Top-100 overlap | Median change, top 360 | Top 3 (% of cubes) |
|---|---|---:|---:|---:|---:|---:|---:|---|
| d0 | **today**: 150–1,000, ≥ 1 follower | 20,714 | | | | | | Bolt 56.5, Counterspell 52.9, Abrade 51.3 |
| d1 | 150–800, ≥ 1 follower | 20,316 | 20,316 | 0 | 0.9993 | 99 | 0.00 pt | same |
| d2 | d1, no "clone", distinct ≥ 40 % | 19,546 | 19,546 | 0 | 0.9989 | 99 | 0.14 | same |
| d4 | per owner, the cube ranked r by followers counts if 2 × followers ≥ r (your "half h-index") | 17,951 | 17,951 | 0 | 0.9982 | 99 | 0.68 | Bolt 57.9, Counterspell 54.2, Abrade 52.6 |
| d5 | owner's best cube always counts, rank r needs r − 1 followers; no "clone", distinct ≥ 40 % | 59,267 | 17,127 | 42,140 | 0.9749 | 95 | 2.31 | Bolt 55.0, Counterspell 50.3, Llanowar Elves 48.0 |
| d3 | no follower rule: 150–800, no "clone", distinct ≥ 40 %, lands ≤ 20 %, top-10 % share ≥ 10 % | 117,500 | 18,278 | 99,222 | 0.9721 | 94 | 2.91 | Bolt 53.4, Counterspell 48.7, Faithless Looting 47.3 |

- d1, d2, d4 are subsets of today's core: they only take cubes out, and the ranking doesn't notice.
- d5 and d3 bring in cubes nobody follows; they shift levels by 2–3 points and swap 5–6 of the top 100 cards.
- "Hard" rules (h-index, per-user dedupe) matter if you want users weighted equally. They don't change which cards are popular.


## <a name="movers"></a>Movers: Jul 20 → Nov 10 (preview for "trending")

The Oct 18 run's artifact (`cubecobra-parquet`, expires **2027-01-16**) is the 2026-07-20 export: 215,976 cubes, 19,266 core. Panel = 19,110 cubes that were core in July and still exist.

- Cubes change slowly: the median card moves −0.01 points in 113 days; the biggest movers ±0.5 points.
- Older cards (printed ≤ 2024) that rose most, adjusted for print year: Grindstone +0.47 points (+26 %), Painter's Servant +0.46 (+38 %, the two are a combo), Urza's Bauble +0.39, Cut Down +0.38, Ivora +0.35, Sylvan Safekeeper +0.32. Fell: Ramunap Excavator −0.52, Chrome Host Seedshark −0.40, Jace, the Mind Sculptor −0.39.
- **"Rose the most in 2026" can't be done from exports**: the bucket lists only the current export (every key dated 2026-11-10; the version listing is 403), so Jul 20 is the earliest we have. Options: (a) keep a tiny per-export history from now on (per card: `n_cubes`, `n_cubes_all`, the totals; ~1.5 MB per export), seeded with Jul 20; (b) CubeCobra's API `?date=` for a sample of cubes (100 requests a minute: ~2,000 cubes per date in 20 minutes).
