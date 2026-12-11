# Chats this repo grew out of

Copied on 2026-12-11 from my private chat archive (`llm-history`, 461 chats), the ones about this repo's
data and goals. Claude's thinking and memory-tool blocks are left out (they can hold personal notes); each
file links to the full chat, which only I can open. ★ = most relevant.

| date | chat | prompts | why it matters here |
|---|---|--:|---|
| 2026-09-03 → 09-04 | ★ [🔮 S3 bucket download and index system explained](2026-09-04_1d_11p_s3-bucket-download-and-index-system-explained.md) | 11 | **The chat behind the old `llm-convo.json` placeholder.** CubeCobra's export and index system, why JSON, JSON → Parquet in CI (the first workflow came out of it). Ends with my analysis wish list: weighted Jaccard for every pair of cubes, stats per cube and per user, an exclusion flow, `oid2` as my own short card id |
| 2026-06-29 → 07-01 | ★ [Cube overlap similarity scoring](2026-07-01_2d_23p_cube-overlap-similarity-scoring.md) | 23 | How to score overlap between two cubes: Jaccard vs Dice etc., weight rare cards more than staples, lands out, duplicates ×1.5 |
| 2026-06-02 | ★ [MTG cube card ranking formula](2026-06-02_0d_4p_mtg-cube-card-ranking-formula.md) | 4 | A shortlist of cards to review for my cube: start from "% of cubes that play it", adjust with factors (rarity, first printed, price, ...) in log space |
| 2026-08-15 | [Weighted Jaccard similarity formula](2026-08-15_0d_7p_weighted-jaccard-similarity-formula.md) | 7 | The overlap formula in Google Sheets, with per-card weights |
| 2026-05-19 | [Choosing between Python and TypeScript for MTG cube projects](2026-05-19_0d_4p_choosing-between-python-and-typescript-for-mtg-cube-projects.md) | 4 | Which language for MTG tools; web apps vs scripts vs spreadsheets |
| 2026-06-29 | [Google sheets - cube cobra, scryfall](2026-06-29_0d_2p_google-sheets-cube-cobra-scryfall.md) | 2 | Scryfall's and CubeCobra's Google Sheets add-ons |
| 2026-08-16 | [Mobile spreadsheet tools for MTG data](2026-08-16_0d_2p_mobile-spreadsheet-tools-for-mtg-data.md) | 2 | Where to tinker with MTG data on a phone |
| 2026-08-22 → 08-23 | [MTG ban list database and search tool](2026-08-23_1d_4p_mtg-ban-list-database-and-search-tool.md) | 4 | Banned/restricted history as a dataset (goes with `mtg-ban-history`); relevant to the vintage-restricted check |
| 2026-08-23 | [Permissive license for MTG dataset tool](2026-08-23_0d_2p_permissive-license-for-mtg-dataset-tool.md) | 2 | A licence for an MTG data repo (this one has none yet) |

## Came up in the search, but not about this repo

Links only (private).

**Search syntax and CubeCobra code** (→ `mtg-search`, `fork--cubecobra`)

| date | chat | prompts |
|---|---|--:|
| 2026-03-11 → 07-02 | [Cube Cobra filter parsing issues with Scryfall syntax](https://github.com/colin-ww/llm-history/blob/main/claude/md/no-project/2026-07-02_113d_22p_cube-cobra-filter-parsing-issues-with-scryfall-syntax.md) | 22 |
| 2026-02-01 | [Cube Cobra filter box less-than-or-equal operator](https://github.com/colin-ww/llm-history/blob/main/claude/md/no-project/2026-02-01_0d_7p_cube-cobra-filter-box-less-than-or-equal-operator.md) | 7 |
| 2026-06-27 | [Managing PR branches and feature notes in forked repo](https://github.com/colin-ww/llm-history/blob/main/claude/md/no-project/2026-06-27_0d_6p_managing-pr-branches-and-feature-notes-in-forked-repo.md) | 6 |
| 2026-06-06 | [Analyzing lucky paper site source code](https://github.com/colin-ww/llm-history/blob/main/claude/md/no-project/2026-06-06_0d_7p_analyzing-lucky-paper-site-source-code.md) | 7 |
| 2026-01-30 | [Regex for repeated words around numbers](https://github.com/colin-ww/llm-history/blob/main/claude/md/no-project/2026-01-30_0d_6p_regex-for-repeated-words-around-numbers.md) | 6 |
| 2026-10-16 | [LLM ethics and open source code](https://github.com/colin-ww/llm-history/blob/main/claude/md/no-project/2026-10-16_0d_1p_llm-ethics-and-open-source-code.md) | 1 |

**Other MTG projects and tools**

| date | chat | prompts |
|---|---|--:|
| 2026-08-22 → 08-26 | [MTG ban announcement Japanese references and archiving](https://github.com/colin-ww/llm-history/blob/main/claude/md/no-project/2026-08-26_4d_13p_mtg-ban-announcement-japanese-references-and-archiving.md) (mtg.wiki edits) | 13 |
| 2026-09-30 → 10-01 | [Using Claude Cowork on phone and web](https://github.com/colin-ww/llm-history/blob/main/claude/md/no-project/2026-10-01_1d_6p_using-claude-cowork-on-phone-and-web.md) (3 MTG task ideas, kept in STATUS) | 6 |
| 2026-08-16 | [TEXTJOIN empty cell handling in Google Sheets](https://github.com/colin-ww/llm-history/blob/main/claude/md/no-project/2026-08-16_0d_2p_textjoin-empty-cell-handling-in-google-sheets.md) (my cube sheet) | 2 |

**MTG play and trivia**

| date | chat | prompts |
|---|---|--:|
| 2026-01-30 | [Life // Death's legacy reanimation ranking](https://github.com/colin-ww/llm-history/blob/main/claude/md/no-project/2026-01-30_0d_19p_life-death-s-legacy-reanimation-ranking.md) | 19 |
| 2026-07-19 | [Richard Garfield's MTG evolution and legacy](https://github.com/colin-ww/llm-history/blob/main/claude/md/no-project/2026-07-19_0d_4p_richard-garfield-s-mtg-evolution-and-legacy.md) | 4 |
| 2026-02-08 | [Eternal weekend entry fees and prize support](https://github.com/colin-ww/llm-history/blob/main/claude/md/no-project/2026-02-08_0d_4p_eternal-weekend-entry-fees-and-prize-support.md) | 4 |
| 2026-03-26 | [MTG archetype characteristics across formats](https://github.com/colin-ww/llm-history/blob/main/claude/md/no-project/2026-03-26_0d_4p_mtg-archetype-characteristics-across-formats.md) | 4 |
| 2026-03-26 | [Fast mana legacy staples and restrictions](https://github.com/colin-ww/llm-history/blob/main/claude/md/no-project/2026-03-26_0d_1p_fast-mana-legacy-staples-and-restrictions.md) | 1 |
| 2026-02-01 | [Modern Horizons 3 enabling Oops All Spells in Legacy](https://github.com/colin-ww/llm-history/blob/main/claude/md/no-project/2026-02-01_0d_7p_modern-horizons-3-enabling-oops-all-spells-in-legacy.md) | 7 |
| 2026-01-30 | [Memory journey and legacy preservation](https://github.com/colin-ww/llm-history/blob/main/claude/md/no-project/2026-01-30_0d_5p_memory-journey-and-legacy-preservation.md) | 5 |
| 2026-01-30 | [Shifting Woodland infinite titans combo](https://github.com/colin-ww/llm-history/blob/main/claude/md/no-project/2026-01-30_0d_4p_shifting-woodland-infinite-titans-combo.md) | 4 |
| 2026-03-20 | [Dryad Arbor mana ability clarification](https://github.com/colin-ww/llm-history/blob/main/claude/md/no-project/2026-03-20_0d_1p_dryad-arbor-mana-ability-clarification.md) | 1 |
| 2026-01-30 | [Enchantments and tapping in Magic](https://github.com/colin-ww/llm-history/blob/main/claude/md/no-project/2026-01-30_0d_2p_enchantments-and-tapping-in-magic.md) | 2 |
| 2026-03-29 | [MTG cube draft phrases and references](https://github.com/colin-ww/llm-history/blob/main/claude/md/no-project/2026-03-29_0d_3p_mtg-cube-draft-phrases-and-references.md) | 3 |
| 2026-10-20 | [MTGO leagues house cut](https://github.com/colin-ww/llm-history/blob/main/claude/md/no-project/2026-10-20_0d_1p_mtgo-leagues-house-cut.md) | 1 |

Hits on words like "parquet" or "legacy" in chats that aren't about MTG (work, home, general tech) are
left out on purpose: this repo is public.

Not in the archive: chats before 2025-11-20 (the archive starts then; my July 2025 README notes are older)
and Claude Code sessions (the archive holds claude.ai chats only).
