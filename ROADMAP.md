# rust_forge — Roadmap

One release per idea, pulled with `forge update`. Versions are intentions, not promises — the order can shuffle when learning demands it.

## Shipped

| version | release |
|---|---|
| 1.0 | The Termux port: forge tracker, ferris coach (Groq compound), local dashboard, Taskforge capstone plan |
| 1.1 | Cloudflare fix: proper User-Agent + automatic curl transport fallback (`/transport`) |
| 1.2 | `forge update` self-updater: hash-diff changelog, atomic writes, exec-bit re-set, `data/` never touched |
| 1.2.1 | CDN cache-busting on every update download |
| 1.3 | Auto-backup (last 10 snapshots in `data/backups/`) + `forge undo` (run twice = redo) |
| 1.4 | The docs release: `forge docs` (+ `--text`), offline docs page at `/docs`, exhaustive troubleshooting + FAQ |
| 1.5 | `forge stats`: streak 🔥, pace + projected finish, confidence trend, per-act bars, revisit pick |
| 1.6 | The distribution release: GitHub as home + update source; prefix-agnostic updater |

## Next

### v1.7 — Persistent ferris memory
ferris remembers conversations across sessions: history saved to `data/ferris_history.json` (capped, last ~40 messages), `/clear` wipes it, `--amnesia` flag to start clean. Done when: quit ferris, reopen, and it remembers what you were stuck on yesterday.

### v1.8 — Study reminders
`forge remind on|off [HH:MM]` using Termux:API notifications (`pkg install termux-api`) + `termux-job-scheduler`. The reminder text comes from `forge next` — it tells you the actual next action, not just "study!". Done when: the phone nudges you at your chosen hour with the real next step.

### v1.9 — Spaced repetition queue
Review cards computed from confidence × days-since-completed (low conf + old = due). New `forge review` lists due chapters; ferris `/drill` consumes the queue automatically. Done when: a chapter rated 2 three weeks ago resurfaces by itself.

### v1.10 — Dashboard write-back
Tap a chapter on the dashboard to mark done / set confidence: small POST routes in `forge serve`, same single-writer discipline (the handler shells into forge). Done when: a full chapter check-off happens without touching the keyboard.

### v1.11 — Cloud sync
`forge sync push|pull` against the cloud mirror (or a private gist) so phone and web tracker stop drifting. Conflict rule: newest `meta.updated` wins, with a diff preview before applying. Done when: progress made on the phone shows up in the cloud dashboard after one command.

### v1.12 — Hybrid model routing
ferris picks the right brain per request: `groq/compound` when web search helps (docs, crate versions), a tool-calling model (e.g. Llama 3.3 70B) for sessions where the model itself updates the tracker via real function calls. Done when: "I finished chapter 7" triggers a model-driven `/done 7` + quiz without you typing commands.

### v1.13 — forge export
`forge export md|csv` produces a shareable progress report (chapters, confidence, milestones, streak) — for a blog post, a CV link, or bragging rights. Done when: one command yields a clean markdown report.

### v2.0 — THE DOGFOOD: forge rewritten in Rust 🦀
The graduation exercise, after Book ch 14 / milestone M11: rebuild forge as a Rust CLI (clap + serde) reading the same `progress.json`. The Python forge retires to `legacy/` as the reference implementation. Done when: `forge` on your phone is a binary you compiled, and every command above still works.

### v2.1 — ratatui TUI
A full-screen terminal dashboard (`forge tui`): chapter list, confidence sparklines, capstone rail — pure Rust, building on v2.0. Done when: you stop opening the browser dashboard because the terminal one is better.

### v2.2 — Full circle
At Book ch 21 / milestone M18: `taskforge serve` (the web server YOU wrote) hosts the rust_forge dashboard. The capstone serves the tracker that tracked the capstone. Done when: the loop closes itself.
