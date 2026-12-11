---
title: "Google sheets - cube cobra, scryfall"
project: null
pinned: false
first_activity: "2026-06-29 18:14"
last_activity: "2026-06-29 18:16"
span_days: 0
prompts: 2
uuid: "7e0cd132-19bd-4112-86ae-017c1df671f4"
chat_url: "https://claude.ai/chat/7e0cd132-19bd-4112-86ae-017c1df671f4"
json: "https://github.com/colin-ww/llm-history/blob/main/claude/json/no-project/2026-06-29_0d_2p_google-sheets-cube-cobra-scryfall.json"
prompts_only: "https://github.com/colin-ww/llm-history/blob/main/claude/prompts/no-project/2026-06-29_0d_2p_google-sheets-cube-cobra-scryfall.md"
---

> Copied from my private chat archive on 2026-12-11 ([full chat](https://github.com/colin-ww/llm-history/blob/main/claude/md/no-project/2026-06-29_0d_2p_google-sheets-cube-cobra-scryfall.md), private). Claude's thinking and memory-tool blocks are left out here.

# Google sheets - cube cobra, scryfall

> **Conversation Overview**
> 
> The person asked two quick technical questions about Google Sheets add-on compatibility with the Android Sheets app, sharing two specific GitHub repositories: the Scryfall Google Sheets add-on (github.com/scryfall/google-sheets) and the Cube Cobra Google Sheets integration (github.com/ahmattox/cube-cobra-google-sheets). Claude fetched both repositories to confirm that both are Google Apps Script add-ons and therefore web-only—custom functions do not execute in the Android Sheets app, which can only display pre-calculated results.
> 
> The person appears to be working on Magic: The Gathering cube curation tooling, with a workflow that spans desktop Sheets (for live data via these scripts), mobile (read-only reference), and R for deeper analysis via CSV export. Claude reinforced a previously established recommendation favoring TypeScript with proper hosting over Apps Script for any public-facing tooling, and noted that the Cube Cobra script offers whole-cube-list fetching with metadata, making it complementary to the Scryfall script for analysis within Sheets.
> 
> **Tool Knowledge**
> 
> Claude used `web_fetch` on both GitHub repository URLs directly. Fetching the root GitHub repo page worked to extract enough information about the stack and purpose without needing to navigate to specific files. For repositories of this type (Google Apps Script add-ons), the README and repo description reliably surface the deployment mechanism and compatibility constraints without requiring deeper file traversal.

---

## 👤 User · 2026-06-29 18:14

Should work on Android sheets app? Or just web?  

https://github.com/scryfall/google-sheets  

---

## 🤖 Claude · 2026-06-29 18:14

 Let me check that repo to give you specifics.

<details><summary>🔧 web_fetch: https://github.com/scryfall/google-sheets</summary>

```json
{
 "url": "https://github.com/scryfall/google-sheets"
}
```

</details>

<details><summary>📋 web_fetch · 1 item(s)</summary>

- [GitHub - scryfall/google-sheets: Custom =SCRYFALL() function for Google Sheets](<https://github.com/scryfall/google-sheets>)

</details>

**Web only.**

The `=SCRYFALL()` function is a Google Apps Script (JavaScript) add-on, which runs server-side on Google's infrastructure. Android Sheets app doesn't execute custom functions—it only consumes formulas that are already calculated.

**Workaround for Android:**
- Pre-populate the sheet on desktop with `=SCRYFALL()` formulas.
- Android app will display results, but can't create/modify those formulas themselves.

**Why this matters for your use case:**
If you're building cube tools, this is exactly why TypeScript for web + CSV exports (for R analysis) makes more sense than trying to mobile-first—you get full interactivity on desktop, portable data for analysis, and read-only convenience on phone/tablet.

---

## 👤 User · 2026-06-29 18:16

Also this which?  

https://github.com/ahmattox/cube-cobra-google-sheets  

---

## 🤖 Claude · 2026-06-29 18:16

<details><summary>🔧 web_fetch: https://github.com/ahmattox/cube-cobra-google-sheets</summary>

```json
{
 "url": "https://github.com/ahmattox/cube-cobra-google-sheets"
}
```

</details>

<details><summary>📋 web_fetch · 1 item(s)</summary>

- [GitHub - ahmattox/cube-cobra-google-sheets: Fetch Cube Cobra lists from Google Sheets](<https://github.com/ahmattox/cube-cobra-google-sheets>)

</details>

**Also web only** (same mechanism).

This one adds custom functions `=CUBECOBRA_LIST()` and `=CUBECOBRA_METADATA()` to fetch Cube Cobra data into Sheets. Same Google Apps Script limitation—no Android calc app execution.

**Advantage over Scryfall script:** Fetches *whole cube lists* with custom sorting + metadata. Great for analysis in Sheets itself.

**For your workflow:**
- **Desktop:** Use both scripts to build working sheets with live Cube data.
- **Android:** Read-only access to calculated results.
- **Analysis:** Export to CSV, bring into R with `readr::read_csv()` for deeper work.

Both are designed for solo curation, not community contribution. If you wanted to ship these as part of a public tool, TypeScript + proper hosting beats Apps Script.
