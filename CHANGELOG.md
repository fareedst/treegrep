# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html)
once versions are published.

## [Unreleased]

### Added

- `Treegrep::SearchRoot` in `lib/treegrep/search_root.rb`:
  - `effective_search_root(user_root_path, process_cwd)` — default branch: canonical `process_cwd` via `File.realpath` when `user_root_path` is nil, empty, or whitespace-only; explicit branch: expand + realpath + directory check
  - `attach_summary_search_root(run_summary, effective_root)` — sets `run_summary["effective_search_root"]`
  - `traverse_for_search(effective_root, &block)` — depth-first file enumeration with `Find.find` (regular files only)
- `Treegrep::SearchRoot::InvalidSearchRootError` for missing explicit root, non-directory root, existing non-directory `process_cwd`, and unresolvable default `process_cwd` (typed errors instead of leaking raw `Errno::ENOENT` in those cases)
- `Treegrep::FilenameTextMatch` in `lib/treegrep/filename_text_match.rb` — `keep_path?(path, filename_query, case_sensitive:, smart_case:, regex:, regexp:)` for basename filtering (empty/whitespace-only query passes all paths; literal substring modes; smart mode uses `/[[:upper:]]/` on the query; `regex: true` uses `(regexp || filename_regexp!(query)).match?` on `File.basename`; invalid patterns raise `InvalidFilenameRegexError` with an “invalid file-name regex” message)
- `Treegrep::FilenameTextMatch::InvalidFilenameRegexError` for syntactically invalid file-name regexp strings in regex mode
- `Treegrep::ContentTextMatch` in `lib/treegrep/content_text_match.rb` — `content_filter_active?(content_query)` (non-empty after strip) and `matches_in_file(path, content_query, case_sensitive:, smart_case:, max_content_file_bytes:)` for UTF-8 line scans with literal substring matching; optional positive `Integer` `max_content_file_bytes` uses `File.size` on the same path before reading lines—when size is greater than or equal to the limit, returns an empty hit list without line iteration; `nil` or a non-integer omits the size gate; inactive query raises `ArgumentError`
- Minitest coverage: `test/treegrep/search_root_test.rb` (unit), `test/treegrep/search_root_composition_test.rb` (composition pipelines, including abort-before-attach/traverse on failure, and file-as-`process_cwd`), filename filter tests (`filename_text_match*_test.rb`, `filename_text_match_invalid_regex_test.rb`), content scan tests (`content_text_match*_test.rb`, `content_text_match_composition_test.rb`), and `s11_phase_h_test.rb` (TIED Phase H / testability consistency on IMPL YAML — not a browser or OS UI E2E suite)
- `Treegrep::SearchRun` in `lib/treegrep/search_run.rb` — `name_query_active?(filename_query)`, `content_query_active?(content_query)` (delegates to `ContentTextMatch.content_filter_active?`), and `validate_search_run_queries!(filename_query, content_query)`; raises `Treegrep::SearchRun::EmptySearchQueriesError` when both queries are empty or whitespace-only after strip, so a run cannot complete a traversal with neither name nor content filter active
- `Treegrep::SearchRoot.traverse_for_search_after_validating_queries(effective_root, filename_query, content_query, &block)` — runs `SearchRun.validate_search_run_queries!` then `traverse_for_search` (legacy `traverse_for_search` unchanged for callers that orchestrate validation separately)
- Minitest: `test/treegrep/search_run_test.rb` (unit), `test/treegrep/search_run_search_root_composition_test.rb` and `test/treegrep/search_run_validate_pipeline_contract_test.rb` (composition / source contract for the validate-before-traverse pipeline)
- `Treegrep::SearchMatch` in `lib/treegrep/search_match.rb` — `SUPPORTED_MATCH_LOGICS` (`%i[and or].freeze`), `supported_match_logics`, and `path_matches_search_run?(path, filename_query, content_query, match_logic: :and, filename_match_options: {}, content_match_options: {})` composing `FilenameTextMatch` and `ContentTextMatch`; dual-query `:and` intersection, `:or` union with basename short-circuit before content reads; `UnsupportedMatchLogicError` when both queries are active and `match_logic` is not `:and` or `:or`; `ArgumentError` when both queries are inactive (callers should validate with `SearchRun` before traversal)
- Minitest: `test/treegrep/search_match_test.rb` (unit), `test/treegrep/name_or_content_query_pipeline_composition_test.rb` (pipeline × each `supported_match_logics` entry)

### Changed

- **Behavior:** Non-empty explicit `user_root_path` is fully resolved; callers must no longer expect `NotImplementedError` for that path.
- **Behavior:** `effective_search_root` rejects `nil` `process_cwd` with `InvalidSearchRootError` (message references `process_cwd`) instead of raising `TypeError` from `File.realpath`.
- **Behavior:** `effective_search_root` rejects an existing `process_cwd` that is not a directory (e.g. a file path) with `InvalidSearchRootError` before default-branch `File.realpath`, so a file cannot be mistaken for the search root.
- **Documentation / API clarity:** Run-level “at least one active query” policy is enforced only when using `SearchRun.validate_search_run_queries!` or `traverse_for_search_after_validating_queries`; `traverse_for_search` by itself still enumerates files regardless of query strings (callers compose filename/content matchers as before).
