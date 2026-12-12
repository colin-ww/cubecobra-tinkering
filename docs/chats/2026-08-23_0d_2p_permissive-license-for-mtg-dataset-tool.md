---
title: "Permissive license for MTG dataset tool"
project: null
pinned: false
first_activity: "2026-08-23 08:46"
last_activity: "2026-08-23 09:00"
span_days: 0
prompts: 2
uuid: "6a248763-3a96-4d2a-96a5-868a22707102"
chat_url: "https://claude.ai/chat/6a248763-3a96-4d2a-96a5-868a22707102"
json: "https://github.com/colin-ww/llm-history/blob/main/claude/json/no-project/2026-08-23_0d_2p_permissive-license-for-mtg-dataset-tool.json"
prompts_only: "https://github.com/colin-ww/llm-history/blob/main/claude/prompts/no-project/2026-08-23_0d_2p_permissive-license-for-mtg-dataset-tool.md"
---

> Copied from my private chat archive on 2026-12-11 ([full chat](https://github.com/colin-ww/llm-history/blob/main/claude/md/no-project/2026-08-23_0d_2p_permissive-license-for-mtg-dataset-tool.md), private). Claude's thinking and memory-tool blocks are left out here.

# Permissive license for MTG dataset tool

> **Conversation Overview**
> 
> The person is building a fan-made dataset tool tracking Magic: The Gathering (MTG) ban history, intended to be hosted on GitHub Pages and shared informally via blogs, YouTube, and similar channels. The project is non-commercial in nature. They asked for help choosing an appropriate open-source license that is maximally permissive, with guidance on how to pair it with informal social-contract language encouraging (but not requiring) attribution and error reporting.
> 
> Claude recommended using CC0 1.0 for the dataset and/or Unlicense/MIT for code, explaining that the "please credit if useful" sentiment should live in the README as non-binding prose rather than inside the license itself, consistent with conventions like the Beerware License. Claude provided ready-to-use README copy for both the attribution ask and the error-reporting ask. For error reporting, Claude recommended splitting the call to action into two explicit paths — GitHub Issues for those comfortable with it, and a contact form as a lower-friction fallback for non-technical audiences such as bloggers and YouTubers. Claude also suggested adding a visible corrections log (e.g., a `CHANGELOG.md` or README section) to maintain public trust even when fixes come in through private channels rather than GitHub.
> 
> The person's communication style is terse and informal, and they think in terms of social norms and community expectations rather than purely legal frameworks. They explicitly wanted the non-binding language kept out of the license itself, treating it as a cultural ask rather than an enforceable condition.

---

## 👤 User · 2026-08-23 08:46

Making little tool dataset mtg banned history. GitHub and pages. Want super permissive licence eg can use in whatever however. Just gonna be some blogs YouTube videos whatever. Licence say that plus something like this? "If you found this useful and used it a lot in making or writing something, consider referencing it, so others can learn it exists and use it too, for their own curiosity/reading or to make stuff too". There licenses like this for fan content tools etc? No one using for commercial or only Patreon YouTube channel etc....  

---

## 🤖 Claude · 2026-08-23 08:47

## License Options

**For actual legal permissiveness**, standard picks:
- **MIT** — permissive, but *does* require keeping the copyright notice/license text in copies. Closest to "credit" being baked in.
- **CC0 1.0** — full public domain dedication, zero requirements, zero strings. Common for datasets specifically.
- **Unlicense** — same spirit as CC0, another public domain dedication, more common for code repos.

For a code+data project like this: **MIT for the code, CC0 for the dataset** (or just CC0/Unlicense for everything if you want zero friction) is the typical combo.

## The "please credit but not required" ask

That's not a formal license clause — it's a social norm addition, and it's a well-established pattern. Precedent:

- **Beerware License** ("if you find this useful and we meet someday, buy me a beer") — exact same vibe, joke-license precedent for informal reciprocity asks.
- Many OSS READMEs pair a CC0/MIT/Unlicense with a non-binding "if this was useful, a shoutout/star is appreciated" note.

This isn't enforceable and isn't meant to be — it's just a courtesy ask sitting next to the real license.

## Suggested setup

```
LICENSE: CC0 1.0 (or Unlicense/MIT)

README:
"Licensed under CC0 — do whatever you want with it, no attribution required.
That said, if you used this a lot in making/writing something, a mention 
or link back is appreciated so others can find it and use it too."
```

No standard license bundles the "please cite" text *inside* the legal terms (that'd make it non-permissive) — keep it as README prose next to the license, which is exactly how Beerware and similar do it.

---

## 👤 User · 2026-08-23 09:00

Also plz help fix or flag if error, not just throw hands up and say used this but kinda crappy incorrect... If unsure where start never used GitHub etc, use contact me form  

Not in licence of course, but social contract ish  

---

## 🤖 Claude · 2026-08-23 09:00

## Add a "found a bug?" norm to the README

Same non-binding social-contract style as the credit ask — sits right below it.

```md
## Found an error?

This is fan-made and best-effort — bans/dates/formats may have mistakes.
If you spot one, please flag it (or fix it!) rather than just noting 
it's wrong somewhere else. Two ways:

- **Comfortable with GitHub:** open an Issue, or a PR if you know the fix
- **Never used GitHub / not sure where to start:** [contact me](link) 
  and I'll sort it
```

## Why this framing works

- Explicitly naming "flag or fix, don't just grumble elsewhere" is the actual ask — worth being that direct, it's the whole point.
- Splitting into two paths (Issue/PR vs contact form) lowers the barrier for non-technical folks who'd otherwise just... not tell you. That's your actual audience (blogs/YouTube), not devs.
- **GitHub Issues** is still the better default even for non-coders — free, no account needed to *read*, low friction to make one. Contact form as the fallback for people who bounce off GitHub entirely.

## One practical add: a correction log

If people report things quietly (DM, contact form), no one else sees the fix was made. Consider a short `CHANGELOG.md` or a section in the README:

```md
## Corrections
- 2026-08: fixed X card wrong ban date (thanks to reporter)
```

Keeps trust visible even for fixes that came in outside GitHub.
