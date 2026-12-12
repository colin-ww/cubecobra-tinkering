---
title: "Choosing between Python and TypeScript for MTG cube projects"
project: null
pinned: false
first_activity: "2026-05-19 20:01"
last_activity: "2026-05-19 21:32"
span_days: 0
prompts: 4
uuid: "680f8674-44c0-4604-a7f8-87aa853a169f"
chat_url: "https://claude.ai/chat/680f8674-44c0-4604-a7f8-87aa853a169f"
json: "https://github.com/colin-ww/llm-history/blob/main/claude/json/no-project/2026-05-19_0d_4p_choosing-between-python-and-typescript-for-mtg-cube-projects.json"
prompts_only: "https://github.com/colin-ww/llm-history/blob/main/claude/prompts/no-project/2026-05-19_0d_4p_choosing-between-python-and-typescript-for-mtg-cube-projects.md"
---

> Copied from my private chat archive on 2026-12-11 ([full chat](https://github.com/colin-ww/llm-history/blob/main/claude/md/no-project/2026-05-19_0d_4p_choosing-between-python-and-typescript-for-mtg-cube-projects.md), private). Claude's thinking and memory-tool blocks are left out here.

# Choosing between Python and TypeScript for MTG cube projects

> **Conversation Overview**
> 
> The person is an R user with an interest in Magic: The Gathering (MTG) cube-related projects who asked Claude for guidance on technology stack choices for building web apps, data tools, cube archives, and API integrations. They have no formal development background and expect to rely heavily on LLM-generated code, with occasional CSV exports for analysis in R. The conversation focused on whether to use TypeScript, Python, or other languages for their projects, and Claude recommended a split approach: TypeScript for anything web-facing or UI-related, and Python for data pipelines, API scraping, and CSV export workflows.
> 
> The person identified several existing MTG cube projects as reference points, including Cube Cobra, Anthony Mattox's scripting toolkit, Lucky Paper apps, and the Griselbrand cube comparison site, noting that most open-source MTG cube repos on GitHub appear to be TypeScript. They also discovered that Scryfall's GitHub repositories (specifically `scion` and `api-types`) are JavaScript/TypeScript, which confirmed the TypeScript dominance in this ecosystem. Claude clarified the distinction between frontend and backend, explained that browsers require JavaScript, and described Next.js as a React meta-framework allowing TypeScript for both frontend and backend in one project, made by Vercel.
> 
> The person asked for plain-language explanations of several terms and technologies: "hand roll" (write code yourself vs. auto-generate), Shiny (R's framework for building browser-based web apps without writing HTML/CSS/JS), Ruby on Rails (a web framework in the Ruby language, not relevant to their stack), Netlify and Vercel (hosting platforms, with Vercel optimized for Next.js), and what "Next.js server" means (a Node.js process handling API requests and serving HTML). Claude noted that for solo or quick projects, Shiny may be the lowest-friction option given the person's R background, while Next.js is better suited if they want community contributions. Python-only backends are possible but browsers still ultimately run JavaScript generated server-side.

---

## 👤 User · 2026-05-19 20:01

Open source mtg esp cube repos GitHub I find mostly typescript not python, etc  

I only use r, but python seems much easier to bridge to than ts. Also I expect mostly doing LLM written code, maybe export to CSV sometimes so I can tinker in r. For build web apps, tools, archive cubes, hit APIs to grab variables to pull into dataset spreadsheet etc  

For my own projects leverage existing code and easier others contribute my code if use ts? Over python, others?  

Projects I'm thinking about, all ts (or js?)  

Dekeaglen cube cobra website  
Anthony Mattox mtg scripting toolkit, lucky paper apps list differ, spell checker, list formatter, assume all ts  
https://cube.griselbrand.com/ cube comparison  

---

## 🤖 Claude · 2026-05-19 20:01

## TS vs Python for MTG Cube Projects

### The Stack Reality

| Need | Winner | Why |
|------|--------|-----|
| Web apps/tools | **TS** | No contest — JS owns the browser |
| API scraping → CSV → R | **Python** | `requests`, pandas, trivial to pipe to R |
| Contributing to existing MTG repos | **TS** | Cube Cobra, Lucky Paper, Griselbrand — all TS |
| LLM-written code quality | Tie | Both excellent |
| Others contributing *your* code | **TS** | Bigger dev pool, MTG community skews TS |

---

### Recommendation: **Split by purpose**

**TypeScript** for anything UI/web-facing:
- Cube archive site
- Diff tools, formatters, spell checker clones
- Interop with Cube Cobra ecosystem

**Python** for anything data-facing:
- Scraping Scryfall, EDHREC, 17lands APIs
- Building datasets → CSV → you tinker in R
- Glue scripts between tools

---

### For Your Specific Projects

- **Cube Cobra-style site** → TS (Next.js, clone their patterns)
- **Mattox toolkit / Lucky Paper clones** → TS, LLM can mirror existing style
- **Griselbrand cube comparison** → TS if web UI, Python if just pulling data
- **Archive cubes** → Python for ingest/storage, TS for display

---

### Bottom Line

You're not writing this code — LLMs are. **Use TS for web, Python for data.** Don't force Python into a web app just to feel closer to R. The CSV bridge is 2 lines regardless of language.

---

## 👤 User · 2026-05-19 20:08

What you mean by glue scripts between tools?  

Scryfall has GH repo where they doc there bulk data export typing in ts?  

Edhrec has API or bulk download? In what fmt/sim to scryfall?  

Next.js? What is that? Is that what cc uses??  

---

## 🤖 Claude · 2026-05-19 20:08

## Glue Scripts = Data Plumbing

Scripts that sit *between* systems. Examples:

- Fetch card data from Scryfall API → filter/clean → write CSV
- Pull decklists from EDHREC → score by 17lands meta → output JSON
- Cron job: daily grab latest banlist → update your cube archive

**Not UI, not user-facing.** Just "fetch this, transform it, save that."

---

## Scryfall

**Bulk data export:** Yes, they have JSON dumps (all cards, rulings, etc.)
- Docs: https://scryfall.com/docs/api/bulk-data
- Format: JSON, each card is an object
- **TS types:** I'm not certain they expose TS in a GH repo. But you could generate types from schema or just hand-roll them. Or LLM generates them.

---

## EDHREC

**API:** They have one, but:
- Rate-limited (unknown ceiling)
- Not officially documented (?), reverse-engineered mostly
- Format: JSON
- Bulk export: I'm uncertain if they offer one like Scryfall

**Safer bet:** Scrape their site directly (which you'll do via Python `requests` + BeautifulSoup) or use 17lands instead.

---

## Next.js

React meta-framework (Vercel). Handles:
- File-based routing
- API routes (backend in same project)
- SSR/SSG/ISR
- Deployment dead-simple

**Does Cube Cobra use it?** Honestly not sure. Could be vanilla React, could be Next, could be custom. Worth digging their repo.

---

**For your projects:** Don't overthink framework choice. **Ask Claude to clone existing MTG tool architecture.** It'll infer the stack from the code.

---

## 👤 User · 2026-05-19 20:17

Hand roll?  

Explain that whole next.js part to a non dev plz. About front end vs backend? What is that exactly?  

And what part you need to pick prog lang?  

Scryfall repos all js  
https://github.com/scryfall/scion  
https://github.com/scryfall/api-types  

---

## 🤖 Claude · 2026-05-19 20:17

## Hand Roll

Write the code yourself (vs. auto-generate). "Roll your own" = DIY.

---

## Frontend vs Backend (ELI5)

| Part | What It Does | What User Sees |
|------|--------------|----------------|
| **Frontend** | What you click/see in browser | The website itself |
| **Backend** | Server doing work behind scenes | Nothing — it's invisible |

**Example:**
- Frontend: "Show me Griselbrand's cube" (buttons, page layout)
- Backend: Fetch cube data from database, do math, send answer back

---

## Where Language Matters

You pick language for **where the code runs:**

```
Browser (frontend)           Server (backend)
├─ MUST be JavaScript        ├─ Python, Node.js, Go, etc.
│  (or TS compiled to JS)     │
└─ No choice                  └─ You pick
```

**Next.js lets you write BOTH in one project** (all TypeScript). Handles:
- TS → JavaScript for browser
- TS → runs on Node.js server
- Same language, two places

---

## For Your MTG Projects

- **Glue scripts** (Scryfall fetch, data cleaning): Python (you don't need browser)
- **Website** (cube archive, comparison tool): Must touch JavaScript/TS somehow
  - Option A: Next.js (TS everywhere, simplest)
  - Option B: Frontend (TS) + separate Python backend (more wiring)

---

## Scryfall Finding

Good catch. So they offer JS types out of box:
- `api-types` = TypeScript definitions for their API responses
- You'd import those when fetching in TS/Node.js

**Still true:** You could write fetch + cleanup in Python, export CSV, tinker in R. Doesn't matter they're JS-first.

---

## 👤 User · 2026-05-19 21:32

Can make python only app??  

What is shiny? R?  

Ruby on rails??  

Netlify?  

Vercell?  

R never used back end, py just better?  

Next.js called that bc? What next.js server means?  

---

## 🤖 Claude · 2026-05-19 21:32

## Python-Only App?

**Yes.** Build entire thing in Python (web framework like Flask, Django, FastAPI).

**Catch:** Browser still needs JavaScript to *run* the UI. Python generates the HTML/JS the browser loads. But *you* only write Python.

---

## Shiny

**R's answer to web apps.** You write R code, Shiny turns it into a website. Browser-based dashboards, interactive tools.

- No HTML/CSS/JS needed (Shiny handles it)
- Deploy to Shinyapps.io, Posit Cloud, your own server
- Perfect for: data viz, cube analysis tools
- **Limitation:** Slower, less polished UI than TS frameworks

---

## Ruby on Rails

Web framework (like Django for Python). Bundle of tools to build websites fast. Language: Ruby (not relevant to you).

---

## Netlify / Vercel

**Hosting platforms** for websites. Deploy your code, they run it.

- Netlify: Deploy anything (static sites, serverless functions)
- Vercel: Optimized for Next.js (made by Vercel)
- Both: Free tier, auto-HTTPS, CI/CD built in

---

## Python vs R Backend

Both work. **Python more common** because:
- Better libraries (requests, pandas, FastAPI)
- Faster
- Bigger community outside R

**But:** Use R if you're already writing analysis in R. Shiny = zero context switch.

---

## Next.js Name

"**Next** step after React." React = UI library. Next.js = "here's everything React needs to be a real app" (routing, backend, build tools, etc.).

**"Next.js server"** = Node.js process running on your server. Handles API requests, fetches data, serves HTML to browser.

---

## For Your Cube Projects

- **Quick & solo?** → Shiny (R, simple)
- **Web app, want others to contribute?** → Next.js (TS, modern ecosystem)
- **Data pipeline only?** → Python script (run once, export CSV, done)
