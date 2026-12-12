---
title: "MTG ban list database and search tool"
project: null
pinned: false
first_activity: "2026-08-22 22:58"
last_activity: "2026-08-23 08:58"
span_days: 1
prompts: 4
uuid: "32f1e0c9-9a05-4e0f-b3dc-e5d22143ef50"
chat_url: "https://claude.ai/chat/32f1e0c9-9a05-4e0f-b3dc-e5d22143ef50"
json: "https://github.com/colin-ww/llm-history/blob/main/claude/json/no-project/2026-08-23_1d_4p_mtg-ban-list-database-and-search-tool.json"
prompts_only: "https://github.com/colin-ww/llm-history/blob/main/claude/prompts/no-project/2026-08-23_1d_4p_mtg-ban-list-database-and-search-tool.md"
---

> Copied from my private chat archive on 2026-12-11 ([full chat](https://github.com/colin-ww/llm-history/blob/main/claude/md/no-project/2026-08-23_1d_4p_mtg-ban-list-database-and-search-tool.md), private). Claude's thinking and memory-tool blocks are left out here.

# MTG ban list database and search tool

> **Conversation overview**
> 
> The person is building an MTG (Magic: The Gathering) ban/restriction history database with an interactive, searchable, filterable web interface, starting with the Legacy format and expanding from there. The project will be built in TypeScript and hosted on GitHub Pages. The conversation covered database schema design, data gathering strategies, UX architecture, contribution workflows, and archival considerations. Claude proposed a SQLite or flat-file schema with core tables for formats, cards, ban events, card changes, sources (with link health tracking), and summaries, emphasizing that card status should be *derived* from the event log rather than stored directly, enabling both point-in-time snapshots and cross-format anomaly detection.
> 
> Data gathering was discussed in depth. The recommended approach is to use WotC's official Banned & Restricted Announcement Archive as the primary source for event rationale text, MTG Wiki's timeline as a cross-reference and QA index, and Scryfall's API/bulk data for card metadata and current legality reconciliation. The person proposed a clipboard-to-LLM bootstrap workflow for seeding the Legacy dataset, which Claude endorsed as a fast v1 path, with full reference-link scraping deferred to a later enrichment pass. The person also floated storing raw bulletin text per event to enable future LLM re-categorization without re-scraping. The formats in scope are Vintage, Legacy, Modern, Pioneer, and Standard; Arena, EDH/Commander, and Pauper are explicitly excluded from the primary UX.
> 
> Several notable features were designed: a primary format-selector plus chronological timeline view (with toggle for no-change bulletins); a cross-format power anomaly view showing cards banned/restricted in more powerful formats but legal in less powerful ones, with a point-in-time date picker; a "time-to-ban" metric tracking raw calendar duration from legality to ban plus a cycle-normalized count of survived B&R windows, with an `off_cycle` boolean flag for emergency bans (the Oko situation was the motivating example); and a B&R schedule/cadence table to make window-counting meaningful across different policy eras. For the contribution and override system, the person proposed — and Claude refined — a two-tier model: GitHub Issues for verifiable factual/structural errors, and per-format YAML override files (e.g., `overrides/legacy.yaml`) for subjective rationale content. Each YAML entry would contain the scraped rationale in a comment field alongside a null-defaulted override field, with the build step applying `override ?? scraped` at read time. The person discussed archival extensively and ultimately self-concluded that heavy archival infrastructure is unnecessary; the agreed lightweight approach is a raw JSON dump endpoint on the site (e.g., `/data/full.json`) for Wayback Machine compatibility, plus manual archive.org submissions after major updates. The next step the person was heading toward is a TypeScript types/interfaces sketch and repo file structure, incorporating all discussed layers.

---

## 👤 User · 2026-08-22 22:58

Thinking building mini database and interactive searchable filterable table, for cards banned restricted and un-ban/restr, mtg  

Start with legacy, once working, expand   

Help me brainstorm database fmt VARs etc. eg few rows/cards  

And how gather. Mtg.wiki ban timeline article copy to clipboard then feed into LLM, spit out file?  

Also want link to announcement/rationale, links from mtg.wiki article. And test if links broken?  

Maybe even sometime get LLM or something to infer ban reason from knowledge or web search?  

Or copy paste article text into db manually? Then LLM API can summarize/categorize?  

Can also db check vs official wizards currently banned list. Or potentially is:spikey scryfall all cards ever banned any fmt!?  

Or start with scraping text off of every ref link in mtg.wiki timeline page? Then LLM build database from there??  

Also want maybe have links or summaries ban update bulletins where nothing was banned? Or nothing in x format? Summary could be "no changes. Xxx deck keeping an eye on. Also meta diversity shrinking"  

Host GitHub?  

---

## 🤖 Claude · 2026-08-22 22:59

<details><summary>🔧 web_search: Scryfall syntax search banned restricted cards api legality history</summary>

```json
{
 "query": "Scryfall syntax search banned restricted cards api legality history"
}
```

</details>

<details><summary>📋 web_search · 15 item(s)</summary>

- [API & Data · Scryfall Blog · Scryfall Magic: The Gathering Search](<https://scryfall.com/blog/category/api>)

- [New API documentation and September 2017 update · Scryfall Blog · Scryfall Magic: The Gathering Search](<https://scryfall.com/blog/new-api-documentation-and-september-2017-update-134>)

- [Scryfall Blog · Scryfall Magic: The Gathering Search](<https://scryfall.com/blog>)

- [legal:edh (banned:legacy or restricted:vintage) · Scryfall Magic: The Gathering Search](<https://scryfall.com/search?q=legal%3AEDH+%28banned%3Alegacy+OR+restricted%3Avintage%29&order=usd>)

- [What do the different legalities mean? · Scryfall Magic: The Gathering Search](<https://scryfall.com/docs/faqs/what-do-the-different-legalities-mean-10>)

- [Search Reference · Scryfall Magic: The Gathering Search](<https://scryfall.com/docs/syntax>)

- [(banned:legacy or banned:vintage or banned:modern or banned:standard or banned:commander or banned:frontier or banned:pauper or banned:penny or banned:dual or banned:1v1 or restricted:legacy or res... · Scryfall Magic: The Gathering Search](<https://scryfall.com/search?as=full&q=%28banned%3Alegacy+or+banned%3Avintage+or+banned%3Amodern+or+banned%3Astandard+or+banned%3Acommander+or+banned%3Afrontier+or+banned%3Apauper+or+banned%3Apenny+or+banned%3Adual+or+banned%3A1v1+or+restricted%3Alegacy+or+restricted%3Avintage+or+restricted%3Amodern+or+restricted%3Astandard+restricted%3Acommander+or+restricted%3Afrontier+or+restricted%3Apauper+or+restricted%3Apenny+or+restricted%3Adual+or+restricted%3A1v1%29+e%3Aima>)

- [Scryfall FAQs & Help · Scryfall Magic: The Gathering Search](<https://scryfall.com/docs/faqs>)

- [-format:modern -banned:modern -restricted:modern · Scryfall Magic: The Gathering Search](<https://scryfall.com/search?as=grid&order=name&page=174&q=-format%3Amodern+-banned%3Amodern+-restricted%3Amodern&unique=cards>)

- [New Features · Scryfall Blog · Scryfall Magic: The Gathering Search](<https://scryfall.com/blog/category/features>)

- [(banned:legacy and format:modern) -banned:modern · Scryfall Magic: The Gathering Search](<https://scryfall.com/search?q=++%28banned%3Alegacy+and+Format%3Amodern%29+-banned%3Amodern>)

- [banned:standard · Scryfall Magic: The Gathering Search](<https://scryfall.com/search?q=banned%3Astandard>)

- [search by format](<https://glama.ai/mcp/servers/@latte-chan/scryfall-connector/tools/search_by_format>)

- [search by format](<https://glama.ai/mcp/servers/latte-chan/scryfall-connector/tools/search_by_format>)

- [scryfall mcp](<https://glama.ai/mcp/servers/bmurdock/scryfall-mcp>)

</details>

## DB Schema Brainstorm

**Core tables:**

```
formats
  format_id (PK), format_name  # legacy, vintage, modern...

cards
  card_id (PK), canonical_name, scryfall_oracle_id, first_printed_date

ban_events
  event_id (PK), format_id (FK), event_date, 
  bulletin_url, bulletin_title, event_type  # {change, no_change}

card_changes
  change_id (PK), event_id (FK), card_id (FK),
  action  # {banned, restricted, unbanned, unrestricted}
  prior_status

sources
  source_id (PK), change_id (FK) or event_id (FK),
  url, url_status  # {ok, dead, redirect}, last_checked_date

summaries
  event_id (FK), summary_text, summary_source  # {official, llm_generated}
  reason_tags  # power_level, homogeneity, non-game, nostalgia_reprint_error, etc
```

**Example rows:**

| event_date | format | card | action | reason_tag |
|---|---|---|---|---|
| 2004-01-05 | legacy | Flash | banned | combo_speed |
| 2023-04-24 | legacy | Up the Beanstalk | unbanned | power_level_reassessed |
| 2024-05-27 | legacy | (none) | no_change | meta_diversity_note |

Store `no_change` bulletins as events with `event_type = "no_change"` and a text summary — keeps timeline complete and queryable ("show me every time WotC looked at Legacy and passed").

## Gathering Strategy

- **Primary source for events/rationale text:** WotC's official Banned & Restricted Announcement Archive (has every bulletin, dated, with full rationale text) — better than mtg.wiki for authoritative rationale, mtg.wiki is good as a cross-check/QA index since it's already timeline-structured.
- **Primary source for card metadata:** Scryfall API/bulk data — canonical names, oracle IDs, print dates. Confirmed: `banned:legacy`, `restricted:vintage` etc. work as search syntax, and there's a bulk-data endpoint. Caveat — this only gives **current** legality snapshot, not history, so it's a QA/reconciliation tool, not a timeline source.
- Cross-checking plan: build timeline from WotC archive + mtg.wiki → reconcile "currently banned" set against live Scryfall `banned:legacy` query → any mismatch = bug in your DB or a change you missed.

## Clipboard → LLM Bootstrap

Solid approach for v1:
1. Copy mtg.wiki timeline article text → feed to LLM with a strict output schema (JSON: date, card, action, format) → parse into R.
2. Manually verify against WotC archive for a subset (spot-check, not full re-derivation).
3. Store raw article/bulletin text in a `raw_text` column per event — lets you re-run LLM categorization later without re-scraping.

This is your fastest path to a working v1 seed dataset. Full ref-link scraping (option you floated) is more robust but higher effort — do it as a v2 enrichment pass once schema is proven, not a blocker for v1.

## Link Checking

```r
library(httr2)

check_link <- function(url) {
  tryCatch({
    resp <- request(url) |> req_method("HEAD") |> req_perform()
    resp_status(resp)
  }, error = \(e) NA_integer_)
}

sources_df |>
  mutate(status_code = map_int(url, check_link, .progress = TRUE))
```
Run periodically, log `last_checked_date`, flag `dead` for anything 404/timeout.

## LLM Reason Inference

Two-tier, don't conflate:
- **Tier 1 (high confidence):** extract reason from official bulletin text you already have — summarize/categorize only, no inference.
- **Tier 2 (speculative):** for older/sparse bulletins with thin rationale, LLM + web search to infer likely reason — **tag these rows explicitly** (`reason_source = "inferred"`) so the DB is honest about confidence level. Don't let inferred rows silently look identical to official ones.

## Hosting / Interactive Table

Given tidyverse-heavy R workflow + want interactive filterable table:
- **`reactable` or `DT`** in a Quarto doc → renders a fully client-side interactive/searchable/sortable table, no server needed.
- Push to **GitHub Pages** (free, static) — Quarto has native GH Pages publish support.
- DB itself: SQLite or just a parquet/qs2 file in the repo (you already know this stack) — no need for a real server since it's read-only/personal.

## Suggested Build Order

1. Schema (above) + SQLite file
2. Clipboard→LLM bootstrap for Legacy only, official-rationale tier only
3. Reconcile against live Scryfall `banned:legacy`
4. Quarto + reactable, publish to GH Pages
5. Expand to Vintage/Modern/no-change bulletins/link-checker/inferred-reason tier

Want me to draft the actual R schema-creation script + a reactable prototype with a few seed rows next?

---

## 👤 User · 2026-08-22 23:11

Let's use typescript lots mtg devs use that. GH pages sounds good.   

Might be several different angles one might want to look at the data?  

UX what primary view/table, what secondary ones  

Primary is select fmt then timeline Chrono?  

Also list prob very small any card unbanned ever. That on trivia subpage?!? No, maybe more common than I think  

Excl mtg arena and edh fmts at least from primary ux  

Also interesting to see cards banned/rest in more powerful fmts but not less. Eg brainstorm rest vintage, legal legacy. This feature would be as of current date, but no reason why can't pick any date   

Vintage legacy modern Pioneer std. Ignore pauper.  

Pioneer std bit tricky but maybe find currently banned in pioneer but never banned std?  

Also another feature is pick a date, can see ban list snapshot!!!!  

Top of page list when last updated/scraped announcments  

---

## 🤖 Claude · 2026-08-22 23:11

## UX Views — Primary + Secondary

**Primary view: Format → Chronological Timeline**
- Selector: Vintage / Legacy / Modern / Pioneer / Standard (skip Arena, EDH/Commander, Pauper for v1)
- Chronological list of events, newest first (or toggle), each row: date, card, action, one-line reason, link
- Toggle to include/exclude `no_change` bulletins

**Secondary views:**

1. **"Ever unbanned" list** — you're right to doubt your instinct; check it. Legacy alone has a real handful (Wild Nacatl, Sword of Fire and Ice era stuff, Bazaar-adjacent, plus post-2010 "unban waves" WotC has done a few times as B&R philosophy shifted). Not trivia-subpage-tier rare — probably deserves to be a first-class filter (`action = unbanned`) rather than buried. Worth a dedicated small table since it's inherently a "highlight reel."

2. **Cross-format power anomaly view** (your Brainstorm example) — cards banned/restricted in a *more permissive* format but legal in a *more restrictive* one. Needs a defined format power-ordering:
   `Standard < Pioneer < Modern < Legacy < Vintage`
   (more cards legal as you go right, generally fewer restrictions... though this isn't strictly monotonic — card pools differ, not just power). Logic: for each card, find its most-restrictive-status format and check if it's *legal* in any format to its left in that ordering.
   - Pioneer/Standard rotation makes "never banned in Standard" fuzzy — a card can be banned in Pioneer while having simply *rotated out* of Standard (not "legal", not "banned" either — just absent). Need a third status: `not_legal_never_banned` vs `not_legal_rotated` vs `banned`. Otherwise your anomaly detector will flag false positives constantly for Standard.

3. **Point-in-time snapshot** ("pick a date, see the ban list as of then") — this is the killer feature. Implementation approach:
   - Don't store "current state" as truth — derive it. Replay `card_changes` chronologically per format/card, keep last known status ≤ selected date.
   - In TS: precompute a sorted event array per format, and for a given date, `reduce` forward taking last status per card up to that date (or binary-search the sorted timeline per card if you want it fast client-side).
   - This snapshot logic also *validates* your timeline data — replay to today's date and diff against live Scryfall `banned:legacy` etc. Same reconciliation idea as before, now as a standing test.

4. **Header: last scraped/updated timestamp** — simple, store `last_scraped_at` per source (WotC archive, mtg.wiki, Scryfall) and surface the oldest/stalest one prominently, not just "site last built."

## Data model implication

Point-in-time + anomaly views both want **status as derived, not stored** — store only the event log (`card_changes`), compute all "current state" and "as-of-date state" client-side or at build time. Keeps single source of truth and makes both features basically the same function with different `asOfDate` params.

## Format scope note

Pioneer is going to be your messiest column — smaller/newer format, rotation history, and WotC's Pioneer B&R cadence/rationale style differs from eternal formats. I'd build Vintage/Legacy/Modern first (cleanest eternal-format model, no rotation), get the point-in-time + anomaly logic solid, then bolt on Pioneer/Standard with the extra "rotated vs banned vs never-legal" status field.

Want me to sketch the TS types/interfaces (`CardChangeEvent`, `FormatSnapshot`, etc.) and a rough repo/file structure next?

---

## 👤 User · 2026-08-22 23:15

Ooh also would be very interesting to see how long a card was legal in the fmt before ban occured! Eg oko lasted x months, ...  

But that modified by ban cycle sys. Was every Monday could be ban for a while? Now scheduled. So oko lasted 8 months and survived 1 ban window at 4months? Or that too messy?  

---

## 🤖 Claude · 2026-08-22 23:15

## "Time-to-Ban" Metric — Worth Building, Needs a Cadence Table

You're right that raw calendar days is misleading without cadence context. Two numbers, not one:

1. **Raw duration** — `ban_date - legal_date` (simple, always computable)
2. **Cycle-normalized** — "survived N scheduled B&R windows, banned on window N+1"

#2 needs a new table you don't have yet: the **announcement schedule itself**, independent of whether anything changed.

```
br_schedule_events
  schedule_id (PK), format_id (FK), scheduled_date,
  cadence_era  # see below
  had_changes  # bool, links to ban_events if true
```

This is exactly why storing `no_change` bulletins matters — the schedule table *is* your no_change + change events merged, full stop. You already planned for this.

## Cadence Eras — the messy part

WotC's B&R cadence has changed over Magic's history — not a constant window size:
- Early years: reactive/ad-hoc, could ban "off-cycle" for emergencies (Oko is your example — banned in Standard within ~2 months of release, way faster than any "normal" window, because it was an emergency call, not a scheduled cycle hit)
- Later: roughly-monthly potential announcement dates
- More recent: WotC pre-publishes a calendar of specific dates they'll *consider* changes, explicitly including dates where they confirm no change

Recommend: tag each `br_schedule_events` row (or a separate `cadence_era` table with date ranges) with the policy era, so "survived 1 window" means something comparable within an era but you don't average across eras blindly.

## Not too messy — sequence to build it

1. Raw duration first — trivial, ship it immediately, sortable/filterable ("fastest bans" leaderboard is a fun view on its own)
2. Cadence table second — separate scrape target (WotC's announcement calendar pages / mtg.wiki often lists dates even for no-change months)
3. Normalized metric third — `window_count = count(schedule_events between legal_date and ban_date for that format)`, flag `off_cycle = true` when a ban date doesn't match any pre-announced schedule date (catches your Oko case automatically rather than needing manual tagging)

The `off_cycle` boolean is probably more useful than the window-count itself — "banned off-cycle" is a strong, clean signal ("this was bad enough to jump the queue") vs. counting windows which drifts in meaning across eras.

Want the TS types sketch now, including this schedule/duration layer, or keep brainstorming scope first?

---

## 👤 User · 2026-08-23 08:58

Allow ppl or me suggest changes pr manual override or whatever. Esp rationales BC that subjective scraping/inference  

Mb if date substance non rationale that's GH issue report?  

But super easy rationale and similar? Like even empty generated yaml full skeleton in manual-override/rationale/2020s.yaml (or legacy/2020s? Or just one big yaml? Yes?) with every ban decision or non decision with empty yaml field for someone to manual override? Even with actual scraped rationale in comment?  

Also want archive it super well, GitHub but also make sure web.archive archives site, as well as place on site that's just entire raw JSON data, for it to archive too?   

Maybe even place on site that's entire dump of all content from GH? Or wait just zip GH archive on some public archive once a year?  

Wait, why?! Not like I'm going to die and GH pages goes away...  

---

## 🤖 Claude · 2026-08-23 08:58

## Override System

**Two-tier contribution model, matches your two-tier data:**

1. **Structural/factual errors** (wrong date, wrong card, wrong action) → GitHub Issues. These are verifiable against primary sources, so an issue + you (or anyone) fixing the underlying scraped data is the right flow — no override layer needed, just fix the source of truth.

2. **Rationale / subjective / inferred content** → override YAML, exactly as you proposed. This is the right call specifically *because* rationale is interpretive — you want a layer that says "here's what we scraped/inferred, here's what a human overrode it to, keep both" rather than silently mutating the original.

## YAML structure — split by format, not by decade

```
overrides/
  vintage.yaml
  legacy.yaml
  modern.yaml
  pioneer.yaml
  standard.yaml
```

Reasons: format is your primary navigation axis (matches the UX), files stay small enough to review in a PR diff, and decade-splitting adds a second axis for no real benefit — you'd still load "all of legacy" together in the app. One big YAML works too but format-split keeps diffs/PRs scoped and readable, which matters since this is the file strangers will actually PR against.

**Per-entry skeleton, pre-generated for every event (change or no_change):**

```yaml
- event_id: legacy-2019-08-26-hogaak
  card: Hogaak, Arisen Necropolis
  action: banned
  scraped_rationale: |
    # verbatim from WotC bulletin, kept as reference
    Hogaak, Arisen Necropolis has proven to be too consistent...
  override_rationale: null      # empty for someone to fill in
  override_note: null           # optional: why the override, who/when
  reason_tags: [power_level, consistency]
  reason_tags_override: null
```

`null`/empty override fields is the right default — makes "has this been reviewed by a human" a trivial filter (`override_rationale != null`), and your build step does `override ?? scraped` at read time so nothing downstream needs to know which source won.

## Archiving — you talked yourself out of it, and I think that's correct

GitHub repo + GitHub Pages is already quite durable — full git history, free, no single point of failure that a personal project needs to defend against. A few things worth doing *because they're nearly free*, not because you need heavy insurance:

- **Raw JSON dump endpoint on the site** (e.g. `/data/full.json`) — you already wanted this for the app's own data loading, so it costs nothing extra, and it *does* make Wayback Machine snapshots meaningfully useful (a Wayback snapshot of an HTML page with client-rendered JS often captures nothing useful; a snapshot of a raw JSON URL captures everything).
- **Manually submitting the site to web.archive.org once** after each major update — 30 seconds, no infra, gives you off-GitHub redundancy for free without building anything.
- **Skip:** scheduled yearly zip-to-another-archive automation. That's solving for "GitHub disappears," which is a real but extremely low-probability event relative to the effort — not worth a maintained pipeline for a hobby project. If you ever *do* want it, it's a 5-line GH Action (`git archive` → upload to a release), so it's cheap to add later if your risk tolerance changes — no need to build it now.

Want the TS types + repo/file structure sketch now, folding in the override YAML shape and the event/schedule/snapshot layers from earlier?
