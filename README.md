# treegrep

Ruby library for resolving a search root (current working directory by default or an explicit path), attaching it to a run summary, traversing regular files under that root, and matching file names and/or file contents. Beyond basename and line scanning, the run pipeline supports optional **depth** bounds, **hidden** files, **extension** include/exclude lists, **directory exclude** rules, **modified/created time** windows, **symlink** following, **Git path scopes** (tracked, untracked, staged, modified unstaged, staged-and-modified — union of staged + unstaged tracked edits — specific commit, commit range, and related combinations), **permission** behavior when entries are unreadable, **invert** and **whole-word** options for name/content matchers, **max_results** and **count_only** modes, **sorted** match ordering (path or file times), **text / JSON / YAML** session output (including optional absolute paths and session summary fields), and **history/snapshot** hooks used by the structured output paths. Behavior is driven by the project’s TIED requirements (`REQ-TREEGREP_*`).

## Requirements

- Ruby 3.x (stdlib only; no gems required for the current module)
- Optional: [`Gemfile`](Gemfile) / [`Gemfile.lock`](Gemfile.lock) pin a Ruby version for local tooling; they do not add runtime gem dependencies.

## Project layout

- `docs/real-world-uses.md` — scenario-oriented CLI examples (Git scopes, filters, JSON output); complements the reference sections below
- `bin/treegrep` — CLI entry: `exit Treegrep::CLI.run(ARGV)` (`--help` / `-h` print `Treegrep::CLI.help_text`, which embeds `UsageHelp.concise_usage_text` plus a flag reference)
- `lib/treegrep/cli.rb` — `Treegrep::CLI.run`, `Treegrep::CLI.help_text` — stdlib `OptionParser` mapping to `SearchRoot` / `SearchRun`
- `lib/treegrep/usage_help.rb` — `Treegrep::UsageHelp.concise_usage_text` and `Treegrep::UsageHelp.help_requested?(argv)` (embedded in CLI help and tests)
- `lib/treegrep/search_root.rb` — `Treegrep::SearchRoot` — effective root resolution, depth-first file traversal (custom walker with optional symlink follow and cycle guard), filters above, Git-scoped path gates, permission handling, and composition helpers that validate queries before traverse
- `lib/treegrep/search_run.rb` — `Treegrep::SearchRun` — run-level validation (at least one active name or content query unless using APIs that intentionally allow both empty), option validation for output mode, sort order, Git parameters, permissions, max results, and formatters for text/JSON/YAML output and session summaries
- `lib/treegrep/search_match.rb` — `Treegrep::SearchMatch` — per-path decision when combining file-name and content queries: `path_matches_search_run?` with `match_logic: :and` (intersection) or `:or` (union, with a file-name short-circuit before content reads); `SUPPORTED_MATCH_LOGICS` / `supported_match_logics`; public singletons `content_hits_for_search_run_path` (raw content hits for a path, same transport as the run-level content branch) and `content_path_passes_content_gate?` (boolean gate on those hits, including `invert_match` and `nil` suppressed-scan semantics); raises `UnsupportedMatchLogicError` for other symbols when both queries are active, and `ArgumentError` if both queries are inactive (call `validate_search_run_queries!` before traversing)
- `lib/treegrep/filename_text_match.rb` — `Treegrep::FilenameTextMatch` (basename filter: `case_sensitive`, `smart_case`, `regex`, optional `regexp:`; `filename_regexp!` to compile once; `InvalidFilenameRegexError` when the pattern is invalid)
- `lib/treegrep/content_text_match.rb` — `Treegrep::ContentTextMatch` (`content_filter_active?`, `matches_in_file` with `case_sensitive`, `smart_case`, optional `max_content_file_bytes`, regex and binary-skip behavior, invert and whole-word options where implemented)
- `test/treegrep/` — Minitest unit and composition tests (search root, filename filter, content scan, pipelines, Git scopes, output modes, and related REQ-scoped tests)
- `scripts/sync_tied_indexes_s13.rb` — maintainer helper to align TIED YAML indexes with on-disk REQ/ARCH/IMPL detail files (run from repo root after bulk detail changes)

## Usage

```ruby
require "treegrep/search_root"

# Default root: nil, "", or whitespace-only `user_root_path` uses the canonical
# absolute path of `process_cwd` (typically `File.realpath(Dir.pwd)`).
root = Treegrep::SearchRoot.effective_search_root("", Dir.pwd)

summary = {}
Treegrep::SearchRoot.attach_summary_search_root(summary, root)
# summary["effective_search_root"] => absolute path string

paths = []
Treegrep::SearchRoot.traverse_for_search(root) { |p| paths << p if p.end_with?(".rb") }
```

### Search run query validation (name and content)

File-name and content matchers treat an empty or whitespace-only query as “no filter” inside their own APIs. For a **search run**, at least one of the two queries must be active (non-empty after strip): otherwise the library can refuse to traverse, so an accidental “list every file” pass does not succeed quietly.

- **`Treegrep::SearchRun.name_query_active?(filename_query)`** — true when the file-name query string is non-empty after strip.
- **`Treegrep::SearchRun.content_query_active?(content_query)`** — same predicate as `ContentTextMatch.content_filter_active?` (delegates to it).
- **`Treegrep::SearchRun.validate_search_run_queries!(filename_query, content_query)`** — raises **`Treegrep::SearchRun::EmptySearchQueriesError`** if both queries are inactive; no-op when at least one is active.
- **`Treegrep::SearchRoot.traverse_for_search_after_validating_queries(effective_root, filename_query, content_query, &block)`** — calls `validate_search_run_queries!` then `traverse_for_search`. **`traverse_for_search` alone** does not perform this check; use the validated helper (or call `validate_search_run_queries!` yourself) when you want that contract.
- **Keyword forwarding** — after validation, `traverse_for_search_after_validating_queries` passes through the same optional traversal keywords as `traverse_for_search` (for example `after_time`, `before_time`, `time_field`, `permission_behavior`, `unreadable_skipped`, directory excludes, depth, **`include_extensions`** / **`exclude_extensions`**, hidden files, symlink following, and Git scope kwargs) without remapping. Composition tests assert `after_time`, `before_time`, `time_field`, `permission_behavior`, **`include_extensions`**, **`exclude_extensions`**, and `unreadable_skipped` are forwarded unchanged. For **`each_matching_path_after_validating_queries`** (and **`count_matching_paths_after_validating_queries`**), composition tests assert **`SearchRun.match_transport_for_each_matching_path`** receives the caller’s permission kwargs **and** Git kwargs (**`git_scope`**, **`commit_ref`**, **`commit_range`**, **`history_content_source`**) and forwards the normalized **`permission_behavior`** and **`unreadable_skipped`** reference into **`traverse_for_search`** (empty array allocated only for **`:warn_and_continue`** when the caller passed `nil`; **`:silent_skip`** keeps `unreadable_skipped` **`nil`** through that binding). A separate composition test asserts **`history_content_source` / `commit_snapshot_ref`** from **`match_transport_for_each_matching_path`** reach **`path_matches_search_run?`** for snapshot-style runs (see **History content source** below).

### History content source (`history_content_source`) for commit-based Git runs

When the normalized Git scope is **`:specific_commit`** or **`:commit_range`**, the validated each-matching pipeline resolves how content matching reads bytes:

- **`Treegrep::SearchRun.validate_history_content_source!(history_content_source, git_scope:)`** — class method; raises **`Treegrep::SearchRun::InvalidSearchRunOptionError`** or **`UnsupportedSearchRunOptionError`** on invalid combinations (see below).
- **`nil`** or **`:working_tree_only`** — content hits use the **working tree** file when it exists as a regular file; paths that only exist in the commit set but not on disk yield empty content hits for that mode (same rules as **`path_matches_search_run?`** / **`content_hits_for_search_run_path`**).
- **`:commit_snapshot`** with **`git_scope: :specific_commit`** — content can be read from the **blob at `commit_ref`** (via **`git cat-file`**-style I/O in **`SearchRoot`**), using **`commit_ref`** as the snapshot anchor.
- **`:commit_snapshot`** with **`git_scope: :commit_range`** — **`Treegrep::SearchRun::UnsupportedSearchRunOptionError`** (message references both keywords).
- **`:commit_snapshot`** with any other normalized **`git_scope`** (for example **`:tracked`**, **`nil`**) — **`InvalidSearchRunOptionError`** (message expects **`:specific_commit`** for snapshot content).
- Any other **`history_content_source`** symbol — **`InvalidSearchRunOptionError`**.

**`Treegrep::SearchRoot.each_matching_path_after_validating_queries`** and **`count_matching_paths_after_validating_queries`** accept **`history_content_source:`**; internally they call **`SearchRun.match_transport_for_each_matching_path`**, then pass the resolved mode and **`commit_snapshot_ref`** into **`SearchMatch.path_matches_search_run?`** for each candidate path. See TIED **`REQ-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH`**, **`REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH`**, **`REQ-TREEGREP_GIT_COMMIT_RANGE_COMMIT_SNAPSHOT_UNSUPPORTED_TEXT_MATCH`**, and related **`ARCH-*` / `IMPL-*`** under **`tied/`**.

### Git subprocesses during path-scoped search

When **`git_scope`** (and optional **`commit_ref`** / **`commit_range`**) narrow eligibility, **`Treegrep::SearchRoot.traverse_for_search`** validates those kwargs through **`Treegrep::SearchRun.validate_git_scope!`** **before** any directory walk (the same ordering applies on **`traverse_for_search_after_validating_queries`** after run-level query validation). Composition tests assert that delegation and that validated traverse forwards the Git kwargs unchanged.

All Git subprocess calls from **`SearchRoot`** use **`Open3.capture3`** with an environment that sets **`GIT_TERMINAL_PROMPT`** to **`"0"`**, so **`git`** does not block on interactive credential prompts during library-driven searches (for example **`rev-parse`**, **`ls-files`**, **`diff`** / **`diff --cached`**, **`diff-tree`**, **`cat-file`**). **`git_scope: :staged_and_modified`** narrows the walk to the **set union** of paths with staged changes (index vs HEAD) and paths with unstaged tracked changes (working tree vs index): the implementation reuses the same name-only diff lists as **`:staged`** and **`:modified_unstaged`**, merges them into one **`Set`**, and applies a single membership gate so a path that appears in both lists is still yielded at most once; untracked paths are not eligible. See TIED **`REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH`**, **`REQ-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH`**, **`REQ-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH`**, **`REQ-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH`**, **`REQ-TREEGREP_GIT_STAGED_AND_MODIFIED_SCOPE_TEXT_MATCH`**, **`REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH`**, **`REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH`**, and related **`ARCH-*` / `IMPL-*`** under **`tied/`**.

**`git_scope: :specific_commit`** — requires a non-empty **`commit_ref`** after strip (otherwise **`Treegrep::SearchRun::MissingGitCommitRefError`**). Eligibility is the set of repo-relative paths reported for that commit (**`rev-parse`** verify, then **`git diff-tree --name-status`** with rename detection). Optional **`include_deleted`** and **`include_renamed`** adjust how deleted paths and rename/copy lines enter the set (same helpers as other commit-based scopes). Invalid or missing refs can raise **`Treegrep::SearchRun::InvalidGitCommitRefError`**. Composition tests assert **`traverse_for_search`** forwards **`git_scope`**, **`commit_ref`**, and **`commit_range`** into **`SearchRun.validate_git_scope!`** for **`:specific_commit`** (including a recorded **`commit_ref`**), before any walk. See TIED **`REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH`** and related **`ARCH-*` / `IMPL-*`**.

**`git_scope: :commit_range`** — requires a non-empty **`commit_range`** string after strip (otherwise **`Treegrep::SearchRun::MissingGitCommitRangeError`** or validation errors from **`SearchRun.validate_git_scope!`**). Eligibility is the **union** of repo-relative paths that appear in **`git log`** name-status output for that range at the repository toplevel (**`git log --pretty=format: --name-status`**, with the stripped range as the rev-list argument). Optional **`include_deleted`** and **`include_renamed`** use the same name-status aggregation helpers as other commit-based scopes. If the **stripped** range begins with **`-`** (for example **`-3..HEAD`**), the implementation inserts **`--`** before the range token so **`git`** does not treat it as an option; surrounding whitespace is stripped **before** that test. A failed or invalid range can raise **`Treegrep::SearchRun::InvalidGitCommitRangeError`**. Composition tests assert **`traverse_for_search`** forwards **`git_scope: :commit_range`** and **`commit_range`** into **`SearchRun.validate_git_scope!`**, and that the internal range loader receives the **stripped** string. See TIED **`REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH`** and related **`ARCH-*` / `IMPL-*`**.

### Time bounds and permission behavior during traversal

`traverse_for_search` begins by normalizing options through `Treegrep::SearchRun` (for example `validate_permission_behavior!`, Git scope validators when applicable) before any directory walk.

- **`after_time` / `before_time`** with **`time_field: :modified`** or **`:created`** restrict yielded files to a closed time window (see TIED `REQ-TREEGREP_MODIFIED_TIME_*` / `REQ-TREEGREP_CREATED_TIME_BOUNDS` and date-only coercion rules).
- **Modified-time closed range** — when **both** **`after_time`** and **`before_time`** are set and **`time_field` is `:modified`**, the walk runs only if the **coerced lower** instant (from the lower bound) is **≤** the **coerced upper** instant. If the coerced lower is **after** the coerced upper (for example conflicting **date-only** strings after coercion), the library raises **`Treegrep::SearchRoot::InvalidModifiedTimeRangeError`** **before** file enumeration begins; the message includes the coerced lower and upper values for diagnostics. This check runs on both **`traverse_for_search`** and **`traverse_for_search_after_validating_queries`** (after run-level query validation in the latter).
- **`time_field: :created`** — before the walk, the library may write a short-lived probe file under the search root and read **`File.birthtime`** to detect unsupported creation-time APIs; per-file eligibility uses **`File.birthtime`** as well. Unsupported combinations map to **`Treegrep::SearchRoot::CreatedTimeUnavailableError`** (with “unavailable” wording). If the probe step fails with that error, best-effort removal of the probe file does **not** replace it with an unrelated **`Errno`** from cleanup; after a **successful** probe read, **`File.unlink`** errors on removal still propagate. Probe **`File.write`** failures propagate as usual I/O errors.
- **Modified-time upper (`before_time` + `time_field: :modified`)** — files whose **`File.mtime`** is **strictly after** the coerced upper instant are skipped; files **equal to** the upper bound are still eligible (closed upper). Date-only values use the same upper-bound coercion rules as other time APIs (`REQ-TREEGREP_DATE_ONLY_TIME_BOUND`).
- **`before_time` without `time_field: :modified`** does **not** apply the modified-time upper filter (for example omitting `time_field` or using another field such as `:access` leaves the mtime upper gate inactive). Symmetrically, **`after_time`** applies a modified-time **lower** gate only when **`time_field` is `:modified`**.
- **Git commit scopes (`:specific_commit` / `:commit_range`)** — after the main directory walk, the library may yield **supplemental** absolute paths for repo-relative names in the commit set that are **not** regular files on disk (for example **deleted** paths when **`include_deleted:`** is true). Those supplemental yields share depth, extension, hidden, and symlink gates with walked files. **When any time bound is active** for the walk (after the same `after_time` / `before_time` / `time_field` normalization as the main file time gates), **no** supplemental yields are emitted: there is no working-tree timestamp to compare for a missing path. Composition tests assert the normalized lower/upper bounds are forwarded into the supplemental pass. See TIED **`REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH`** and related **`ARCH-*` / `IMPL-*`** under **`tied/`**.
- **`permission_behavior`** — **`:fail_fast`** (default), **`:fail`** (alias for **`:fail_fast`** after `SearchRun` normalization), **`:warn_and_continue`**, or **`:silent_skip`**. If reading file metadata for time filtering hits **`Errno::EACCES`** / **`Errno::EPERM`**, **`:warn_and_continue`** and **`:silent_skip`** skip that path; **`:fail_fast`** / **`:fail`** **re-raise** so the walk stops. With **`:warn_and_continue`**, append the path to **`unreadable_skipped`** when you pass a mutable array for that keyword (same symbol names as elsewhere in the run pipeline). With **`:silent_skip`**, the path is still skipped for the walk, but **nothing is appended** to **`unreadable_skipped`** for that failure (even if you pass an array).
- **Unreadable directories vs strict file callbacks** — errno handling for **`Dir.children`** (cannot list a directory’s entries) is limited to the listing step so it does not swallow exceptions raised **inside** the per-file path (for example strict fail on unreadable **`File.mtime`** when a modified-time gate is active). Soft listing behavior still skips unreadable directories without aborting the whole tree when the internal listing path uses “ignore and continue.”

Example (name-only run: empty content query is allowed; content filter methods should still be skipped when inactive):

```ruby
require "treegrep/search_root"

root = Treegrep::SearchRoot.effective_search_root("", Dir.pwd)
filename_query = ".rb"
content_query = "" # inactive — name-only mode

paths = []
Treegrep::SearchRoot.traverse_for_search_after_validating_queries(
  root, filename_query, content_query
) { |p| paths << p }
```

If both `filename_query` and `content_query` are empty or whitespace-only, `traverse_for_search_after_validating_queries` raises `EmptySearchQueriesError` before any file enumeration.

### Count-only cardinality and plain-text summary

When you need **how many** paths would match under the same validated pipeline as **`each_matching_path_after_validating_queries`** (without collecting paths into an array), use:

- **`Treegrep::SearchRoot.count_matching_paths_after_validating_queries(effective_root, filename_query, content_query, **kwargs)`** — returns a non-negative **`Integer`**. It delegates to **`each_matching_path_after_validating_queries`** with the **same** keyword arguments (including **`max_results`**, **`permission_behavior`**, traversal filters, Git scope kwargs, and matcher option maps), so the count respects the same early-stop and match gates as a listing run.

For **plain-text, count-only** lines (no paths, no content hit lines), format the integer for display with:

- **`Treegrep::SearchRun.format_text_search_output(count_only:, match_count:, listing_lines: nil)`**
  - When **`count_only:`** is **true**, the result is a **single** line: **`"0 matches"`**, **`"1 match"`**, or **`"N matches"`** for other **`N`** (English singular/plural). **`listing_lines`** is **ignored** in this branch.
  - When **`count_only:`** is **false**, the result is **`Array(listing_lines).join("\n")`** (typical path-per-line or `path:line:text` listings from your collector).

Composition tests assert **`max_results`** and **`permission_behavior`** are forwarded from **`count_matching_paths_after_validating_queries`** into **`each_matching_path_after_validating_queries`**. See TIED **`REQ-TREEGREP_COUNT_ONLY_TEXT_MATCH`**, **`REQ-TREEGREP_MAX_RESULTS_TEXT_MATCH`**, and related **`ARCH-*` / `IMPL-*`** under `tied/`.

For **`count_only: false`**, you may pass **`unreadable_skipped:`** with the same array (or list) the traversal filled under **`:warn_and_continue`**. **`format_text_search_output`** delegates to **`Treegrep::SearchRun.format_unreadable_file_warnings`**, which coerces entries to strings, **strips** leading/trailing whitespace, **drops** all-blank entries, **sorts** the remaining paths lexicographically, and returns **`nil`** when nothing remains—so whitespace-only placeholders do not produce a warning line. When a warning line is present, it is appended after the listing (or alone if the listing is empty).

### Depth bounds (`min_depth` / `max_depth`)

`traverse_for_search` and `traverse_for_search_after_validating_queries` accept optional **`min_depth`** and **`max_depth`** (each `nil` or a non-negative `Integer`). Depth is the number of path segments in the file’s path relative to the **expanded** search root (a file directly under the root is depth `0`). Files shallower than `min_depth` or strictly deeper than `max_depth` are skipped before your callback runs.

- **`nil`** — no lower or upper depth gate for that bound.
- **Invalid values** — negative or non-integer `min_depth` / `max_depth` raise **`Treegrep::SearchRoot::InvalidMinDepthError`** or **`InvalidMaxDepthError`** before the directory walk starts.
- **Range** — when both bounds are set, **`min_depth` must be ≤ `max_depth`**; otherwise **`Treegrep::SearchRoot::InvalidSearchDepthRangeError`** is raised before the walk (no swapping or clamping).
- **Git scopes** — supplemental paths from commit sets that are not present in the worktree use the same depth gates (for example, **`max_depth: 0`** limits results to root-level paths only for those entries).

Composition tests assert that **`traverse_for_search_after_validating_queries`** forwards **`min_depth`** and **`max_depth`** unchanged into **`traverse_for_search`**. See TIED **`REQ-TREEGREP_MINIMUM_SEARCH_DEPTH`**, **`REQ-TREEGREP_MAXIMUM_SEARCH_DEPTH`**, and related **`ARCH-*` / `IMPL-*`** detail files under `tied/`.

### Command-line interface

`bin/treegrep` runs searches using the same pipeline as the library. At least one of `--name` / `-n` or `--content` / `-e` must be non-empty. Optional positional `PATH` (or `--root`) sets the search root; default is the current working directory.

```bash
ruby bin/treegrep --help
ruby bin/treegrep -e "pattern" --format json
ruby bin/treegrep -n ".rb" -e "def" ./src
```

Exit codes: **0** success, **1** usage or missing query, **2** validation or runtime error. Full flags (Git scopes, time bounds, depth, matchers, JSON/YAML, `--count`, and others) are listed in `--help`. For programmatic use, see `lib/treegrep/`. For recipe-style commands (pre-commit Git scopes, excluding `node_modules`, `jq` with JSON output), see [`docs/real-world-uses.md`](docs/real-world-uses.md).

### Dual-query path matching (`SearchMatch`)

After a successful run-level validate, you can decide per file whether it matches **both** dimensions using one call that composes `FilenameTextMatch` and `ContentTextMatch`:

- **`Treegrep::SearchMatch.supported_match_logics`** — returns the frozen list of allowed dual-query symbols (currently `:and` and `:or`), same as `SUPPORTED_MATCH_LOGICS`.
- **`Treegrep::SearchMatch.path_matches_search_run?(path, filename_query, content_query, match_logic: :and, filename_match_options: {}, content_match_options: {})`**
  - **Single-query runs** — if only the file-name query or only the content query is active, `match_logic` is ignored; behavior matches applying the active matcher only.
  - **Dual-query `:and`** — file-name keep (if name active) then content hits required when content is active (intersection).
  - **Dual-query `:or`** — true if the basename matches **or** content has hits; a name match returns true without reading file lines for content.
  - **`UnsupportedMatchLogicError`** — raised when both queries are active and `match_logic` is not in `supported_match_logics`.
  - **`ArgumentError`** — raised when both queries are inactive (use `SearchRun.validate_search_run_queries!` or `traverse_for_search_after_validating_queries` so traversal does not reach this state).
- **`Treegrep::SearchMatch.content_hits_for_search_run_path(path, content_query, content_match_options, permission_behavior, …)`** — public singleton returning the same hit list shape `path_matches_search_run?` uses for its content branch (array of line hits, empty array, `:unreadable`, or `nil` when a content scan is suppressed, for example invert + binary cap). Accepts the same optional keywords as `path_matches_search_run?` for git snapshot / working-tree content routing (`history_content_source`, `commit_snapshot_ref`, `content_git_anchor_root`) when you need them.
- **`Treegrep::SearchMatch.content_path_passes_content_gate?(hits, content_match_options)`** — public singleton implementing the run’s content **pass** predicate: `nil` hits → `false`; with `invert_match: true`, an **empty** hit list passes; otherwise a **non-empty** list passes. Combining **hits from `content_hits_for_search_run_path`** with this call reproduces the content-only boolean that `path_matches_search_run?` would apply for the same path, queries, options, and `permission_behavior` (see `test/treegrep/search_match_composition_test.rb`).

```ruby
require "treegrep/search_match"

path = "/tmp/app.rb"
Treegrep::SearchMatch.path_matches_search_run?(
  path, ".rb", "def foo",
  match_logic: :or,
  filename_match_options: { case_sensitive: false },
  content_match_options: { case_sensitive: true }
)
```

Content-only gate in two steps (same decision as `path_matches_search_run?` with an inactive name query):

```ruby
co = { regex: false, smart_case: false }
pb = :fail_fast
hits = Treegrep::SearchMatch.content_hits_for_search_run_path(path, "needle", co, pb)
passes = Treegrep::SearchMatch.content_path_passes_content_gate?(hits, co)
same = Treegrep::SearchMatch.path_matches_search_run?(path, "", "needle", content_match_options: co, permission_behavior: pb)
# passes == same
```

### Content text matching

```ruby
require "treegrep/content_text_match"

query = "needle"
next unless Treegrep::ContentTextMatch.content_filter_active?(query)

# Per-file hits: array of { line_number:, line: } (1-based lines, UTF-8, newline stripped from `:line`).
hits = Treegrep::ContentTextMatch.matches_in_file(
  "/path/to/file.txt",
  query,
  case_sensitive: true,
  smart_case: false,
  max_content_file_bytes: 1_048_576 # optional; omit or nil to scan any size
)
```

With a positive `Integer` `max_content_file_bytes`, files whose on-disk byte size is **greater than or equal** to that value are not read for content and produce an empty hit list (same as “no match”), which is useful when composing with `traverse_for_search`: pass the same keyword from your callback into `matches_in_file`. Non-integer values do not enable the gate (only a positive `Integer` does). An empty or whitespace-only query is not a content filter; `matches_in_file` raises `ArgumentError` if the query is inactive—use `content_filter_active?` first.

### Explicit user root

When `user_root_path` is non-empty (after stripping leading/trailing whitespace), the effective root is `File.expand_path(user_root_path, process_cwd)` then `File.realpath`. Failures raise `Treegrep::SearchRoot::InvalidSearchRootError`:

- Path does not exist — message includes the user-supplied path (missing explicit root).
- Path exists but is not a directory — directory required message, naming the user path.
- Default branch only: if `process_cwd` itself cannot be resolved (e.g. missing directory), the error message identifies `process_cwd`.

Whitespace-only `user_root_path` is treated like empty (default root), not as an explicit relative path.

### `process_cwd` precondition

`process_cwd` must not be `nil`. If it is, `effective_search_root` raises `InvalidSearchRootError` with a message that mentions `process_cwd` (instead of a low-level `TypeError` from the stdlib).

If `process_cwd` names an **existing path that is not a directory** (for example a regular file), resolution fails immediately with `InvalidSearchRootError` (before the default-branch `File.realpath`). A missing `process_cwd` path is still handled by the default branch (ENOENT → `InvalidSearchRootError` naming `process_cwd`).

### Run summary key

`attach_summary_search_root` stores the display string under `run_summary["effective_search_root"]` (a `Hash`-like object is expected).

### Session summary content (`build_session_summary_content`)

`Treegrep::SearchRun.build_session_summary_content` builds a string-keyed `Hash` of effective search settings for merging into JSON/YAML run summaries (see TIED **`REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH`**).

- **`filename_match_options`** and **`content_match_options`** must be **`nil`**, omitted, or a **`Hash`**. The internal serializer **`Treegrep::SearchRun.session_summary_serialize_options_map(opts)`** accepts only **`nil`** (empty map) or a **`Hash`**; any other **`opts`** raises **`TypeError`**. Symbol keys become strings; **`Regexp`** values become **`#source`** strings; booleans pass through.
- Normal call sites pass **`{}`** or omit these kwargs; passing a non-hash truthy value (for example an empty **`String`**) is invalid and now fails fast instead of being treated as an empty map.
- **Git block (`git`)** — When **`git_scope`** is set, optional **`commit_ref`**, **`commit_range`**, and **`history_content_source`** are normalized with **`String#strip`**. If the stripped value is empty, that key is **omitted** from the emitted **`git`** map (whitespace-only strings no longer produce a key). See TIED **`REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH`** and **`REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH`**.
- **`output_options`** — Keywords **`sort_results`**, **`absolute_paths`**, **`output_mode`**, and **`count_only`** are consumed from the kwargs passed into **`build_session_summary_content`**; **`count_only`** appears under **`output_options`** only when **`true`** (aligned with count-only text cardinality; **`REQ-TREEGREP_COUNT_ONLY_TEXT_MATCH`**).

### Directory exclusion during traversal

`traverse_for_search` and callers that forward the same keywords — including `traverse_for_search_after_validating_queries`, `each_matching_path_after_validating_queries`, and `count_matching_paths_after_validating_queries` — support optional directory pruning before file callbacks:

| Keyword | Effect |
| --- | --- |
| **`exclude_dir_names:`** | Array of **basenames**; a directory whose final segment is in the set is pruned (entire subtree skipped). |
| **`exclude_dir_relative_paths:`** | Array of strings compared to the **canonical relative path** of each visited directory from the expanded search root (normalized, forward slashes). |
| **`exclude_dir_relative_path_regexes:`** | Array of **Ruby regexp source strings**. Each visited directory’s canonical relative path is tested with `Regexp#match?`. Patterns are compiled **once** before the walk. **Union semantics:** if **any** pattern matches, the directory is pruned. |

Invalid regexp sources raise **`Treegrep::SearchRoot::InvalidExcludeDirRegexError`** before any file is yielded (message describes an invalid exclude-directory regex). Use patterns that match the actual relative strings (for example `^build/` matches `build/debug` and `build/release`, not only a lone segment `build`).

For JSON/YAML session payloads, **`Treegrep::SearchRun.build_session_summary_content`** accepts the same optional exclusion kwargs; when `exclude_dir_relative_path_regexes` is a non-empty array, the summary includes string patterns under `exclusions.exclude_dir_relative_path_regexes` (Regexp objects are serialized via `.source`).

### Extension include/exclude during traversal

`traverse_for_search` (and callers that forward the same keywords) accept optional **`include_extensions:`** and **`exclude_extensions:`**, each `nil`, **falsy `false`**, or an **array-like** list of string-like entries:

- **`nil` or `false`** — no extension gate for that keyword (same as omitting the keyword). Using **`false`** avoids the previous mis-normalization where `Array(false)` would have produced a useless **`.false`** basename suffix filter.
- **Empty array, or all-blank entries** — treated as no gate (after normalization drops blanks and degenerate `"."` alone).
- **Non-empty lists** — each entry is stripped, given a leading **`.`** when absent (e.g. `"rb"` → `".rb"`), de-duplicated, and frozen. A file’s **basename** must **end with** at least one include suffix when `include_extensions` is active; it is skipped if its basename **ends with** any exclude suffix when `exclude_extensions` is active. **Exclude wins** when the same suffix would satisfy both lists.

**Git scopes** — paths from **specific commit** / **commit range** workflows that are **missing from the worktree** (for example deleted files when **`include_deleted:`** is set) use the **same** include/exclude suffix lists and ordering as the regular directory walk, after shared depth and Git gates.

For session summaries, **`build_session_summary_content`** copies non-empty **`include_extensions`** / **`exclude_extensions`** arrays into **`path_filters`** as **caller string literals** (not re-normalized), while traversal still applies the dotted suffix rules above.

See TIED **`REQ-TREEGREP_INCLUDE_FILE_EXTENSIONS`**, **`REQ-TREEGREP_EXCLUDE_FILE_EXTENSIONS`**, and related **`ARCH-*` / `IMPL-*`** under `tied/`.

### Hidden paths (dotfiles and dot-directories)

By default, **`traverse_for_search`** and **`traverse_for_search_after_validating_queries`** use **`include_hidden: false`**. A path segment counts as hidden when it **starts with `.`** and is **not** `.` or `..` (dotfiles and directories such as `.env` or `src/.cache/`). With the default:

- **Directories** whose canonical relative path from the expanded search root contains such a segment are **pruned** (`Find.prune`) so their subtrees are not walked.
- **Regular files** whose relative path contains such a segment are **skipped** before your callback.

Pass **`include_hidden: true`** to disable only this gate; **other** traversal filters (extension include/exclude, depth, time bounds, directory excludes, Git scopes, and permission behavior) still apply in the same order. The search root directory itself is not treated as a hidden segment.

**Git scopes** — supplemental paths from **specific commit** / **commit range** workflows when paths are missing from the worktree (for example **deleted** or **renamed** names) apply the **same** hidden-segment rule when **`include_hidden`** is false.

Composition tests assert that **`traverse_for_search_after_validating_queries`** forwards **`include_hidden`** unchanged into **`traverse_for_search`**. See TIED **`REQ-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT`**, **`REQ-TREEGREP_INCLUDE_HIDDEN_FILES`**, and related **`ARCH-*` / `IMPL-*`** under `tied/`.

### Symbolic links (`follow_symlinks`)

**`traverse_for_search`**, **`traverse_for_search_after_validating_queries`**, **`each_matching_path_after_validating_queries`**, and **`count_matching_paths_after_validating_queries`** accept **`follow_symlinks:`** (default **`false`**).

- **`follow_symlinks: false`** (default) — the walk does **not** recurse into **symbolic link directories**, and **symbolic link regular files** are **not** yielded to your callback (they are not match candidates). This avoids surprise paths, duplicates, and cycles through dependency or build symlinks. The **effective search root** may itself be a symlink to a directory; children under that resolved root are still traversed normally.
- **`follow_symlinks: true`** — symlink directories are followed; symlink files may appear as candidates. The implementation tracks **`(device, inode)`** ancestors to stop on symlink cycles instead of walking indefinitely.

See TIED **`REQ-TREEGREP_SYMLINK_TRAVERSAL_DISABLED_BY_DEFAULT`**, **`REQ-TREEGREP_FOLLOW_SYMLINKS_ENABLED_TEXT_MATCH`**, and related **`ARCH-*` / `IMPL-*`** under `tied/`. Minitest **`search_root_symlink_traversal_test.rb`** contrasts default behavior with **`follow_symlinks: true`**.

### Structured JSON and YAML search output

`Treegrep::SearchRun` can serialize the current match list as **JSON** or **YAML** strings (library API only; wiring a CLI flag to these formatters is out of scope for the underlying REQs):

- **`Treegrep::SearchRun.validate_output_mode!(output_mode)`** — **`nil`** or **`:text`** → **`:text`**; **`:json`** and **`:yaml`** accepted; any other value raises **`Treegrep::SearchRun::InvalidOutputModeError`** (message lists accepted modes).
- **`Treegrep::SearchRun.search_matches_for_structured_output(effective_root, filename_query, content_query, **kwargs)`** — returns match **`Hash`** rows with string keys (content hits: **`path`**, **`line_number`**, **`line`**, **`kind`** **`"content"`**; filename-only: **`path`**, **`kind`** **`"filename"`**). Used by both structured formatters.
- **`build_json_search_document` / `format_json_search_output`** — document **`search_summary`** (at least **`effective_search_root`**) and **`matches`**; **`format_json_search_output`** returns a UTF-8 JSON string via **`JSON.generate`** (valid JSON including zero matches).
- **`build_yaml_search_document` / `format_yaml_search_output`** — same **`matches`** as JSON for the same inputs; **`search_summary`** also includes **`applied_filters`** (**`filename_query`**, **`content_query`**, **`match_logic`** strings). **`format_yaml_search_output`** uses **`YAML.dump`**.
- **`absolute_paths:`** (optional keyword on structured output and listing collectors; default **`nil` / `false`**) — **`SearchRun.validate_absolute_paths!`** accepts **`true`**, **`false`**, or **`nil`**; any other value raises **`InvalidAbsolutePathsFlagError`**. When **`true`**, emitted **`path`** strings are normalized with **`File.expand_path`** against the effective search root (paths that are already absolute are expanded without **`File.realpath`**). The flag is **not** forwarded into **`SearchRoot.each_matching_path_after_validating_queries`**; collectors remove **`:absolute_paths`** from keywords before traversal. Content hit **`line_number`** and **`line`** fields are unchanged versus a run with **`absolute_paths`** unset or false. Session summary **`build_session_summary_content`** may copy **`absolute_paths`** into **`output_options`** for reporting only (it does not drive path formatting by itself). See TIED **`REQ-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH`**, **`ARCH-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH`**, **`IMPL-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH`**.

Session summary **`build_session_summary_content`** accepts **`output_mode:`** and records it under **`output_options`** so callers can keep summary metadata aligned with structured output (see composition tests). See TIED **`REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH`**, **`REQ-TREEGREP_YAML_OUTPUT_TEXT_MATCH`**, and related **`ARCH-*` / `IMPL-*`** under **`tied/`**.

## Running tests

From the repository root (loads every file matching `test/treegrep/*_test.rb`, same entry point as the TIED “full suite” checks):

```bash
ruby -Ilib:test -e 'Dir.glob("test/treegrep/*_test.rb").sort.each { |f| load f }'
```

Or individual files (add `-Ilib` so `lib/` is on the load path):

```bash
ruby -Ilib:test test/treegrep/search_root_test.rb
ruby -Ilib:test test/treegrep/search_root_composition_test.rb
ruby -Ilib:test test/treegrep/filename_text_match_test.rb
ruby -Ilib:test test/treegrep/filename_text_match_case_sensitive_test.rb
ruby -Ilib:test test/treegrep/filename_text_match_case_insensitive_test.rb
ruby -Ilib:test test/treegrep/filename_text_match_smart_case_test.rb
ruby -Ilib:test test/treegrep/filename_text_match_regex_test.rb
ruby -Ilib:test test/treegrep/filename_text_match_invalid_regex_test.rb
ruby -Ilib:test test/treegrep/filename_text_match_composition_test.rb
ruby -Ilib:test test/treegrep/content_text_match_test.rb
ruby -Ilib:test test/treegrep/content_text_match_case_sensitive_test.rb
ruby -Ilib:test test/treegrep/content_text_match_case_insensitive_test.rb
ruby -Ilib:test test/treegrep/content_text_match_smart_case_test.rb
ruby -Ilib:test test/treegrep/content_text_match_composition_test.rb
ruby -Ilib:test test/treegrep/search_run_test.rb
ruby -Ilib:test test/treegrep/cli_test.rb
ruby -Ilib:test test/treegrep/concise_usage_help_test.rb
ruby -Ilib:test test/treegrep/usage_help_bin_composition_test.rb
ruby -Ilib:test test/treegrep/git_tracked_scope_test.rb
ruby -Ilib:test test/treegrep/git_untracked_scope_test.rb
ruby -Ilib:test test/treegrep/git_staged_scope_test.rb
ruby -Ilib:test test/treegrep/git_modified_unstaged_scope_test.rb
ruby -Ilib:test test/treegrep/git_staged_and_modified_scope_test.rb
ruby -Ilib:test test/treegrep/git_specific_commit_scope_test.rb
ruby -Ilib:test test/treegrep/git_commit_range_scope_test.rb
ruby -Ilib:test test/treegrep/json_output_search_test.rb
ruby -Ilib:test test/treegrep/json_yaml_output_composition_test.rb
ruby -Ilib:test test/treegrep/yaml_output_search_test.rb
ruby -Ilib:test test/treegrep/absolute_paths_output_search_test.rb
ruby -Ilib:test test/treegrep/count_only_search_test.rb
ruby -Ilib:test test/treegrep/max_results_search_test.rb
ruby -Ilib:test test/treegrep/permission_warn_continue_test.rb
ruby -Ilib:test test/treegrep/search_run_search_root_composition_test.rb
ruby -Ilib:test test/treegrep/search_root_modified_time_lower_bound_test.rb
ruby -Ilib:test test/treegrep/search_root_modified_time_upper_bound_test.rb
ruby -Ilib:test test/treegrep/search_root_min_depth_test.rb
ruby -Ilib:test test/treegrep/search_root_max_depth_test.rb
ruby -Ilib:test test/treegrep/search_root_symlink_traversal_test.rb
ruby -Ilib:test test/treegrep/search_root_include_extensions_test.rb
ruby -Ilib:test test/treegrep/search_root_exclude_extensions_test.rb
ruby -Ilib:test test/treegrep/search_root_hidden_files_test.rb
ruby -Ilib:test test/treegrep/session_summary_pipeline_composition_test.rb
ruby -Ilib:test test/treegrep/session_summary_content_test.rb
ruby -Ilib:test test/treegrep/search_run_validate_pipeline_contract_test.rb
ruby -Ilib:test test/treegrep/search_match_test.rb
ruby -Ilib:test test/treegrep/search_match_composition_test.rb
ruby -Ilib:test test/treegrep/name_or_content_query_pipeline_composition_test.rb
ruby -Ilib:test test/treegrep/s11_phase_h_test.rb
```

## Methodology

This repository uses TIED methodology artifacts under `tied/` (requirements, architecture, implementation decisions). Inherited methodology under `tied/methodology/` is read-only.
