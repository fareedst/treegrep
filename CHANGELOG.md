# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html)
once versions are published.

## [Unreleased]

### Added

- `Treegrep::SearchRoot` in `lib/treegrep/search_root.rb`:
  - `effective_search_root(user_root_path, process_cwd)` — resolves default root via `File.realpath` when `user_root_path` is nil or empty
  - `attach_summary_search_root(run_summary, effective_root)` — sets `run_summary["effective_search_root"]`
  - `traverse_for_search(effective_root, &block)` — depth-first file enumeration with `Find.find` (files only)
- Minitest coverage: `test/treegrep/search_root_test.rb` (unit), `test/treegrep/search_root_composition_test.rb` (composition pipeline)

### Known limitations

- Non-empty `user_root_path` is not yet resolved; `effective_search_root` raises `NotImplementedError` until explicit root resolution is implemented.
