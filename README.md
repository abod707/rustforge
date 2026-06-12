# 🦀 rust_forge — a local Rust learning system for Termux

Everything runs **on your phone**. No cloud, no accounts — except one free Groq API key for the coach. Your data is one JSON file you own.

**Home:** [github.com/abod707/rustforge](https://github.com/abod707/rustforge) · updates ship from this repo via `forge update` · roadmap: [ROADMAP.md](ROADMAP.md) · license: MIT

```
rustforge/
├── setup.sh             one-time setup (packages, PATH, capstone scaffold)
├── bin/
│   ├── forge            progress tracker CLI  (python, stdlib only)
│   └── ferris           your Rust coach       (Groq · compound model)
├── dashboard/
│   └── index.html       the rust_forge dashboard (served locally)
└── data/
    ├── progress.json    THE source of truth — all 21 chapters, drills, milestones
    └── capstone.md      Taskforge: the capstone plan, M0–M18 with done-when criteria
```

## Install

1. **Get Termux from F-Droid** (the Play Store build is outdated): https://f-droid.org/packages/com.termux/
2. In Termux, download and unpack the bundle:

```sh
curl -L -o rustforge-termux.zip "https://raw.githubusercontent.com/abod707/rustforge/main/dist/rustforge-termux.zip?v=$(date +%s)"
unzip rustforge-termux.zip && cd rustforge
bash setup.sh
source ~/.bashrc   # zsh: source ~/.zshrc
```

3. **Give ferris its brain** — a free Groq key:

```sh
# create a key at https://console.groq.com/keys then:
echo 'export GROQ_API_KEY="gsk_your_key_here"' >> ~/.bashrc
source ~/.bashrc
```

> Keep the key on your device only. Never paste it into chats or commit it to git.

## Updating

```sh
forge update --check   # see what would change
forge update           # apply it
```

Updates pull from **this repo** (`dist/rustforge-termux.zip` on `main`), hash-diff every code file, and apply only real changes, atomically. Everything under `data/` (your progress, the capstone plan) is **never touched**, and executable bits are re-set automatically. Override the source with `RUSTFORGE_UPDATE_URL`.

## The daily loop

```
read a chapter of the book      https://doc.rust-lang.org/book
        │
        ▼
ferris  →  /quiz                Ferris grills you on the sharp edges
        →  /conf 4 4            record how it went
        │
        ▼
forge drill   (or ferris /drill for a fresh one)
        │                       15–30 min, while it's hot
        ▼
build the Taskforge milestone   data/capstone.md has the done-when criteria
        →  ferris /review src/main.rs     idiomatic review, no spoilers
        →  ferris /check                  compiler errors, explained
        →  forge built M1                 record it 🎉
        │
        ▼
forge serve   →  http://127.0.0.1:8765    watch the forge fill up
```

## forge — the tracker

| command | what it does |
|---|---|
| `forge` / `forge status` | overview of all 21 chapters, acts, confidence |
| `forge next` | the one thing to do right now |
| `forge done 4` | mark chapter 4 done (prints its drill + milestone) |
| `forge start 5` | mark a chapter in progress |
| `forge conf 4 5` | rate your confidence 1–5 |
| `forge note 4 "slices clicked"` | append a note |
| `forge built M1` | record a capstone milestone 🎉 |
| `forge drill [4]` | show the stored 15–30 min drill |
| `forge undo` | roll back the last tracker change — run again to redo (auto-snapshots: `data/backups/`, last 10) |
| `forge stats` | streak 🔥, pace + projected finish, confidence trend, what to revisit |
| `forge serve [port]` | serve the dashboard + docs (default 8765) |
| `forge docs [--text]` | the full docs: browser at `/docs`, or terminal with `--text` |
| `forge update [--check]` | pull the latest bundle — **code files only, `data/` is never touched**, exec bits re-set |
| `forge version` | show the installed bundle version |
| `forge path` | where your data lives |

## ferris — the coach

Start with `ferris`. Type normally to chat; slash commands do the rest:

| command | what it does |
|---|---|
| `/quiz [N]` | get quizzed on a chapter, one question at a time |
| `/drill` | a fresh exercise calibrated to your weak spots |
| `/review FILE` | pipe a source file in for idiomatic review |
| `/check` | run `cargo check` on ~/taskforge — Ferris explains the errors |
| `/done /start /conf /note /built` | update the tracker without leaving the chat |
| `/next` `/status` | tracker info (local, no API call) |
| `/model mini` | switch to groq/compound-mini (3× lower latency) |
| `/clear` | wipe conversation history |

**House rules (enforced by Ferris):** it never writes your exercise or capstone code. It quizzes, hints, reviews, and explains. The struggle is the curriculum.

- Model: `groq/compound` — has **built-in web search**, so Ferris can check current docs and crate versions. Custom function-calling isn't supported by compound systems, which is why tracker updates are slash commands.
- Env overrides: `FERRIS_MODEL`, `FERRIS_TRANSPORT` (`urllib`|`curl`), `GROQ_BASE_URL`, `TASKFORGE_DIR` (default `~/taskforge`), `RUSTFORGE_HOME`.
- Transport: ferris talks to Groq via Python's urllib and **auto-switches to curl** if an edge firewall (Cloudflare "error code: 1010") blocks Python's client signature. `/transport` shows or switches it.

## The dashboard

```sh
forge serve
# open http://127.0.0.1:8765 in your browser
```

Progress ring, the five acts, you-are-here marker, per-chapter drills, and the M0–M18 capstone rail — all read live from `data/progress.json`. Update with forge/ferris, refresh the page.

## The capstone

Read `data/capstone.md`. Short version: you build **Taskforge**, a CLI task manager, one milestone per chapter (M0–M18) in `~/taskforge`. By the end it has structs, enums, modules, file persistence, traits, tests, a real CLI, iterators, undo, an autosave thread, async due-dates, pluggable renderers, a query language, and its own web server. `setup.sh` scaffolds the cargo project; everything after that is yours.

## Troubleshooting

**The exhaustive guide lives on your phone: `forge docs` (browser) or `forge docs --text` (terminal)** — install & Termux quirks, data recovery, every ferris/Groq error, cargo-on-Android gotchas, and a learning-flow FAQ. Highlights:

- **`rustup` doesn't work on Android** — that's expected. Termux ships a native toolchain: `pkg install rust`.
- **First `cargo` build is slow / phone sleeps** — run `termux-wake-lock` first.
- **`forge: command not found`** — run `source ~/.bashrc` (zsh: `source ~/.zshrc`), or restart Termux.
- **`permission denied: ferris`** — the executable bit got lost (e.g. after a manual partial update): `chmod +x ~/rustforge/bin/*`.
- **Using zsh?** PATH and `GROQ_API_KEY` exports belong in `~/.zshrc` — zsh doesn't read `~/.bashrc`. (`setup.sh` writes both automatically.)
- **Update fetched an old version** (e.g. `VERSION` missing from the zip, or `forge version` looks stale) — a CDN edge served a cached copy. `forge update` (≥ 1.2.1) busts caches automatically; for a manual curl, append `?v=$(date +%s)` to the download URL.
- **Dashboard says "can't reach progress.json"** — it must be served: `forge serve`, then open `http://127.0.0.1:8765`. Opening index.html directly as a file won't work.
- **Port busy** — `forge serve 8780`.
- **ferris: 401** — bad/missing `GROQ_API_KEY`. **429** — free-tier rate limit, wait a moment. **Model error** — `/model mini`.
- **ferris: `[cf403] error code: 1010`** — Cloudflare blocking Python's client signature (not your key). ferris auto-switches to its curl transport; make sure curl is installed (`pkg install curl`) or force it: `FERRIS_TRANSPORT=curl ferris`.
- **Want the phone's Downloads folder?** — `termux-setup-storage` once, then it's at `/sdcard/Download`.

## Uninstall

Delete the `rustforge` folder and remove the `# rust_forge` PATH line from `~/.bashrc`. Your capstone lives separately in `~/taskforge`.
