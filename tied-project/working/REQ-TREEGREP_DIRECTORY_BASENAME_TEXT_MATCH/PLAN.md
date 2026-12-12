# PLAN — Directory basename search (`-d` / `--dir`)

**REQ token:** `REQ-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH`  
**plan_phase:** `post-build`  
**Refined:** 2025-12-11 (`@refine-plan`)

## Changelog

| Date | prompt_type | Summary |
| --- | --- | --- |
| 2025-12-11 | add-feature | Initial plan from sponsor: `-d`/`--dir`, dir-only mode, CI literal basename match, full path listing. |
| 2025-12-11 | refine-plan | Token graph, acceptance examples, CLI allow/deny matrix, traversal ordering, JSON `kind`, risks, test-strategy + draft CITDP on disk. |
| 2025-12-11 | build-plan | Shipped `-d`/`--dir` dir-only mode, library + CLI + tests; TIED tokens via tied-cli. |

## Sponsor intent (resolved)

| Topic | Decision |
| --- | --- |
| Flags | `-d STRING` / `--dir STRING` |
| Match | Partial **literal** substring on each visited directory’s **`File.basename`**; **always case-insensitive** (not governed by `-i`) |
| Output | One **directory path** per hit (relative or `--absolute-paths`, same as filename-only listing) |
| Composition | **Dir-only:** `-d` must not be combined with `-n` or `-e` in one invocation |
| Separate calls | File runs (`-n`/`-e`) and directory runs (`-d`) reuse shared traversal/exclude/root/hidden/symlink plumbing |

## Plan spine

### Do next

**`@build-plan`** on this working folder. Do not implement product code in plan phase.

### Adjuncts

| Adjunct | Disposition |
| --- | --- |
| JEV plan-skills | Skipped — single-slice CLI + library feature |
| Plan process tools | Skipped — no external orchestration |
| CSR four-phase (refine) | Applied at CITDP author step during build (`change-definition`, impact modules) |
| Assume-and-document | Applied — see **Documented defaults** below |

### Adversarial inquiry

- **depth_tier:** `minimal`
- **gate_policy:** `advisory`
- Integrated activation not required for v1.

## Architecture fit (dirs vs files on different calls)

`search_find_each` yields directories and files; today `traverse_for_search` only invokes the match callback for **`File.file?`** paths. Directory search adds a **post-prune directory branch** that yields matching directory paths without changing file matching.

```mermaid
flowchart TB
  subgraph shared [Shared per invocation]
    Root[SearchRoot.effective_search_root]
    Walk[search_find_each]
    Prune[exclude_dir hidden symlink prune]
  end
  subgraph fileRun [File run -n and/or -e]
    FileBranch[file branch]
    SearchMatch[SearchMatch.path_matches_search_run]
  end
  subgraph dirRun [Dir run -d only]
    DirBranch[directory branch after prune]
    DirMatch[DirectoryBasenameTextMatch.keep_path]
  end
  Root --> Walk --> Prune
  Prune --> FileBranch --> SearchMatch
  Prune --> DirBranch --> DirMatch
```

**Reuse on `-d` runs:** search root, `--exclude-dir*`, `--include-hidden`, `--follow-symlinks`, permission behavior on directory listing, `--max-results`, `--count`, `--sort`, `--absolute-paths`, text/json/yaml listing collectors (directory-only variant).

**Not used on `-d` v1:** `SearchMatch`, content scan, extension gates, git scope filters, file depth/time gates — CLI **usage error** if those flags are set with `-d`.

## Semantic token graph (planned)

| Layer | Token | Role |
| --- | --- | --- |
| REQ | `REQ-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH` | Match + enumerate directory paths by basename substring (CI literal) |
| REQ | `REQ-TREEGREP_DIRECTORY_ONLY_QUERY_TEXT_MATCH` | Valid run: active directory query only; mutual exclusion with name/content queries |
| ARCH | `ARCH-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH` | Separate match module; directory branch in traverse; mirror filename-only output |
| ARCH | `ARCH-TREEGREP_DIRECTORY_ONLY_QUERY_TEXT_MATCH` | Query-mode validation before walk |
| IMPL | `IMPL-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH` | `DirectoryBasenameTextMatch` + traverse yield |
| IMPL | `IMPL-TREEGREP_DIRECTORY_ONLY_QUERY_TEXT_MATCH` | `SearchRun` validation + CLI routing |
| IMPL (touch) | `IMPL-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH` | Optional `directory_query` + activity in summary |
| IMPL (touch) | `IMPL-TREEGREP_JSON_OUTPUT_TEXT_MATCH` / `IMPL-TREEGREP_YAML_OUTPUT_TEXT_MATCH` | `kind: directory` records; YAML `applied_filters.directory_query` |
| IMPL (touch) | `IMPL-TREEGREP_CLI` / `IMPL-TREEGREP_DECORATED_HELP_DISPLAY` | Flags, guards, help |

**Related (no semantic change to AND/OR):** update `related_to` on `REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH` to point at `REQ-TREEGREP_DIRECTORY_ONLY_QUERY_TEXT_MATCH`.

## REQ acceptance (draft)

### Example 1 — basename substring, case insensitive

- **Given:** `project/FooBar/` and `project/food/` under root `project/`
- **When:** directory query `foo` (dir-only run)
- **Then:** both directories are listed; no files appear

### Example 2 — exclude-dir interaction

- **Given:** `project/tmp/cache/` where `tmp` is basename-matched by query `tmp`
- **When:** `--exclude-dir tmp` and directory query `tmp`
- **Then:** `tmp` is pruned during traversal and **must not** appear in results (match only after exclude gates; excluded subtrees are not listed)

### Example 3 — hidden directories

- **Given:** `project/.hidden/` when `include_hidden` is false
- **Then:** `.hidden` is not listed even if basename matches query

### Example 4 — CLI mutual exclusion

- **When:** `treegrep -d foo -n bar`
- **Then:** usage exit; no traversal

### Boundary conditions

- Directory query active iff non-empty after strip (same strip rule as name/content).
- Only **directories** (`File.directory?`) are candidates; files never appear in `-d` results.
- Matching uses **basename only** (not full relative path segments).
- Search root directory is eligible if its basename matches (walk visits root first).
- `-i` has no effect on `-d` semantics (document in help).

## CLI compatibility matrix (v1)

| Allowed with `-d` | Forbidden with `-d` (usage error) |
| --- | --- |
| `PATH`, `--root` | `-n`, `--name`, `--name-regex`, `--invert-name` |
| `--exclude-dir*`, `--include-hidden`, `--follow-symlinks` | `-e`, `--content`, `--content-regex`, `--invert-content`, `--word-regexp`, `--content-include-binary`, `--max-content-file-bytes` |
| `--format`, `--absolute-paths`, `--sort`, `--text-style`, `--count`, `--max-results` | `--match-logic` |
| `--permission`, `--no-header`, `--no-color` | `--include-ext`, `--exclude-ext` |
| | `--git-scope`, `--commit-ref`, `--commit-range`, `--include-deleted`, `--no-include-renamed`, `--history-content-source` |
| | `--after`, `--before`, `--time-field`, `--min-depth`, `--max-depth` |

## Documented defaults

| decision | default_chosen | rationale | alternate_path | psi_label | reversibility |
| --- | --- | --- | --- | --- | --- |
| Query composition | `-d` exclusive with `-n`/`-e` | Sponsor choice | Combined queries + `match_logic` | reversible | reversible |
| Case for `-d` | Always CI literal | Sponsor spec | `--dir-case-sensitive` | reversible | reversible |
| Incompatible flags | CLI usage error | Avoid silent no-ops | Warn-only ignore | reversible | reversible |
| Depth/time with `-d` | Out of scope v1; error if set | File-oriented gates today | Directory depth/time REQ | reversible | reversible |
| JSON/YAML `kind` | `"directory"` | Distinct from `"filename"` | Single kind `"path"` | reversible | reversible |
| Delegate match logic | Call `FilenameTextMatch.keep_path?` with `case_sensitive: false`, `regex: false` | DRY + UTF-8 basename handling | Duplicate in new module | reversible | reversible |
| Search root self-match | Include if basename matches | Consistent with walk order | Always exclude root | reversible | reversible |

## Implementation sketch (@build-plan)

1. **`lib/treegrep/directory_basename_text_match.rb`** — `keep_path?` requires directory; delegate basename CI literal to `FilenameTextMatch`.
2. **`SearchRun`** — `directory_query_active?`, `validate_directory_only_search_run_queries!`, collectors parallel to `collect_filename_only_*`.
3. **`SearchRoot`** — `each_matching_directory_path_after_validating_queries` / `count_matching_directories_*`: on `File.directory?(path)` after prune checks, test and yield; share `max_results`.
4. **`Cli` / `CliHelp`** — parse `-d`/`--dir`; `run_directory_search`; incompatible-flag guard; help text + README snapshot.
5. **Session summary** — `directory_query` when active.
6. **Tests** — see [`test-strategy.md`](test-strategy.md).

## Working artifacts

| Path | Purpose |
| --- | --- |
| [`PLAN.md`](PLAN.md) | This file |
| [`test-strategy.md`](test-strategy.md) | RED test design |
| [`CITDP-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH.yaml`](CITDP-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH.yaml) | Draft CITDP (pre-implementation) |
| [`REQ-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH_tracker.yaml`](REQ-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH_tracker.yaml) | Agent checklist tracker |
| [`evidence/session-handoff.md`](evidence/session-handoff.md) | Handoff + plan execution steps |

## Gate note

Advisory `tied_checklist_gate_validate` at `pre_implementation` may return `allowed: false` until TIED REQ/ARCH/IMPL exist — expected before `@build-plan` RED phase.