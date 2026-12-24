# Changelog

All notable changes to this project are documented here.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]
### Added
- `scripts/install.sh` installs the reference files and an upload-ready
  `SKILL.md` under `${XDG_DATA_HOME:-~/.local/share}/freebuff-simple-memory`,
  installs `freebuff-memory-verify` in `~/.local/bin`, and can add the memory
  section to a project's `AGENTS.md` between managed markers.
- `scripts/uninstall.sh` removes the local installation and the managed
  `AGENTS.md` sections, including projects recorded during installation. Memory
  entries and an uploaded account skill are left untouched.
- `scripts/install.test.sh` covers installation, idempotency, uninstallation,
  invalid or read-only `AGENTS.md`, and partial uninstall failures; it replaces
  the unrelated gortex test.

### Changed
- Documentation is English-only. The German pages were removed and the English
  pages moved to canonical paths (`README.md`, `bootstrap/bootstrap.md`,
  `guide/memory-guide.md`, `agents-md/memory.md`, `skill/memory-bootstrap.md`,
  `docs/*.md`, `examples/README.md`, `examples/example-store.md`).

## [1.2.3] - 2026-11-27

### Changed

- Both skill versions state that the session start also applies when a chat is
  continued from a summary or when the first message jumps straight into a topic;
  the store is never read only after the user asks for it.
- Both skill files now document the recommended description field. It names the
  trigger — "at the start of every chat and every task" — instead of only
  describing what the skill does, so an ordinary opening is enough to load it.

## [1.2.2] - 2026-11-27

### Changed

- English documentation uses English topic names throughout: `preferences`,
  `decisions`, `tech` and `project-<name>`. The German pages keep `vorlieben`,
  `entscheidungen`, `technik` and `projekt-<name>`. Both READMEs now state that
  topic names follow the language of the store.
- Every German page links to its English counterpart, so each pair points in
  both directions.
- `README.en.md` links both skill versions and repeats that only one of them may
  be stored as an active skill.
- `docs/quickstart.en.md` step 3 uses the English skill, states the one-version
  rule, and documents `--require` in more detail.
- `skill/memory-bootstrap.en.md` uses the placeholder `project-<name>`.

## [1.2.1] - 2026-11-27

### Added

- `skill/memory-bootstrap.en.md` — English version of the skill, with a prominent
  warning that only one of the two versions may be stored as an active skill.

### Changed

- `skill/memory-bootstrap.md` now carries the matching warning, and both READMEs
  point at the two versions.
- `docs/quickstart.md` and `docs/cleanup-runbook.md` (plus the English runbook)
  document that `--require` phrases are case-sensitive.

## [1.2.0] - 2026-11-27

### Added

- `docs/quickstart.en.md`, `docs/anti-patterns.en.md`,
  `docs/cleanup-runbook.en.md`, `examples/README.en.md` and
  `examples/beispielspeicher.en.md` — English translations of all documentation.

### Changed

- Both READMEs now link each document in both languages.

## [1.1.0] - 2026-11-27

### Added

- `docs/quickstart.md` — setup order (bootstrap → preferences → skill → AGENTS.md
  → test → backup) with expected results for each check.
- `docs/anti-patterns.md` — eight failure modes seen in practice: store as chat log,
  hard-coded IDs, oversized bootstrap, deleting without backup, multi-word search,
  duplicates across topics, `update` without `get`, topics created in advance.
- `docs/cleanup-runbook.md` — cleanup as a checklist, plus what never to touch and
  how to restore from a backup.
- `examples/` — a filled example store for a fictional project, usable as a template.
- `scripts/verify-backup.py` — compares two backups, reports missing or changed
  entries, checks required phrases, and exits 0 only when nothing is missing.
  Includes `--self-test`.
- English versions of `bootstrap/bootstrap.md`, `leitfaden/speicherleitfaden.md`
  and `agents-md/gedaechtnis.md` (`.en.md` suffixes).

### Changed

- Both READMEs now link the documentation table and the English building blocks.

## [1.0.0] - 2026-11-27

First public shape of the setup.

### Added

- `bootstrap/bootstrap.md` — the `_bootstrap` memory entry: identity, session start
  order, six working rules, and a pointer to the detailed guide. Kept deliberately
  short because it is read at every session start.
- `leitfaden/speicherleitfaden.md` — detailed rules: what to store, what not to
  store, topic layout, importance scale, merge/rename behaviour, concurrent
  sessions, and the note that `search` matches contiguous strings only.
- `agents-md/gedaechtnis.md` — a ready-to-paste `AGENTS.md` section for code
  sessions, including repository precedence over the memory and behaviour when the
  memory server is unavailable.
- `skill/memory-bootstrap.md` — wording for an account-wide skill that triggers
  the session start in every chat.
- `README.md` — German overview, structure, design decisions and limits.
- `README.en.md` — English translation.
- `CHANGELOG.md` — this file.
- `LICENSE` — MIT.

### Design decisions

- **One source for preferences.** Language and tone live only in the `vorlieben`
  topic; duplicating them in the bootstrap makes two versions drift apart.
- **No hard-coded record IDs.** The same store can be written by several sessions
  on one machine, so topics and IDs change. Always resolve through `topics()`,
  `list(topic=…)` and `get(id)`.
- **One topic per project** (`projekt-<name>`) instead of a shared bucket.
- **Back up before cleanup.** The server has neither a trash bin nor an undo;
  merge first, verify the copy, delete the originals last.
- **Cleanup only when it pays off** — around 25–30 records, on duplicates, or
  after a project phase. `dreaming` is a paged read with a suggestion, not an
  automation.
