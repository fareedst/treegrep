# treegrep

Ruby library for resolving a search root (current working directory by default or an explicit path), attaching it to a run summary, traversing regular files under that root, and scanning file contents for literal substring queries (with optional case modes and a configurable maximum file size for content reads). Behavior is driven by the project’s TIED requirements (`REQ-TREEGREP_*`).

## Requirements

- Ruby 3.x (stdlib only; no gems required for the current module)

## Project layout

- `lib/treegrep/search_root.rb` — `Treegrep::SearchRoot`
- `lib/treegrep/filename_text_match.rb` — `Treegrep::FilenameTextMatch` (basename filter: `case_sensitive`, `smart_case`, `regex`, optional `regexp:`; `filename_regexp!` to compile once; `InvalidFilenameRegexError` when the pattern is invalid)
- `lib/treegrep/content_text_match.rb` — `Treegrep::ContentTextMatch` (`content_filter_active?`, `matches_in_file` with `case_sensitive`, `smart_case`, optional `max_content_file_bytes`: positive `Integer` skips line reads when `File.size(path) >= max`, returning no hits; `nil` omits the gate)
- `test/treegrep/` — Minitest unit and composition tests (search root, filename filter, content scan, pipelines)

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

## Running tests

From the repository root:

```bash
ruby -Ilib:test -e 'Dir["test/**/*_test.rb"].each { |f| load f }'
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
ruby -Ilib:test test/treegrep/s11_phase_h_test.rb
```

## Methodology

This repository uses TIED methodology artifacts under `tied/` (requirements, architecture, implementation decisions). Inherited methodology under `tied/methodology/` is read-only.
