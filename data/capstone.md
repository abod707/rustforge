# Taskforge — A Rust Capstone That Grows With the Book

## The Pitch

**Taskforge** is a command-line task manager you build incrementally — one milestone per Rust Book chapter.

A task manager is deceptively perfect for learning Rust: it needs owned data (ownership), shaped data (structs & enums), organization (modules), storage (collections), files that fail (error handling), shared behavior (traits), correctness (tests), a real interface (CLI), data flow (iterators), history (smart pointers), responsiveness (threads & async), and a finale (a web server).

By chapter 21 you'll have a tested, documented, multi-crate, concurrent CLI app with a local web dashboard — written entirely by you.

**End state:** `taskforge add / list / done / search / stats / undo`, file persistence, background autosave, async due-date reminders, three output formats, a filter mini-language, and `taskforge serve` rendering your tasks in the browser via a thread pool you wrote yourself.

## Ground Rules

1. **Build the milestone right after finishing the chapter**, while it's fresh.
2. **At least one git commit per milestone**; the message names the milestone (e.g. `M3: command enum`).
3. **Refactoring is the curriculum.** When a new chapter reveals a better way, rewrite the old code. You will rewrite the storage layer at least three times. That's the point, not a detour.
4. **Standard library only until M11** (chapter 14) — feel the friction the ecosystem solves before adopting crates.
5. **Write it yourself; let the coach review.** No pasted generated code — explanations and nudges only.
6. From M4 on, keep `cargo fmt` and `cargo clippy` clean.
7. Stuck more than ~30 minutes on a borrow error? Bring the exact compiler output to Ferris — reading errors is a skill being trained too.

## Milestones M0–M6 · The Core (Ch 1–9)

**M0 — Setup** *(after Ch 1)*
Build: `cargo new taskforge`; `git init`; first commit.
Done when: `cargo run` prints a welcome banner.

**M1 — Core loop** *(after Ch 4 · Ownership)*
Build: a `Vec<String>` task list living in `main`; a stdin loop with `add <text>` and `list`; helper functions that **borrow** (`&[String]`, `&str`) rather than take ownership — on purpose.
Done when: you can add and list tasks in one session, and you can explain why each helper borrows instead of owning.
Cements: moves, borrows, slices.

**M2 — The Task struct** *(after Ch 5)*
Build: `struct Task { title, done, created }`; `Task::new()`; `mark_done(&mut self)`; `derive(Debug)`.
Done when: `list` prints real tasks and `done <n>` flips the flag.
Cements: methods, `&mut self`, associated functions.

**M3 — Enums in charge** *(after Ch 6)*
Build: `Status` (Todo/Doing/Done) and `Priority` (Low/Med/High) replace bools; a `Command` enum (Add/List/Done/Quit/Unknown) parsed from the input line; one `match` dispatches everything.
Done when: invalid input never crashes — it becomes `Command::Unknown` plus a help hint.
Cements: enums with data, exhaustive match, Option.

**M4 — Library shape** *(after Ch 7)*
Build: split into `lib.rs` (modules: `task`, `store`, `cli`) + a thin `main.rs`; a deliberate `pub` API.
Done when: `main.rs` is under ~20 lines and everything else lives in the library.
Cements: module tree, pub, use.

**M5 — Real storage** *(after Ch 8)*
Build: the `store` module owns `Vec<Task>` + a `HashMap<String, Vec<usize>>` tag index; tags via `add "buy milk" +home`; `search <word>`.
Done when: tag and keyword search both work, and you've hit (and fixed) at least one borrow fight with the index.
Cements: Vec, String/UTF-8, HashMap, entry API.

**M6 — Persistence that fails honestly** *(after Ch 9)*
Build: save/load to a text file using a simple line format you invent (no serde yet); a `TaskError` enum; every fallible path returns `Result` and uses `?`; zero `unwrap` outside tests.
Done when: a missing file, a corrupted line, and a read-only file each produce a distinct, friendly error.
Cements: Result, `?`, custom errors, panic policy.

## Milestones M7–M11 · Abstraction (Ch 10–14)

**M7 — Traits draw the seams** *(after Ch 10)*
Build: `trait Store { fn save(..) -> Result<..>; fn load(..) -> Result<..>; }` with a `FileStore` impl; `impl Display for Task`; one generic helper (e.g. a filter taking `P: Fn(&Task) -> bool`).
Done when: swapping in a second `InMemoryStore` (for tests) requires zero changes to CLI code.
Cements: traits, bounds, generics, Display.

**M8 — Tests as a habit** *(after Ch 11)*
Build: unit tests for task logic and the store; integration tests in `tests/` that touch only the pub API; refactor anything that resisted testing.
Done when: `cargo test` meaningfully covers add/done/search and a save→load round-trip.
Cements: test organization, assert family, testable design.

**M9 — A real CLI** *(after Ch 12)*
Build: argument-driven interface (`taskforge add "..."` etc.) with `env::args`; `Config::build` with helpful errors; errors to stderr; non-zero exit codes on failure.
Done when: `taskforge list | head` behaves like a good Unix citizen and bad args print usage to stderr.
Cements: minigrep patterns, separation of concerns, process discipline.

**M10 — Iterator brain** *(after Ch 13)*
Build: replace every index loop in list/search with iterator chains; add `stats` (counts by status and priority, oldest open task).
Done when: clippy has no loop-related nags and `stats` is a single expressive chain you can read aloud.
Cements: closures, adapters vs consumers, laziness.

**M11 — Workspace & ecosystem** *(after Ch 14)*
Build: a workspace with `taskforge-core` (library) + `taskforge-cli` (binary); `///` docs on all public items; **now** adopt one external crate deliberately (clap for args, or serde for storage) and write down exactly what hand-rolled code it replaced.
Done when: a stranger could use `taskforge-core` from `cargo doc --open` alone.
Cements: workspaces, documentation, dependency judgment.

## Milestones M12–M14 · Power (Ch 15–17)

**M12 — Undo** *(after Ch 15)*
Build: a command-history stack recording inverse operations; an `undo` command; use Box/Rc/RefCell **only where sharing genuinely demands it** — justify each choice in a comment.
Done when: add → done → undo → undo round-trips state exactly, and every smart pointer has a written justification.
Cements: Box, Rc, RefCell, interior-mutability judgment.

**M13 — Autosave thread** *(after Ch 16)*
Build: a worker thread owns persistence; the main thread sends change events over an mpsc channel; `Arc<Mutex<_>>` only at the boundary that needs it.
Done when: rapid-fire commands never lose data and a clean shutdown joins the worker.
Cements: spawn, channels, Arc/Mutex, Send & Sync intuition.

**M14 — Due dates, asynchronously** *(after Ch 17)*
Build: optional due dates; an async watcher that flags due/overdue tasks (trpl from the book, or tokio).
Done when: an overdue task surfaces a reminder without ever blocking normal CLI use.
Cements: async/await, tasks vs threads, race/select, streams.

## Milestones M15–M18 · Mastery (Ch 18–21)

**M15 — Pluggable output** *(after Ch 18)*
Build: `trait Renderer { fn render(&self, tasks: &[Task]) -> String }` with Plain, Table, and Json renderers; a `--format` flag picks one at runtime via `Box<dyn Renderer>`.
Done when: adding a fourth renderer touches exactly one new file plus one match arm.
Cements: trait objects, dynamic dispatch, object safety.

**M16 — Query language** *(after Ch 19)*
Build: filter expressions — `taskforge list status:doing tag:home before:2026-07-01` — parsed with the full pattern toolbox (guards, bindings, destructuring).
Done when: combined filters work and an unknown filter key produces an error naming the bad token.
Cements: patterns everywhere.

**M17 — Polish pass** *(after Ch 20)*
Build: a `TaskId` newtype everywhere a bare usize used to be; a `task!` macro for test fixtures; type aliases for any gnarly signatures.
Done when: tests read beautifully and mixing up an ID with an index no longer compiles.
Cements: newtype, declarative macros, advanced traits.

**M18 — Ship it** *(after Ch 21)*
Build: embed the book's multithreaded web server as `taskforge serve`: `GET /` renders tasks as HTML, `GET /tasks.json` reuses your Json renderer; graceful shutdown.
Done when: your browser shows your real task list, served by a thread pool you wrote yourself.
Cements: everything. 🎉

## Stretch Goals

- A TUI mode with **ratatui**
- **SQLite** storage (rusqlite) behind the `Store` trait — the seam you cut at M7 pays off here
- Publish `taskforge-core` to **crates.io** for real
- Property tests with **proptest**; benchmark search with **criterion**
- A second front-end (an **axum** JSON API or an **egui** desktop app) reusing `taskforge-core` unchanged
