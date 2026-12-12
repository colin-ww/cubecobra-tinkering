---
title: "MTG cube card ranking formula"
project: null
pinned: false
first_activity: "2026-06-02 12:37"
last_activity: "2026-06-02 12:58"
span_days: 0
prompts: 4
uuid: "5c826510-ebe1-4b4a-9327-37d870b2dabd"
chat_url: "https://claude.ai/chat/5c826510-ebe1-4b4a-9327-37d870b2dabd"
json: "https://github.com/colin-ww/llm-history/blob/main/claude/json/no-project/2026-06-02_0d_4p_mtg-cube-card-ranking-formula.json"
prompts_only: "https://github.com/colin-ww/llm-history/blob/main/claude/prompts/no-project/2026-06-02_0d_4p_mtg-cube-card-ranking-formula.md"
---

> Copied from my private chat archive on 2026-12-11 ([full chat](https://github.com/colin-ww/llm-history/blob/main/claude/md/no-project/2026-06-02_0d_4p_mtg-cube-card-ranking-formula.md), private). Claude's thinking and memory-tool blocks are left out here.

# MTG cube card ranking formula

> **Conversation Overview**
> 
> The person is building a data-driven card ranking system for a Magic: The Gathering (MTG) cube, specifically to generate a shortlist of candidates for potential inclusion. The conversation covered the full methodology and practical implementation across several interconnected topics. The person wants to take approximately 30,000 MTG cards from Scryfall, combine community inclusion data from CubeCobra (CC), and produce an adjusted ranked list (y, rank 1–30k, where 1 = best candidate) that reflects both community wisdom and personal curation preferences.
> 
> The core methodology settled on is a log-linear multiplicative scoring model: `log_score = log(cube_pct + ε) + Σ log(fᵢ)`, where each factor fᵢ corresponds to a card variable (rarity, first print year, EDH rec rank, price, word count, etc.). This approach satisfies two key desired properties: order-independence (multiplication is commutative) and reference-group invariance (switching which level is "reference" only scales all scores by a constant, preserving rankings). The person confirmed the Bayesian framing resonates — treating `log(cube_pct)` as a prior (community wisdom) and each log-factor as a likelihood update, producing a posterior log-score. When asked whether to work in normalized ranks (0–1) vs. log space, the recommendation was log(cube_pct) because it preserves magnitude information that rank-transformation discards, and cube cobra percentages carry real signal worth retaining.
> 
> The data pipeline involves downloading Scryfall bulk JSON (`default_cards.json`), exporting CubeCobra CSVs (via four dummy cubes covering all ~30k cards, given CC's 10k-card-per-cube limit), merging in R using `jsonlite` and `googlesheets4`, and writing to Google Sheets for all formula work. A concrete Google Sheets architecture was designed: a `params` sheet with all multipliers/exponents as named tunable cells (factors in column D, log-factors derived via `=LN(D)` in column C); a `cards` sheet with raw data, one log-factor column per variable (pulled via VLOOKUP from params), a summed `log_score` column, a rank column, and a shortlist flag via MATCH; and a `validation` sheet with overlap metrics (COUNTIFS) and filtered top candidates not yet in the person's curated shortlist. The person communicates in a terse, shorthand style and prefers brief, direct responses. A correction was made mid-conversation when the person clarified they were asking about normalized ranks vs. log as competing approaches for the working variable, not as a display question.

---

## 👤 User · 2026-06-02 12:37

Want develop data driven way shortlist cards to review for inclusion in mtg cube.  

Baseline input x is pct of cubes on cube cobra each card is in.  

N approx 30k. X in 0,1 but 99% of cards \<.1 or something, 0 over .5?  

Could transform x to rank, 1 to 30k, 1 most pop  

Output y want rank, 1 to 30k, 1 best candidate  

Variables all things that can be dichotomized eg rarity = u want to lower output rank relative to common = reference. Want first printed date \< 2000 to lower out rank, etc. this think much simpler, but if ways expand beyond that easily, interest hearing  

Say have 10 variables, how incorporate this info combine w 'prior'(?) x to make y?  

Each variable associated with multiplicative factor? Ie if uncommon, x * .8? Or other way can simply combine info?  

Ideally order variable impacts applied doesn't matter?  

Also curious if way to easy incorporate non binary ie year of first printing, edh rec rank, $, word count on cards, etc  

That good property to aim for, order doesn't matter? Another good property to have is ref GRP doesn't matter? Ie *.8 equiv to *1.25 for the other group   

Other totally different ways to approach this problem? Problem is predict rank y given x 1-11?  

Shortlist maybe want 1-2k? Many will excl bc already reviewed, in cube or maybe board  

For starters want keep it simple manual Google sheets, easy to tinker with things. And only 30k rows so should be good in sheets?  

Input is list of all mtg cards plus info about, cube cobra rank, edhrec rank, 1st set year printed rarity colour mana value price type etc. maybe that sheet 1  

Then run these through formula to get adjusted/predicted rank, then can sort by that to see. Prob sheet 1 too  

or maybe something pulls in random 10 cards from 1st 100 rank, 400-500, 1000-1100, etc. or even just flag could filter too and see inputs beside results  

Also could crunch numbers like how many predicted shortlist top 1000 and 1001-2000 overlaps with my current curated cube shortlist 1000. More overlap is better  

And also output top rank cards that aren't in my curated 1000  

---

## 🤖 Claude · 2026-06-02 12:39

## Core Method: Multiplicative Score → Re-rank

**score = cube_pct × f₁ × f₂ × … × fₙ**  
Rank score descending → y (1 = best candidate).

---

## Properties Check

| Property | Satisfied? | Why |
|---|---|---|
| Order-independent | ✓ | Multiplication is commutative |
| Reference group invariant | ✓ | Switching reference = constant multiplier on all rows → rankings unchanged. `common=1.0, uncommon=1.25` ≡ `common=0.8, uncommon=1.0` for ranking purposes |

---

## Binary/Categorical Variables

Params lookup table → multiplier per card:

| Variable | Ref | Boost group | Factor |
|---|---|---|---|
| Rarity | Common | Uncommon | 1.25 |
| Rarity | Common | Rare | 0.85 |
| Pre-2000 | No | Yes | 1.4 |
| Color | … | … | … |

Sheets: `=SWITCH(rarity, "U", params!B2, "R", params!B3, "M", params!B4, 1.0)`

---

## Continuous Variables

Normalize to a factor range, tunable exponent:

**factor = ((val_ref / val)^exp) clipped to [f_min, f_max]**

Examples:
- EDH rec rank: `=(MEDIAN_EDH/edh_rank)^0.3` — rank 1 boosted, obscure penalized
- First print year: `=((2024 - year) / 30)^0.4 * (f_max - 1) + 1` 
- Price: probably inverse or threshold (cheap = accessible)
- Word count: probably mild penalty (complex = harder to grok)
- MV: mild penalty above ~4 or ~5

Exponent controls sensitivity. 0 = neutral, 0.5 = moderate, 1 = strong.

---

## Sheets Architecture

**Sheet: Params** — all multipliers/exponents in named cells, tinker here

**Sheet: Cards** (30k rows, fine for Sheets)

| col | content |
|---|---|
| A–K | raw data (name, cube%, EDH rank, year, rarity, colour, MV, price, wordcount, type, …) |
| L–U | one factor column per variable (auditable) |
| V | `=L2*M2*N2*…*U2*A2` (score) |
| W | rank (see below) |
| X | "in my shortlist" flag (VLOOKUP → your curated list) |
| Y | "already reviewed/excluded" flag |

Rank: avoid per-cell RANK() on 30k rows (slow). Instead:  
`=ARRAYFORMULA(RANK(V2:V30001, V2:V30001, 0))` in W2.

Or just **sort by score desc** and use `=ROW()-1`.

---

## Validation Sheet

- `=COUNTIFS(W2:W30001,"<="&1000, X2:X30001,"yes")` → overlap top-1000 predicted vs your shortlist
- `=FILTER(A2:A30001, W2:W30001<=100, X2:X30001<>"yes")` → top candidates not in shortlist
- Stratum samples: `=FILTER(...)` for rank 1–100, 400–500, 1000–1100, etc. or just add a "stratum" column and filter

---

## Alternative Approaches

| Approach | Notes |
|---|---|
| **Weighted rank aggregation** | Average percentile ranks across variables. More robust to skew but loses multiplicative independence. |
| **Logistic regression** | Train on "did Colin include this?" — needs labeled data you don't have yet. Future option once you've scored a batch. |
| **Weighted log-score** | Work entirely in log space: `log_score = w₀·log(cube_pct+ε) + w₁·log(f_edh) + …` Equivalent to multiplicative but easier to tune weights uniformly. Natural for this data given skew. |
| **Collaborative filtering** | Find cubes similar to yours on CubeCobra, weight their inclusions higher. Upstream of your problem, CubeCobra might expose this. |

**Log-space is worth considering**: cube_pct is very skewed (99% < 0.1), so multiplying raw pct treats a 0.01% card the same as a 0.001% card in relative terms. `log(cube_pct + ε)` spreads them out more meaningfully before applying factors.

---

## Starting Simple

1. Params sheet with 5–6 multipliers you care about most
2. Score = `cube_pct * rarity_f * year_f * edh_f`
3. Sort, eyeball top 200, tweak params
4. Add more variables only once the base feels right

---

## 👤 User · 2026-06-02 12:51

Steps start? Scryfall bulk download or? How get into sheets? Via r or online tool? Wait no, need put it thru cube cobra 1st. Cc max 10k cards per cube. So make 4 cubes where dump all mtg cards ever printed from scryfall bulk, then export CC to CSV w cube pct, card properties rarity etc can come from scryf or cc  

How label vars gsheets? Start me off what 1st 3 col 3 row look like each sheet   

Want to be able to look at actual numbers/predictions to make sure working like math should. Easier do this if log or scaled?  

Explain why log space helps  

Makes sense think about it like priors? Like prior is other cubes include pct, then...  

---

## 🤖 Claude · 2026-06-02 12:52

## Pipeline Steps

```
Scryfall bulk JSON → R → merge → Google Sheets (via googlesheets4)
                ↑
CC export CSV (for cube%) → R ↗
```

1. **Scryfall**: `https://api.scryfall.com/bulk-data` → download `default_cards.json` (~300MB). Has rarity, year, colour, MV, type, price, etc.
2. **CC cube%**: Your 4-cube dump idea is right. Export each → CSV. **First check**: does the CC export include a global "% of cubes" column? Open one and see. If yes, great. If not, CC card pages have it but bulk access is harder — may need their API or scraping.
3. **R**: `jsonlite::read_json()` → tidy → left_join CC CSVs by card name → write via `googlesheets4::write_sheet()`
4. **Sheets**: all manual formula work happens there

---

## Why Log Space

Raw `cube_pct` distribution is a power law. Roughly:

```
0.5%  of cards → cube_pct > 0.10   (the Brainstorms)
5%    of cards → 0.01–0.10
94.5% of cards → < 0.01             (almost everything)
```

In **raw space**, multiplying by 1.25 shifts a 0.001 card to 0.00125. It's still buried under 28,000 other cards. The factor does nothing meaningful to ranking in the dense lower tail.

In **log space**, those 28,000 cards are *spread out* over a wide range. `log(0.001) = -6.9`, `log(0.0001) = -9.2` — now adding `log(1.25) = +0.22` actually moves a card past neighbours. Factors have real discriminating power across the whole distribution.

Also: log makes it easy to audit. You can see each additive term and verify magnitudes make sense.

---

## Bayesian Framing — Yes, Exactly

| Concept | Here |
|---|---|
| **Prior** | `log(cube_pct + ε)` — community wisdom before your preferences |
| **Likelihood update** | `+ log(f_rarity) + log(f_year) + …` — each variable shifts belief |
| **Posterior** | sum = your personalised log-score |
| **Re-rank** | sort posterior desc → y |

This is a **log-linear model** (≡ naive Bayes with continuous output). The factors are literally "how many nats of evidence does being an uncommon add?" `log(1.25) ≈ +0.22`. Clean, interpretable, composable.

ε handles zero-inclusion cards — tune it (e.g. `ε = 1/30000` = "one imaginary cube includes it").

---

## Sheet Layouts

**Sheet: `params`** — tune everything here

| A `variable` | B `level` | C `log_factor` | D `factor` | E `notes` |
|---|---|---|---|---|
| rarity | C | 0 | 1.00 | ref |
| rarity | U | 0.223 | 1.25 | `=LN(D3)` |
| rarity | R | -0.163 | 0.85 | |

Work in col D (factors you understand), derive col C with `=LN(D)`. Formulas in Cards sheet pull from C.

---

**Sheet: `cards`** — 30k rows

| A `name` | B `cube_pct` | C `log_prior` | D `edh_rank` | E `year_first` | F `rarity` | … | L `lf_rarity` | M `lf_year` | … | V `log_score` | W `rank` | X `in_shortlist` |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Brainstorm | 0.847 | `-0.166` | 8 | 1993 | C | … | `0` | `0.336` | … | `Σ` | 1 | Y |
| Shatter | 0.003 | `-5.81` | 4200 | 1993 | C | … | `0` | `0.336` | … | `Σ` | 8432 | N |

- `C2`: `=LN(B2 + 1/30000)`
- `L2` (lf_rarity): `=VLOOKUP(F2, params!$B:$C, 2, FALSE)` — pulls log_factor
- `V2` (log_score): `=SUM(C2, L2:U2)`
- `W2` (rank): sort by V desc, use `=ROW()-1`, or `RANK(V2, $V$2:$V$30001, 0)`
- `X2` (shortlist flag): `=ISNUMBER(MATCH(A2, shortlist!$A:$A, 0))`

---

**Sheet: `validation`**

| metric | formula |
|---|---|
| Overlap top-1000 predicted ∩ your shortlist | `=COUNTIFS(cards!W:W,"<="&1000, cards!X:X,"Y")` |
| Top candidates not in shortlist | `=FILTER(cards!A:A, cards!W:W<=200, cards!X:X<>"Y")` |

---

## R Sketch (data prep)

```r
library(tidyverse)
library(jsonlite)
library(googlesheets4)

scryfall <- read_json("default-cards.json", simplifyVector = TRUE) |>
  as_tibble() |>
  select(name, rarity, released_at, colors, cmc, type_line, prices) |>
  mutate(year_first = as.integer(substr(released_at, 1, 4)),
         price_usd = as.numeric(prices$usd))

cc <- list.files("cc_exports/", full.names = TRUE) |>
  map(read_csv) |>
  list_rbind() |>
  distinct(name, .keep_all = TRUE)

cards <- scryfall |>
  left_join(cc, by = "name")

# Check if cube_pct column exists in cc export first!
# Then write:
gs4_auth()
write_sheet(cards, ss = "YOUR_SHEET_ID", sheet = "cards")
```

---

First thing to verify: open a CC export CSV and check column names. That determines whether step 2 is easy or needs more work.

---

## 👤 User · 2026-06-02 12:57

Brief, makes any sense work on ranks 1-30k or normalized ranks /30k ie over 0-1?  

---

## 🤖 Claude · 2026-06-02 12:58

 **Work in 0-1 normalized ranks.**

Easier to eyeball (0.05 = top 1.5k), easier to validate (overlap = intersection of two 0-1 intervals), easier to threshold shortlist cutoff.

Raw ranks are just for display/sorting at the end.

---

## 👤 User · 2026-06-02 12:58

No but this vs log etc?  

---

## 🤖 Claude · 2026-06-02 12:58

**Log(cube_pct) is better than rank-transforming.**

Rank throws away magnitude info — card at 0.85% and card at 0.84% get adjacent ranks even though they're nearly identical, while rank 500 vs 501 might be 0.05% vs 0.049%, also nearly identical. You've compressed real signal uniformly.

Log preserves the shape of the distribution. Brainstorm (85%) vs a 0.1% card is a huge gap; log reflects that. Factors then shift cards meaningfully relative to their actual community consensus.

**Rank-transforming is fine if** you want robustness to outliers/distribution assumptions and don't trust the cube_pct numbers themselves. Basically: do you trust the *magnitudes* or just the *ordering*?

For cube cobra % — magnitudes are real and meaningful. Use log.
