# treegrep

**treegrep** is a Ruby tool and library that resolves a **search root** (current working directory or an explicit path), walks regular files under that root, and matches **file names** and/or **file contents** with optional filters: depth, hidden files, extension include/exclude, directory exclusions, modified/created time windows, symlink following, **Git path scopes** (tracked, untracked, staged, unstaged, staged+modified, specific commit, commit range), permission modes on unreadable entries, invert / whole-word matching, `max_results` / count-only output, sorted results, and **text / JSON / YAML** output. Behavior is specified and traced in TIED (`REQ-TREEGREP_*`).

**Summary**

| Topic | Where |
| --- | --- |
| Run searches from the shell | This file — CLI, `--help` snapshot, pipeline diagram, three compound examples |
| API contracts and Ruby snippets | [`docs/api.md`](docs/api.md) |
| Short recipes per feature | [`docs/real-world-uses.md`](docs/real-world-uses.md) |
| How LEAP + TIED + CITDP keep docs, tests, and code aligned | [`docs/tied-methodology-traceability.md`](docs/tied-methodology-traceability.md) |

## Requirements

- Ruby 3.x (stdlib only; no gems required for the current module)
- Optional: [`Gemfile`](Gemfile) / [`Gemfile.lock`](Gemfile.lock) pin a Ruby version for local tooling; they do not add runtime gem dependencies.

## Running the CLI

From a clone of this repository:

```bash
ruby bin/treegrep [options] [--] [PATH]
```

If `treegrep` is installed on your `PATH`, use `treegrep` instead of `ruby bin/treegrep`.

## `--help` (full reference)

Every flag and exit code is listed here (same output as `ruby bin/treegrep --help`):

```text
treegrep — concise usage

Showing help does not run a search.

Queries
  • File name — match against the file basename (substring or regex; case modes via the library).
  • Content — scan file lines for a literal or regex pattern (with optional case modes; CLI applies a default max file size for content scans unless you pass 0 or unlimited — see --help).

Filters
  • Time bounds — restrict files by modified or created time (after / before, with a time field).
  • Excluded directories — skip by directory name, relative path, or relative path pattern.
  • Git scope — optionally limit paths to tracked, untracked, staged, modified, commit, or range views (when using Git integration).

For programmatic use, see the Treegrep library modules (SearchRoot, SearchRun, SearchMatch).


--- CLI usage ---

Usage: treegrep [options] [--] [PATH]

At least one of --name / -n or --content / -e is required (non-empty after strip).

Queries
  -n, --name STRING                  File basename substring or pattern
  -e, --content STRING               Content substring or pattern
      --match-logic LOGIC            When both queries active: and or or (default: and)

Search root
      --root PATH                    Search root (default: current directory)
      PATH                           Optional positional root if --root not set

Output
      --format FORMAT                text (default), json, or yaml
      --absolute-paths               Print expanded absolute paths
      --sort ORDER                   path, modified, or created
      --text-style STYLE             grouped (default) or plain (legacy path:line:text per hit)
      --count                        Print only match count (text mode)
      --max-results N                Stop after N matching paths
      --no-header                    Suppress stderr report header on search runs
      --quiet-header                 Same as --no-header
      --no-color                     Disable ANSI color/style in text mode

Match modes
      --name-regex                   Treat --name as a Ruby regexp
      --content-regex                Treat --content as a Ruby regexp
  -i, --ignore-case                  Case-insensitive (non-regex: both; regex: compile with /i)
      --invert-name                  Invert file-name match
      --invert-content               Invert content match
      --word-regexp                  Whole-word content match (non-regex only)
      --max-content-file-bytes SIZE  Alias: --max-content-size
                                       Content scan is skipped when file size >= cap (no line hits under non-invert rules).
                                       Cap: integer bytes, or binary suffix (K M G T, e.g. 512M, 1G = 1 GiB).
                                       Default when omitted: 1 GiB. Disable: --max-content-file-bytes 0 or unlimited.
      --content-include-binary       Scan files sniffed as binary

Filters
      --include-hidden               Include hidden files and directories
      --follow-symlinks              Follow symlinks when traversing
      --include-ext EXT              Include extension (repeatable; e.g. .rb or rb)
      --exclude-ext EXT              Exclude extension (repeatable)
      --exclude-dir NAME             Exclude directory basename (repeatable)
      --exclude-dir-relative REL     Exclude relative dir path (repeatable)
      --exclude-dir-regex PAT        Exclude dir path regexp (repeatable; Ruby source)
      --min-depth N                  Minimum file depth under root
      --max-depth N                  Maximum file depth under root

Time bounds
      --after TIME                   Lower time bound (see docs/api.md for coercion)
      --before TIME                  Upper time bound
      --time-field FIELD             modified or created

Git
      --git-scope SCOPE              tracked, untracked, staged, modified_unstaged, staged_and_modified, specific_commit, commit_range, or all
      --commit-ref REF               For specific_commit scope
      --commit-range RANGE           For commit_range scope
      --include-deleted              Include deleted paths in commit scopes
      --no-include-renamed           Omit rename/copy sources in commit scopes
      --history-content-source SRC   working_tree_only or commit_snapshot (specific_commit only)

Permissions
      --permission MODE              Unreadable entry behavior: fail (default), warn, or silent

General
  -h, --help                         Show this help and exit
  -V, --version                      Print version and exit

Examples
  treegrep -e PATTERN
  treegrep -n .rb -e def
  treegrep -e foo --format json .
  treegrep -e bar --no-color
  treegrep -e bar --text-style plain

Exit codes: 0 success, 1 usage, 2 error.

---
treegrep 0.1.0 (build dev)
```

Time-string coercion for `--after` / `--before` is documented in [`docs/api.md#time-bounds-and-permission-behavior-during-traversal`](docs/api.md#time-bounds-and-permission-behavior-during-traversal).

### CLI search pipeline

```mermaid
flowchart LR
  Args["CLI argv\n(OptionParser)"] --> Root["Resolve\nsearch root"]
  Root --> Walk["Traverse\ntree"]
  Walk --> Filters["Traversal gates\ndepth ext hidden\nsymlink time dirs"]
  Filters --> GitGate["Git scope\ngate"]
  GitGate --> Match["Name and/or\ncontent match"]
  Match --> Out["Output\ntext JSON YAML"]
```

### CLI options by category

```mermaid
flowchart TB
  subgraph queries [Queries_and_root]
    A["-n --name -e --content\n--match-logic"]
    B["--root or PATH"]
  end
  subgraph matchModes [Match_modes]
    C["--name-regex --content-regex\n-i --invert-name --invert-content\n--word-regexp --max-content-file-bytes\n--content-include-binary"]
  end
  subgraph traversal [Traversal_filters]
    D["--include-hidden --follow-symlinks\n--include-ext --exclude-ext\n--exclude-dir variants\n--min-depth --max-depth"]
  end
  subgraph timeBounds [Time_bounds]
    E["--after --before --time-field"]
  end
  subgraph gitOpts [Git]
    F["--git-scope --commit-ref\n--commit-range --include-deleted\n--no-include-renamed\n--history-content-source"]
  end
  subgraph outputOpts [Output]
    G["--format --absolute-paths\n--sort --text-style\n--count --max-results\n--no-header --no-color"]
  end
  subgraph perms [Permissions]
    H["--permission"]
  end
  subgraph general [General]
    I["-h --help -V --version"]
  end
```

## Real-world examples (many flags each)

These are **compound** commands; see [`docs/real-world-uses.md`](docs/real-world-uses.md) for shorter single-feature recipes.

### 1. Pre-commit security-style scan (staged + extensions + JSON)

Staged paths only, OR logic on name vs content, case-insensitive regex in content, narrow file types, skip heavy dirs, machine-readable paths.

```bash
ruby bin/treegrep \
  -n ".env" -e "password|secret|api_key" \
  --content-regex --ignore-case \
  --git-scope staged \
  --include-ext rb --include-ext yml --include-ext env \
  --exclude-dir node_modules --exclude-dir vendor \
  --match-logic or \
  --format json --absolute-paths
```

**Flags used:** `-n`, `-e`, `--content-regex`, `--ignore-case`, `--git-scope`, `--include-ext` (repeatable), `--exclude-dir` (repeatable), `--match-logic`, `--format`, `--absolute-paths`.

### 2. Release audit over a tag range (time + depth + sort + cap + count)

Paths touched in a revision range, deleted paths included, whole-word content match, modified-time window, shallow depth, sort by mtime, cap matches, print count only.

```bash
ruby bin/treegrep \
  -e "deprecated" --word-regexp \
  --git-scope commit_range --commit-range "v0.9.0..v1.0.0" \
  --include-deleted \
  --after "2025-06-01" --before "2026-01-01" --time-field modified \
  --max-depth 3 --sort modified \
  --max-results 50 --count
```

**Flags used:** `-e`, `--word-regexp`, `--git-scope`, `--commit-range`, `--include-deleted`, `--after`, `--before`, `--time-field`, `--max-depth`, `--sort`, `--max-results`, `--count`.

### 3. Deep tree exploration (regex, invert, hidden, symlinks, YAML)

YAML files by regex name, content regex with invert (paths *without* those tokens), hidden + symlinks, warn on permission errors, exclude build-ish dirs and extensions, small per-file read cap.

```bash
ruby bin/treegrep \
  -n '\.ya?ml$' --name-regex \
  -e "password|token" --content-regex --invert-content \
  --include-hidden --follow-symlinks \
  --permission warn \
  --min-depth 1 --exclude-dir-regex '^(\.git|tmp)/' \
  --exclude-ext log --exclude-ext bak \
  --max-content-file-bytes 512K \
  --format yaml
```

**Flags used:** `-n`, `--name-regex`, `-e`, `--content-regex`, `--invert-content`, `--include-hidden`, `--follow-symlinks`, `--permission`, `--min-depth`, `--exclude-dir-regex`, `--exclude-ext` (repeatable), `--max-content-file-bytes`, `--format`.

## Command-line interface

`bin/treegrep` maps argv to the same pipeline as the library (`Treegrep::CLI` → `SearchRoot` / `SearchRun`). At least one of `--name` / `-n` or `--content` / `-e` must be non-empty after strip.

**Content scan byte cap** — When `-e` / `--content` is active, the CLI applies a **maximum bytes read per file** (default **1 GiB** if omitted). Values are parsed by `Treegrep::ByteSizeParse.parse_cap` (integers, `K`/`M`/`G`/`T` suffixes, or `0` / `unlimited` / `none` to disable). See TIED **`REQ-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX`**.

```bash
ruby bin/treegrep -e "pattern" --format json
ruby bin/treegrep -n ".rb" -e "def" ./src
ruby bin/treegrep -e "needle" --max-content-file-bytes 512M
```

**Exit codes:** **0** success, **1** usage or missing query, **2** validation or runtime error.

## Ruby library API (outline)

Full contracts, edge cases, and code samples: **[`docs/api.md`](docs/api.md)**.

| Module / file | Role | Docs |
| --- | --- | --- |
| [`SearchRoot`](lib/treegrep/search_root.rb) | Effective root, traversal, filters, Git path gates, permission handling | [Usage & traversal](docs/api.md#usage) |
| [`SearchRun`](lib/treegrep/search_run.rb) | Query validation, output mode, formatters, session summary | [Query validation](docs/api.md#search-run-query-validation-name-and-content) |
| [`SearchMatch`](lib/treegrep/search_match.rb) | Dual-query AND/OR per path | [SearchMatch](docs/api.md#dual-query-path-matching-searchmatch) |
| [`ContentTextMatch`](lib/treegrep/content_text_match.rb) | Per-file content hits | [Content matching](docs/api.md#content-text-matching) |
| [`FilenameTextMatch`](lib/treegrep/filename_text_match.rb) | Basename matching (substring / regex, case modes) | Source: `lib/treegrep/filename_text_match.rb` |
| [`CLI`](lib/treegrep/cli.rb), [`CliHelp`](lib/treegrep/cli_help.rb), [`UsageHelp`](lib/treegrep/usage_help.rb) | CLI parsing and `--help` layout | This README (CLI sections) |
| [`ByteSizeParse`](lib/treegrep/byte_size_parse.rb) | Human-readable byte caps for CLI | [Content matching](docs/api.md#content-text-matching) |
| [`Version`](lib/treegrep/version.rb) | `--version` string | — |

**Git, time, depth, exclusions, JSON/YAML:** [`docs/api.md`](docs/api.md) (see headings there).

## Running tests

From the repository root (loads every file matching `test/treegrep/*_test.rb`):

```bash
ruby -Ilib:test -e 'Dir.glob("test/treegrep/*_test.rb").sort.each { |f| load f }'
```

Run a single file:

```bash
ruby -Ilib:test test/treegrep/cli_test.rb
ruby -Ilib:test test/treegrep/search_root_test.rb
```

## Methodology (TIED, LEAP, CITDP)

This repository records **requirements** (`REQ-*`), **architecture decisions** (`ARCH-*`), and **implementation decisions** (`IMPL-*`) under [`tied/`](tied/). Inherited methodology under `tied/methodology/` is read-only in the client workflow.

**LEAP** (Logic Elevation And Propagation) keeps code, tests, and documentation aligned when behavior changes: updates propagate **up and down** the REQ → ARCH → IMPL → tests/code stack. **CITDP** structures change analysis (current vs intended, deltas, proof via tests). For a **quantified** view of how tokens, indexes, detail files, pseudocode, and tests link together — and why that enforces coherent future changes — see **[`docs/tied-methodology-traceability.md`](docs/tied-methodology-traceability.md)**.

## Project layout

- [`docs/real-world-uses.md`](docs/real-world-uses.md) — scenario-oriented CLI examples
- [`docs/api.md`](docs/api.md) — Ruby API reference (moved from the former README body)
- [`docs/tied-methodology-traceability.md`](docs/tied-methodology-traceability.md) — LEAP + TIED + CITDP traceability for experts
- `bin/treegrep` — `exit Treegrep::CLI.run(ARGV)`; `--help` / `-h` → `Treegrep::CLI.help_text`; `-V` / `--version` → `Treegrep::Version.version_line`
- `lib/treegrep/cli.rb` — `Treegrep::CLI.run`, `parse_argv`, `help_text`
- `lib/treegrep/cli_help.rb` — `Treegrep::CliHelp` grouped `--help` rows
- `lib/treegrep/usage_help.rb` — concise usage blurb at top of `--help`
- `lib/treegrep/byte_size_parse.rb` — `ByteSizeParse.parse_cap` for `--max-content-file-bytes`
- `lib/treegrep/version.rb` — version metadata
- `lib/treegrep/search_root.rb` — `SearchRoot`
- `lib/treegrep/search_run.rb` — `SearchRun`
- `lib/treegrep/search_match.rb` — `SearchMatch`
- `lib/treegrep/filename_text_match.rb` — `FilenameTextMatch`
- `lib/treegrep/content_text_match.rb` — `ContentTextMatch`
- `test/treegrep/` — Minitest unit and composition tests
- `scripts/sync_tied_indexes_s13.rb` — align TIED YAML indexes with detail files after bulk edits
