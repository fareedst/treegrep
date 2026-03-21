# treegrep

Ruby library for resolving a search root (current working directory by default), attaching it to a run summary, and traversing files under that root. Behavior is driven by the project’s TIED requirements (`REQ-TREEGREP_*`).

## Requirements

- Ruby 3.x (stdlib only; no gems required for the current module)

## Project layout

- `lib/treegrep/search_root.rb` — `Treegrep::SearchRoot`
- `test/treegrep/` — Minitest unit and composition tests

## Usage

```ruby
require "treegrep/search_root"

include Treegrep::SearchRoot

# When the user does not pass a root (nil or ""), the effective root is the
# canonical absolute path of the process working directory you supply.
root = effective_search_root("", Dir.pwd)

summary = {}
attach_summary_search_root(summary, root)
# summary["effective_search_root"] => absolute path string

paths = []
traverse_for_search(root) { |p| paths << p }
```

### Explicit user root

If `user_root_path` is non-empty, `effective_search_root` currently raises `NotImplementedError` until explicit path resolution is implemented (`IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT`). Use the empty-or-nil branch for now.

## Running tests

From the repository root:

```bash
ruby -Ilib:test test/treegrep/search_root_test.rb
ruby -Ilib:test test/treegrep/search_root_composition_test.rb
```

## Methodology

This repository uses TIED methodology artifacts under `tied/` (requirements, architecture, implementation decisions). Inherited methodology under `tied/methodology/` is read-only.
