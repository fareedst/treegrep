# Test strategy — REQ-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH

**Status:** design only (no RED files in plan/refine phase)  
**depth_tier:** minimal

## Module boundaries

| Module | Unit | Integration | Composition |
| --- | --- | --- | --- |
| `DirectoryBasenameTextMatch` | Yes | — | — |
| `SearchRoot` dir enumeration | — | Yes | Yes (with exclude/hidden) |
| `SearchRun` collectors / count | — | Yes | Yes (json/yaml/session summary) |
| `Treegrep::Cli` | — | — | Yes (`cli_run_search_composition_test.rb` or sibling) |

## Unit tests — `directory_basename_text_match_test.rb`

Token in test names: `REQ-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH`.

1. **Basename substring match** — `/tmp/FooBar` matches query `foo` (CI).
2. **No match** — basename `notes` does not match `foo`.
3. **Not a directory** — reject or false for a regular file path (even if basename would match).
4. **Empty query** — no-op keep (only used after strip at SearchRun layer; document if module treats empty as keep-all).

## Integration — `search_root_directory_basename_match_test.rb`

1. **Yields dirs not files** — tree with matching dir + matching file basename; only dir paths yielded.
2. **FooBar + food** — acceptance example 1.
3. **Exclude-dir** — `--exclude-dir tmp` prevents listing `tmp` even when query matches basename (example 2).
4. **Hidden** — `.hidden` not listed without `include_hidden: true`.
5. **max_results** — stops after N directory paths.
6. **max_results parity** — count API equals enumeration size.

## Composition — `search_run_directory_match_test.rb`

1. **Text listing** — one path per line; same `match_path_for_output` behavior as filename-only.
2. **JSON records** — `{ "path" => "...", "kind" => "directory" }`.
3. **YAML** — `applied_filters.directory_query` populated; filename/content empty strings.
4. **Session summary** — `build_session_summary_content` includes active directory query.

## CLI composition — extend `cli_run_search_composition_test.rb`

1. `treegrep -d foo` → exit 0 with dir paths (fixture tree).
2. `treegrep -d foo -n bar` → usage.
3. `treegrep -d foo -e bar` → usage.
4. `treegrep -d foo --git-scope tracked` → usage.
5. `treegrep -d foo --include-ext .rb` → usage.
6. Help contains `-d` / `--dir` and exclusivity note.

## Security / abuse

No new attack surface beyond traversal already bounded by search root and excludes. No user-controlled regex in v1.

## Out of scope (negative tests not required)

- Directory depth/time filters
- Git-scoped directory listing
- Combined `-d` + `-n` in one run

## LEAP sync checkpoints

After implementation: if traverse hook differs from IMPL pseudo-code, update IMPL → run full test suite → `tied_validate_consistency`.