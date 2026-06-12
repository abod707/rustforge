# rust_forge — Full Documentation

*A complete, self-hosted Rust learning system. Version 2026-06-12.*

---

## 1. What this is (from the start)

**rust_forge** is a learning system built around one idea: *finishing a chapter of the Rust Book should immediately turn into doing something with it.* It has four moving parts:

1. **A tracker** — all 21 chapters of *The Rust Programming Language* (2024 edition), each with key concepts, a 15–30 minute drill, a capstone milestone, plus your status, confidence, and notes.
2. **A dashboard** — a visual forge: progress ring, five acts, you-are-here marker, and the capstone rail.
3. **A coach (Ferris)** — an AI mentor with strict pedagogy: it quizzes, hints, and reviews, but **never writes your code**.
4. **A capstone (Taskforge)** — one CLI task manager grown milestone-by-milestone (M0–M18), one milestone per chapter. See `data/capstone.md`.

The project was born in the cloud (a Hyperagent thread: progress table → capstone plan → dashboard artifact → a saved "Ferris — Rust Coach" agent), then ported wholesale to **Termux** so everything runs on the phone. The two deployments are independent mirrors — the local one is yours, offline-first, and the only network traffic is the Groq API call when you chat with ferris.

**The philosophy:**
- Read → quiz → drill → forge the milestone → track it. While it's hot.
- Refactoring is the curriculum. You'll rewrite the storage layer three times. On purpose.
- Honest confidence beats flattering confidence — chapters 10 and 15 punish bluffing.
- The coach reviews; you write. The struggle is the feature.

## 2. Quick start

```sh
# 1. Termux from F-Droid (Play Store build is outdated)
# 2. Download + unpack (URL in the chat where you got this):
curl -L -o rustforge-termux.zip "https://raw.githubusercontent.com/abod707/rustforge/main/dist/rustforge-termux.zip?v=$(date +%s)"
unzip rustforge-termux.zip && cd rustforge && bash setup.sh && source ~/.bashrc

# 3. Free Groq key → https://console.groq.com/keys
echo 'export GROQ_API_KEY="gsk_your_key"' >> ~/.bashrc && source ~/.bashrc

# 4. Go
forge status      # the tracker
forge serve       # dashboard → http://127.0.0.1:8765
ferris            # the coach
```

## 3. How to use it

### The daily loop

```
read a chapter ──▶ ferris /quiz ──▶ /conf N 1-5
                      │
                      ▼
              forge drill  (or /drill for a fresh one)
                      │
                      ▼
         build the Taskforge milestone (~/taskforge)
           ├─ ferris /check        cargo errors, explained
           ├─ ferris /review FILE  idiomatic review
           └─ forge built MX       record it 🎉
                      │
                      ▼
              forge serve ──▶ watch the ring fill
```

### Recipes

| Situation | Do this |
|---|---|
| Finished a chapter | `ferris` → `/quiz` → answer → `/conf N x` → `/done N` (or `forge done N`) |
| Want practice now | `forge drill` (stored) or `ferris /drill` (fresh, targets weak spots) |
| Building a milestone | read criteria in `data/capstone.md` → write code → `ferris /check` until clean → `ferris /review src/main.rs` → `forge built MX` → git commit |
| Stuck on a borrow error | `ferris /check` — it reads the actual compiler output and teaches it |
| "Where was I?" | `forge next` (one answer) or `forge status` (everything) |
| Quick question mid-read | just type it in `ferris` — compound has live web search for current docs |

### forge reference

| command | effect |
|---|---|
| `forge` / `forge status` | full overview: bar, acts, confidence dots, notes |
| `forge next` | the single next action (chapter → drill → milestone) |
| `forge start N` | mark chapter N in progress |
| `forge done N` | mark done + show drill & milestone; auto-promotes the next chapter if nothing is in progress |
| `forge conf N 1-5` | record confidence |
| `forge note N "text"` | append a note |
| `forge built MX` | record milestone built (note + meta), reminds you to commit |
| `forge drill [N]` | print the stored drill |
| `forge undo` | roll back the last tracker change; run again to redo (snapshots in `data/backups/`, last 10 kept) |
| `forge stats` | streak, pace with projected finish date, confidence trend (vs oldest snapshot), per-act bars, revisit pick, next milestone |
| `forge serve [port]` | dashboard + docs server on 127.0.0.1 (default 8765) |
| `forge docs [--text]` | the docs: in your browser at `/docs`, or paged in the terminal with `--text` |
| `forge update [--check]` | self-update: downloads the published bundle, hash-diffs code files, applies atomically; `data/` is never touched; exec bits re-set |
| `forge version` | show the installed bundle version |
| `forge path` | print the data file location |

### ferris reference

Plain text = chat. Slash = command. Local commands work without an API key.

| command | effect |
|---|---|
| `/quiz [N]` | 2–3 questions, one at a time, on the chapter's sharpest edges; ends with a fair 1–5 rating to record |
| `/drill` | one fresh 15–30 min exercise; weaves in a weak chapter (conf ≤ 3) when one exists |
| `/review FILE` | pipes a source file (≤12 KB) in for correctness-then-idiom review |
| `/check` | runs `cargo check --message-format short` in `~/taskforge`; clean → says so, errors → Ferris teaches them |
| `/done /start /conf /note /built` | tracker updates (delegated to forge) |
| `/next` `/status` | tracker views (local, free) |
| `/model [mini\|compound\|id]` | show or switch model |
| `/transport [urllib\|curl]` | show or switch the HTTP client (auto-falls back to curl on edge-firewall 403s) |
| `/clear` | wipe chat history (tracker state is always re-read anyway) |
| `/quit` | exit |

### Environment variables

| var | default | purpose |
|---|---|---|
| `GROQ_API_KEY` | — | required for chat (free at console.groq.com/keys) |
| `FERRIS_MODEL` | `groq/compound` | or `groq/compound-mini` (~3× lower latency) |
| `FERRIS_TRANSPORT` | `urllib` | or `curl`; ferris auto-switches to curl when Cloudflare blocks Python's signature (403 / 1010) |
| `GROQ_BASE_URL` | `https://api.groq.com/openai/v1` | any OpenAI-compatible endpoint |
| `TASKFORGE_DIR` | `~/taskforge` | where `/check` runs cargo |
| `RUSTFORGE_HOME` | bundle folder | relocate the data/dashboard root |
| `RUSTFORGE_UPDATE_URL` | github.com/abod707/rustforge (raw dist zip) | where `forge update` pulls from |

## 4. How it works

### Architecture

```
            YOU (Termux terminal)
      ┌───────────┼─────────────────┐
      ▼           ▼                 ▼
 [ forge ]   [ ferris REPL ]   [ ~/taskforge ]
      │           │  ▲              ▲
 sole │     reads │  │ /done → shells out to forge
writer│           │  │ /check → cargo · /review → file
      ▼           │  │
[ data/progress.json ]          (only network hop)
      ▲           └──────▶ [ Groq API · groq/compound ]
      │ fetch                   server-side web search
[ forge serve ] ──▶ http://127.0.0.1:8765 ──▶ dashboard
```

**One file, one writer.** `data/progress.json` is the single source of truth. Only `forge` writes it — ferris's `/done` etc. shell out to forge rather than writing themselves. Writes are atomic (`.tmp` + `os.replace`), so a crash can't half-write your progress.

**Never-stale coaching.** ferris rebuilds its system prompt *from disk on every message*, injecting: all 21 chapter statuses + confidences, the current focus chapter with its drill and milestone, milestones built, and a list of weak chapters (conf ≤ 3) for spaced repetition. There is no cached state to drift.

**Why slash commands instead of model tool-calls.** Groq's compound systems (`groq/compound`, `groq/compound-mini`) run *server-side* tools (web search, visit website, code execution, Wolfram Alpha) but **don't support custom user-defined functions**. So tracker writes are deterministic local commands — instant, free, and impossible for a model to mis-fire — while the model gets compound's built-in web search for live docs and crate versions.

**The pedagogy is in the prompt.** Ferris's system prompt hard-codes the house rules: never write the learner's code; hints escalate (nudge → narrower nudge → reason together → only then the smallest working seam); compiler errors are read aloud and taught; one quiz / one drill / one milestone pointer per session; specific praise only.

**The dashboard is dumb on purpose.** A single static HTML file that `fetch()`es `progress.json` (no-store) and renders. No framework, no build step, no write path. `forge serve` is ~40 lines of stdlib `http.server` with one custom route, bound to 127.0.0.1 only — nothing is exposed to your network.

**Zero dependencies.** Both CLIs are Python stdlib only (`urllib` for HTTPS, `readline` for the REPL). Nothing to `pip install`; nothing to break on Android.

**Safe self-update.** `forge update` downloads the published bundle, verifies it's really a rust_forge zip, hash-diffs every code file, applies only real changes (atomic `.new` + rename), re-asserts exec bits on `bin/*` and `setup.sh`, and refuses to write anything under `data/` — an upgrade can never clobber your progress. `--check` is a dry run that prints the would-be changelog.

**Regret insurance.** Every tracker write snapshots the previous state into `data/backups/` first (last 10 kept, identical states skipped, failures never block a save). `forge undo` restores the newest snapshot that differs from now, after snapshotting the current state — so undo is itself undoable, and running it twice is a redo. Because backups live under `data/`, they're invisible to `forge update` by construction.

### Data schema (`data/progress.json`)

```jsonc
{
  "meta": {
    "book": "...", "total_chapters": 21, "capstone": "Taskforge",
    "milestones_built": ["M1"],      // forge built MX appends here
    "updated": "2026-06-12"          // stamped on every save
  },
  "chapters": [{
    "n": 4, "title": "Understanding Ownership",
    "act": 2,                        // 1..5 → the five acts
    "concepts": ["ownership rules", "..."],
    "status": "progress",            // done | progress | todo
    "confidence": 0,                 // 0 = unrated, else 1-5
    "exercise": "...",               // the stored 15-30 min drill
    "milestone": "M1 — ...",         // capstone milestone text (or null)
    "milestone_id": "M1",            // (or null)
    "notes": "", "completed": ""     // free text · ISO date
  }]
}
```

Hand-editing is fine — it's your file. Keep the field names and status values intact.

### The cloud mirror

The original cloud deployment still exists and works: the progress table, the Taskforge capstone document, the dashboard artifact, and the saved **Ferris — Rust Coach** agent. They don't sync with local automatically; treat one as primary (local, presumably) and the other as a backup/second screen.

## 5. What can be improved

Honest limitations first, then a roadmap. Several items are deliberately *your* future exercises.

### Known limitations

- **No cloud↔local sync** — the two deployments drift apart unless you update both.
- **Dashboard is read-only** — you update via CLI and refresh; no tapping a chapter to mark it done.
- **Chat history dies with the session** — ferris forgets the conversation on exit (tracker state persists; rapport doesn't).
- **Self-reported confidence** — `/quiz` suggests a rating, but `/conf` trusts you.
- **Streak history starts at v1.5** — the `data/activity.json` day-log only records from the day you install it; older streaks are reconstructed best-effort from completion dates and recent snapshots.
- **Compound can't drive the tracker** — by design (no custom tools), the model can only *tell* you which command to run.
- **First `cargo check` on Android is slow** — `/check` has a 5-minute timeout; warm the build manually once.

### Roadmap — easy wins

- ✅ **Auto-backup** + **`forge undo`** — shipped in v1.3.0: every write snapshots first (`data/backups/`, last 10, update-proof since updates never touch `data/`); undo restores the newest differing snapshot and is itself undoable (undo twice = redo).
- **Persistent ferris history**: save/load the message list to `~/.ferris_history.json`.
- ✅ **Streak + stats** — shipped in v1.5.0: `forge stats` reads the tracker, the snapshot history, and a tiny `data/activity.json` day-log (touched on every write) for streaks, pace, a projected finish date, and a confidence trend.
- **Study reminders**: Termux:API notifications (`pkg install termux-api`, then `termux-notification` from cron via `termux-job-scheduler`).

### Roadmap — medium

- **Cloud sync**: a `forge sync` that pushes/pulls the Hyperagent table through its API (or just exports/imports CSV).
- **Hybrid model mode**: ferris auto-routing — `groq/compound` for questions that need live search, a tool-calling model (e.g. Llama 3.3 70B on Groq) for sessions where the model itself updates the tracker via real function calls.
- **Spaced-repetition queue**: compute review cards from confidence × days-since-completed; surface them in `/drill`.
- **Dashboard write-back**: add a tiny POST route to `forge serve` so tapping a chapter updates the JSON.

### Roadmap — the dogfood tier 🦀

The best improvements are the ones that double as Rust practice:

- **Rewrite forge in Rust** after M11 — it's a JSON-backed CLI: you'll have built every skill it needs by chapter 14. Drop-in replace the Python one. The ultimate graduation exercise.
- **Point the dashboard at Taskforge itself** at M18 — your capstone's web server (`taskforge serve`) serving your *learning* data: full circle.
- **A ratatui TUI** for the tracker once you've done some stretch goals.

## 6. Troubleshooting — grouped and exhaustive

> Browse this on the phone: `forge docs` (browser) or `forge docs --text` (terminal).

### Install & Termux

| symptom | fix |
|---|---|
| Termux acts ancient / packages missing | install Termux from **F-Droid** — the Play Store build is frozen |
| `pkg install` fails / mirror timeouts | `termux-change-repo` → pick another mirror → `pkg update` → retry |
| "unable to locate package" | `pkg update` first, then `pkg search <name>` |
| out of space (rust ≈ 1 GB) | `df -h $PREFIX` · `pkg clean` · `cargo clean` in old projects |
| `unzip: command not found` | `pkg install unzip` |
| Android kills Termux mid-build (12+ phantom-process killer) | `termux-wake-lock` before long builds · exempt Termux from battery optimization |
| can't reach phone Downloads | `termux-setup-storage` once → `/sdcard/Download` |

### forge & your data

| symptom | fix |
|---|---|
| `forge: command not found` | `source ~/.bashrc` (zsh: `~/.zshrc`) or restart Termux — setup.sh writes PATH to both |
| `permission denied: forge/ferris` | `chmod +x ~/rustforge/bin/*` (≥1.2 update re-sets bits automatically) |
| "progress.json is corrupted" | `forge undo` → newest good snapshot; or copy one from `data/backups/` over it |
| marked the wrong chapter | `forge undo` — run again to redo |
| moving to a new phone | copy the whole `rustforge/` folder, run `bash setup.sh` there — data travels with it |
| start completely over | re-download the bundle and unzip **without** the `-x "rustforge/data/*"` exclusion |

### dashboard

| symptom | fix |
|---|---|
| "can't reach progress.json" | must be served: `forge serve` → `http://127.0.0.1:8765` (file:// can't fetch) |
| port busy | `forge serve 8780` |
| open from another device | intentionally impossible — bound to 127.0.0.1 (your data stays on the phone) |
| numbers look stale | the page reads live per load — refresh after changes |

### ferris & Groq

| symptom | fix |
|---|---|
| ⚠ GROQ_API_KEY not set | free key at console.groq.com/keys → export in your rc (zsh: `~/.zshrc`!) → `source` it |
| `[http401]` | key wrong/revoked — make a new one, update the rc, source it |
| `[http429]` | free-tier rate limit — wait a minute, or `/model mini` |
| `[cf403] error code: 1010` | edge firewall blocked Python's signature — auto-switches to curl; ensure `pkg install curl`; force: `FERRIS_TRANSPORT=curl ferris` |
| model not found / decommissioned | `/model mini`, or set `FERRIS_MODEL` to a current id (console.groq.com/docs/models) |
| replies slow | `/model mini` — ~3× lower latency |
| ferris forgot yesterday's chat | by design — history dies with the session; tracker state is always re-injected |
| `/check` times out | first build is heavy: run `cargo check` once manually with `termux-wake-lock`, retry |
| `/review` says truncated | files > 12 KB are cut — review one module at a time |
| privacy: what leaves the phone? | only your chat text + a tracker summary, to Groq over HTTPS; the key never leaves your env |
| no internet / VPN blocks api.groq.com | local commands still work; switch networks |

### cargo & Rust on Termux

| symptom | fix |
|---|---|
| `rustup` fails | unsupported on Android — `pkg install rust` (native toolchain) |
| crate fails with linker/cc errors | native-dep crates need `pkg install binutils clang make` — std-only work (until M11) avoids this |
| need an editor | `pkg install micro` (friendly) or neovim/helix · `pkg install rust-analyzer` for completions |
| git commit rejected (identity) | once: `git config --global user.name "You"` + `user.email "you@…"` |
| phone hot / build dies in background | `termux-wake-lock`, plug in, prefer `cargo check` while iterating |
| storage filling up | `cargo clean` in finished projects — target/ is huge |

### updates

| symptom | fix |
|---|---|
| update fetched an old version | CDN edge cache — forge ≥ 1.2.1 busts automatically; manual curl: append `?v=$(date +%s)` |
| "doesn't look like a rust_forge bundle" | partial/corrupted download — retry; nothing was touched |
| what can an update break? | nothing under `data/` — code is hash-diffed, atomic, exec bits re-set |
| preview before applying | `forge update --check` |

## 7. FAQ — the learning flow

**I finished a chapter. What exactly do I do?**
The loop: `ferris` → `/quiz` → answer honestly → `/conf N x` → `/done N` → the 15–30 min drill → build the unlocked milestone → `/check` + `/review` → `forge built MX` → commit.

**The quiz went badly (conf ≤ 2). Re-read the whole chapter?**
No — re-reading is the weakest review. Do the drill, attempt the milestone, bring compiler errors to ferris. Weak chapters are auto-woven into future drills (spaced repetition). Re-read only the section you couldn't answer.

**Can I skip chapters?**
4 (ownership), 6 (enums), 9 (errors), 10 (traits/lifetimes), 13 (iterators) are load-bearing. Chapter 14 can slide. Don't skip the gauntlet.

**The drill feels too easy / too hard.**
`/drill` and tell ferris why — it calibrates from your confidence numbers. Drills should bite a little.

**Can I change the capstone theme?**
Yes — milestones are theme-agnostic. Re-skin tasks → recipes, workouts, flashcards, expenses; keep the done-when criteria; edit `data/capstone.md`.

**Ferris refuses to write my code. Bug?**
Feature — ground rule 5. Quiz, hints (escalating), review, explain. After two genuinely failed rounds it shows the smallest working seam. The struggle is the curriculum.

**How long should a chapter take?**
1–3 days early on; chapters 4, 10, 15 commonly take longer — they're the bosses. Speed isn't the metric; confidence ≥ 4 before the next act is.

**Stuck on a borrow error for an hour.**
Ground rule 7: 30 minutes max, then `ferris /check` or paste the exact error. Reading errors *is* the skill being trained.

**What's my backup strategy?**
The `rustforge/` folder is the complete state — copy it anywhere or `git init` it. `data/backups/` guards against fat-fingers, not lost phones. Push `~/taskforge` to a free remote once you hit M4.

**Local vs cloud — which is real?**
Both; they don't sync. Local is primary. The cloud thread keeps the table, capstone doc, web dashboard, and the saved Ferris agent as a mirror.

---

*Components: forge (Python stdlib CLI) · ferris (Python stdlib REPL → Groq `groq/compound`) · dashboard (static HTML + fetch) · data (progress.json + capstone.md) · setup.sh. Book: doc.rust-lang.org/book (2024 ed., 21 chapters). Capstone: Taskforge M0–M18.*
