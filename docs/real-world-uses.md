# Real-world uses for treegrep

treegrep combines a resolved search root, directory traversal with filters (depth, extensions, hidden files, symlinks, time bounds, directory exclusions), file-name and/or content matching, optional **Git path scopes** (tracked, staged, commit snapshots, ranges, and more), and plain-text or structured output. It is a single tool for “find candidates, then match names and/or lines” without shell-piping `find`, `git`, and `grep` yourself—while staying aligned with the same behavior as the Ruby library ([`SearchRoot`](../lib/treegrep/search_root.rb), [`SearchRun`](../lib/treegrep/search_run.rb), [`SearchMatch`](../lib/treegrep/search_match.rb)).

Examples below assume you run from the **treegrep repository root** using:

```bash
ruby bin/treegrep [options] ...
```

If `treegrep` is installed as an executable on your `PATH`, substitute `treegrep` for `ruby bin/treegrep`.

For exact coercion rules (time strings, Git edge cases, permission behavior, commit snapshot content), see the [API reference](api.md). For the CLI overview and full `--help` snapshot, see the [README](../README.md).

---

## Everyday search: skip dependency trees

**Goal:** Search for a string in your source tree but avoid scanning `node_modules`, `vendor/bundle`, or other heavy directories.

**Capability:** `--exclude-dir` (basename match; repeatable), `--exclude-dir-relative`, `--exclude-dir-regex` (regexp against the directory’s path relative to the search root).

```bash
ruby bin/treegrep -e "fetchUser" --exclude-dir node_modules --exclude-dir vendor .
```

```bash
ruby bin/treegrep -e "TODO" --exclude-dir-regex '^(\.git|dist|build)/' .
```

See [API: Directory exclusion during traversal](api.md#directory-exclusion-during-traversal).

---

## Language-focused search

**Goal:** Only consider certain file types (for example Ruby and Markdown).

**Capability:** `--include-ext` (repeatable). Pair with `-e` for content, or `-n` for name-only listing.

```bash
ruby bin/treegrep -e "deprecated" --include-ext rb --include-ext md
```

See [API: Extension include/exclude during traversal](api.md#extension-includeexclude-during-traversal).

---

## Filename-only: find files by name

**Goal:** List paths whose **basename** matches a substring or pattern, without reading file contents.

**Capability:** `-n` / `--name`; `--name-regex` for Ruby regexp sources; `-i` for case-insensitivity (non-regex mode).

```bash
ruby bin/treegrep -n "_spec.rb"
```

```bash
ruby bin/treegrep -n '\Aapplication_.*\.rb\z' --name-regex
```

See [API: Dual-query path matching](api.md#dual-query-path-matching-searchmatch) (name-only is supported when content query is empty).

---

## Git-aware review: staged, unstaged, or both

**Goal:** Restrict matches to what Git considers relevant for a review or a pre-commit check.

**Capability:** `--git-scope` with `staged` (index vs HEAD), `modified_unstaged` (worktree vs index), or `staged_and_modified` (union of staged paths and unstaged tracked edits). The repository must contain the search root.

```bash
ruby bin/treegrep -e "password" --git-scope staged
```

```bash
ruby bin/treegrep -e "FIXME" --git-scope modified_unstaged
```

```bash
ruby bin/treegrep -n ".rb" -e "binding.pry" --git-scope staged_and_modified --match-logic or
```

See [API: Git subprocesses during path-scoped search](api.md#git-subprocesses-during-path-scoped-search) and the concise bullets on each scope.

---

## Untracked files

**Goal:** Search only files Git does not yet track (useful for local experiments or generated artifacts before `git add`).

**Capability:** `--git-scope untracked`.

```bash
ruby bin/treegrep -e "localhost" --git-scope untracked
```

---

## Release audit: what changed between revisions

**Goal:** Enumerate paths touched in a tag range or branch range, then match names or content on those paths (subject to working-tree content rules unless using snapshot modes—see [API](api.md#history-content-source-history_content_source-for-commit-based-git-runs)).

**Capability:** `--git-scope commit_range` with `--commit-range`; optional `--include-deleted` for paths removed in that range; `--no-include-renamed` to omit rename/copy sources when you want a simpler path set.

```bash
ruby bin/treegrep -e "LICENSE" --git-scope commit_range --commit-range 'v1.0.0..HEAD' --include-deleted
```

See [API: Git scopes for `commit_range`](api.md#git-subprocesses-during-path-scoped-search) and [History content source](api.md#history-content-source-history_content_source-for-commit-based-git-runs).

---

## Point-in-time tree: a specific commit

**Goal:** Match against the **set of paths** present in a given commit; optionally read **content from the commit blob** instead of the working tree.

**Capability:** `--git-scope specific_commit` with `--commit-ref`. For content matching, compare:

- Default / `working_tree_only`: read files on disk when they exist as regular files (paths only in the commit may yield empty content hits—see [API](api.md#history-content-source-history_content_source-for-commit-based-git-runs)).
- `commit_snapshot`: read file bytes via Git for that revision (`--history-content-source commit_snapshot`). Supported for **`specific_commit` only** (not for `commit_range`).

```bash
ruby bin/treegrep -e "old_api" --git-scope specific_commit --commit-ref abc1234
```

```bash
ruby bin/treegrep -e "old_api" --git-scope specific_commit --commit-ref abc1234 \
  --history-content-source commit_snapshot
```

See [API: History content source](api.md#history-content-source-history_content_source-for-commit-based-git-runs).

---

## Recency: files touched in a time window

**Goal:** Combine content search with “only files modified (or created) between these bounds.”

**Capability:** `--after`, `--before`, and `--time-field` (`modified` or `created`). Date-only strings and coercion rules are documented in the [API reference](api.md#time-bounds-and-permission-behavior-during-traversal).

```bash
ruby bin/treegrep -e "migrations" --after "2025-01-01" --before "2026-01-01" --time-field modified
```

See [API: Time bounds and permission behavior during traversal](api.md#time-bounds-and-permission-behavior-during-traversal).

---

## Layout: depth bounds

**Goal:** Search only immediate children of the root, or skip shallow clutter.

**Capability:** `--max-depth`, `--min-depth` (non-negative integers; see [API](api.md#depth-bounds-min_depth--max_depth) for invalid combinations).

```bash
ruby bin/treegrep -e "config" --max-depth 0 .
```

```bash
ruby bin/treegrep -n ".json" --min-depth 2
```

See [API: Depth bounds](api.md#depth-bounds-min_depth--max_depth).

---

## Automation: JSON or YAML for scripts

**Goal:** Consume results in another tool (CI, editors, dashboards).

**Capability:** `--format json` or `yaml`; `--absolute-paths` for stable path strings.

```bash
ruby bin/treegrep -e "deprecated" --format json --absolute-paths | jq '.matches[] | .path'
```

See [API: Structured JSON and YAML search output](api.md#structured-json-and-yaml-search-output).

---

## Cardinality: counts and early stop

**Goal:** Gate a build (“no more than N matches”) or print only how many files match.

**Capability:** `--count` (text mode: match count line only); `--max-results` (stop after N matching paths).

```bash
ruby bin/treegrep -e "XXX" --count
```

```bash
ruby bin/treegrep -e "debugger" --max-results 20
```

See [API: Count-only cardinality and plain-text summary](api.md#count-only-cardinality-and-plain-text-summary) (covers `--count`, `--max-results`, and related behavior).

---

## Match semantics: AND/OR, case, regex, whole words

**Goal:** Combine name and content queries; control case and pattern style.

**Capability:** `--match-logic and|or` (when both `-n` and `-e` are non-empty); `-i` / `--ignore-case`; `--content-regex` / `--name-regex`; `--word-regexp` (whole-word, non-regex content only).

```bash
ruby bin/treegrep -n ".ts" -e "React" --match-logic or -i
```

```bash
ruby bin/treegrep -e '\bTODO\b' --content-regex
```

```bash
ruby bin/treegrep -e "class" --word-regexp
```

---

## Inverted matches (use with care)

**Goal:** Find files whose basename or content does **not** match a pattern (for example “no `console.log` in production bundles” for candidate files you already narrowed).

**Capability:** `--invert-name`, `--invert-content`.

Inverted content matching reports paths where the pattern is absent under treegrep’s rules—it does not prove semantic absence across all possible encodings or binary payloads. Combine with extension filters and size limits as appropriate.

```bash
ruby bin/treegrep -e "console.log" --invert-content --include-ext js --max-content-file-bytes 1048576
```

---

## Difficult trees: permissions, symlinks, hidden paths

**Goal:** Keep walking when some entries are unreadable; follow symlinks when intentional; include dot-directories when needed.

**Capability:** `--permission fail|warn|silent`; `--follow-symlinks`; `--include-hidden`.

```bash
ruby bin/treegrep -e "secret" --permission warn
```

```bash
ruby bin/treegrep -n ".env" --include-hidden
```

```bash
ruby bin/treegrep -e "link_target" --follow-symlinks
```

See [API: Hidden paths](api.md#hidden-paths-dotfiles-and-dot-directories), [Symbolic links](api.md#symbolic-links-follow_symlinks), and time/permission sections for interaction with metadata reads.

---

## Exit codes, help, and full reference

- **0** — success  
- **1** — usage (for example missing query, bad options)  
- **2** — validation or runtime error  

```bash
ruby bin/treegrep --help
```

For **CLI flags** and the full `--help` text, see the [README](../README.md). For **library contracts**, traversal rules, and structured output, see the [API reference](api.md).
