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
- `Treegrep::SearchRoot::InvalidSearchRootError` for missing explicit root, non-directory root, and unresolvable default `process_cwd` (typed errors instead of leaking raw `Errno::ENOENT` in those cases)
- Minitest coverage: `test/treegrep/search_root_test.rb` (unit), `test/treegrep/search_root_composition_test.rb` (composition pipelines, including abort-before-attach/traverse on failure)

### Changed

- **Behavior:** Non-empty explicit `user_root_path` is fully resolved; callers must no longer expect `NotImplementedError` for that path.
