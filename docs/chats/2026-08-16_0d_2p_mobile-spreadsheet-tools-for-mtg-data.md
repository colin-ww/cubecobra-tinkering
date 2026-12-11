---
title: "Mobile spreadsheet tools for MTG data"
project: null
pinned: false
first_activity: "2026-08-16 13:10"
last_activity: "2026-08-16 13:59"
span_days: 0
prompts: 2
uuid: "8e851d03-883d-4648-8a42-c035df198bc5"
chat_url: "https://claude.ai/chat/8e851d03-883d-4648-8a42-c035df198bc5"
json: "https://github.com/colin-ww/llm-history/blob/main/claude/json/no-project/2026-08-16_0d_2p_mobile-spreadsheet-tools-for-mtg-data.json"
prompts_only: "https://github.com/colin-ww/llm-history/blob/main/claude/prompts/no-project/2026-08-16_0d_2p_mobile-spreadsheet-tools-for-mtg-data.md"
---

> Copied from my private chat archive on 2026-12-11 ([full chat](https://github.com/colin-ww/llm-history/blob/main/claude/md/no-project/2026-08-16_0d_2p_mobile-spreadsheet-tools-for-mtg-data.md), private). Claude's thinking and memory-tool blocks are left out here.

# Mobile spreadsheet tools for MTG data

> **Conversation Overview**
> 
> The person is exploring spreadsheet and database tool options for personal tinkering with Magic: The Gathering (MTG) data, with a focus on mobile use. Their work involves array formulas, weighted Jaccard-style pairwise comparisons, and custom functions (they have an existing function called `popw()` built in Google Apps Script). They are not concerned with skill transferability and are focused purely on self-directed experimentation.
> 
> The conversation covered a comparison of Google Sheets, Excel Online, and several alternatives including Coda, AirTable, Notion, Rows.com, and Obsidian with Dataview. Claude assessed each tool across dimensions of mobile formula-editing ergonomics, array formula capability, extensibility, and data modeling approach. The person explicitly asked to expand beyond just Google Sheets and Excel Online and to include Coda among the alternatives discussed. Key domain terminology used includes: array formulas, ARRAYFORMULA, QUERY, FILTER, LAMBDA, LET, XLOOKUP, dynamic arrays, Jaccard similarity, Apps Script, Office Scripts, and A1-style cell references versus named column references. The practical conclusion reached was that Google Sheets remains strongest for mobile array-formula math, with Coda as the most viable alternative if a relational data model (cube → cards → tags) is preferred over a flat grid, and Rows.com relevant if live MTG API data pulls are a priority.

---

## 👤 User · 2026-08-16 13:10

Gsh vs excel online vs others  

For mobile mostly, tinkering mtg data array formulas etc  

Ease write formulas syntax, other factors?  

---

## 🤖 Claude · 2026-08-16 13:11

## GSheets vs Excel Online — mobile array-formula tinkering

**Formula syntax**
- GSheets: `ARRAYFORMULA`, `QUERY` (SQL-ish), `FILTER`, `REGEXMATCH` — more forgiving, auto-spills without special syntax, easier to nest
- Excel Online: modern dynamic arrays (`FILTER`, `XLOOKUP`, `LET`, `LAMBDA`) spill natively too, but `LAMBDA`/`LET` are more powerful for reusable custom functions than anything GSheets has natively (Apps Script aside)
- Excel's `LET` is genuinely nicer for readable multi-step formulas than GSheets' equivalent (no native `LET` until fairly recently, and support is patchier)

**Mobile editing experience**
- GSheets mobile app: decent formula bar, autocomplete works, pinch-zoom, reasonably stable
- Excel Online (mobile web/app): formula editing on phone is worse — smaller functional formula bar, more taps to reference ranges, autocomplete less reliable
- For pure "type a formula on a phone screen" — GSheets wins

**Extensibility**
- GSheets: Apps Script (JS) — you already use this for `popw()`. Full custom function support, triggers, easy to test/iterate even from mobile via the script editor (clunky but works)
- Excel Online: Office Scripts (TS-based) exist but are desktop/Windows-app-centric, much weaker mobile story, more friction to iterate

**Sharing/collab + CubeCobra-adjacent use**
- GSheets: link-share, live collab, embeds well if you ever want to pull into a webapp (Sheets API is simple, well-documented)
- Excel Online: OneDrive sharing works but API access (Graph API) has more auth overhead

**Other options worth a mention**
- **AirTable**: better if the MTG data is more "database of cards" than "matrix of formulas" — relational fields, linked records — but formula language is weaker for array-style Jaccard-type stuff, and mobile formula editing is even more limited
- **Coda**: nice mobile-first design, but formula language is a bigger departure and less transferable to your day job skills

**Verdict for your case**: GSheets — matches what you're already building (`popw()`, weighted Jaccard), best mobile formula-editing ergonomics, Apps Script lets you keep extending without leaving the ecosystem.

---

## 👤 User · 2026-08-16 13:59

Don't care transferable, just self tinker formulas. Alt besides gsheet excel expand, incl coda  

---

## 🤖 Claude · 2026-08-16 13:59

## Alternatives for mobile formula tinkering (MTG data)

**Coda**
- Formula language is actually stronger for relational MTG data (cards/decks/cubes as linked tables) than spreadsheet-style refs
- Mobile app formula editing: cleaner autocomplete, but steeper learning curve — formulas reference table/column names not A1 cells
- Good if you want "database with formulas" over "grid with formulas"

**AirTable**
- Similar relational-table model, formula editor is fine on mobile
- Weaker for genuine array/matrix math (Jaccard-style pairwise comparisons) — not built for that
- Better if it's mostly filtering/lookups on card lists

**Notion (databases + formulas)**
- Mobile formula editing is clunky, formula language is limited (no real array ops) — skip for this

**Rows.com**
- Spreadsheet-grid like Sheets/Excel but with API-block integrations (could pull Scryfall/MTG data live)
- Mobile web works, native app less mature than GSheets
- Interesting if you want live card-data pulls without CSV importing

**Obsidian + Dataview (if data lives in markdown notes)**
- Not really "formula tinkering," different paradigm — skip unless your MTG data is notes-based

**Realistic short list given "array formulas + mobile":**
1. **GSheets** — still best raw array-formula ergonomics on a phone
2. **Coda** — if you want the data model to be relational (cube → cards → tags) rather than flat grid
3. **Rows** — if live data pulls from an MTG API matter more than formula power

For weighted Jaccard-style pairwise array math specifically, GSheets/Excel are still more mature than any of these — the alternatives trade formula power for better data modeling, not better math.
