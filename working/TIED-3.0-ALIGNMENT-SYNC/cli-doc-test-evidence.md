# CLI documentation ↔ executable test evidence (P1c)

**Request:** `REQ-TIED-3.0-ALIGNMENT-SYNC`  
**Date:** 2026-08-27  
**Sources:** `README.md` § `--help`, `lib/treegrep/cli.rb` OptionParser, Minitest under `test/treegrep/`

Legend: **CLI** = subprocess or `CLI.run` in `cli_test.rb` / `cli_run_search_composition_test.rb`; **comp** = composition test; **lib** = library unit/integration test (argv-free).

| CLI flag / path | Documented in README | Executable evidence | Layer |
|---|---|---|---|
| `-n`, `--name` | yes | `cli_test.rb#test_name_only_lists_path`; `name_or_content_query_pipeline_composition_test.rb` | CLI + comp |
| `-e`, `--content` | yes | `cli_test.rb#test_content_only_text_line`; `cli_run_search_composition_test.rb` | CLI + comp |
| `--match-logic` | yes | `cli_run_search_composition_test.rb#test_cli_parse_argv_match_logic_forwards_to_build_search_kwargs` | comp |
| `--root`, positional PATH | yes | `search_root_composition_test.rb`; `filename_text_match_composition_test.rb` | comp |
| `--format text/json/yaml` | yes | `cli_test.rb#test_json_format`; `json_yaml_output_composition_test.rb` | CLI + comp |
| `--absolute-paths` | yes | `absolute_paths_output_search_test.rb`; `search_run_search_root_composition_test.rb` (strip kwarg) | lib + comp |
| `--sort path/modified/created` | yes | `sort_results_*_test.rb` | lib |
| `--text-style grouped/plain` | yes | `cli_test.rb#test_text_style_grouped_content_shows_path_header`; invalid → usage | CLI |
| `--count` | yes | `cli_test.rb#test_count_only`; `search_run_search_root_composition_test.rb` | CLI + comp |
| `--max-results` | yes | `max_results_search_test.rb`; `search_run_search_root_composition_test.rb` | lib + comp |
| `--no-header`, `--quiet-header` | yes | `cli_test.rb#test_no_header_*`; `cli_test.rb#test_*quiet-header*` | CLI |
| `--no-color` | yes | `cli_test.rb#test_stdout_text_color_disabled_*` | CLI |
| `--name-regex`, `--content-regex` | yes | `content_regex_*_test.rb`; `filename_regex_*_test.rb` | lib |
| `-i`, `--ignore-case` | yes | `filename_text_match_composition_test.rb`; content case tests | comp + lib |
| `--invert-name`, `--invert-content` | yes | invert match tests under `test/treegrep/` | lib |
| `--word-regexp` | yes | whole-word content tests (SearchMatch/SearchRun) | lib |
| `--max-content-file-bytes`, `--max-content-size` | yes | `cli_byte_size_parse_composition_test.rb`; `cli_test.rb` cap tests | comp + CLI |
| `--content-include-binary` | yes | `content_default_binary_skip_test.rb` | lib |
| `--include-hidden` | yes | `search_root_hidden_files_test.rb`; composition forward | lib + comp |
| `--follow-symlinks` | yes | `search_root_symlink_traversal_test.rb` | lib |
| `--include-ext`, `--exclude-ext` | yes | `search_root_include_extensions_test.rb`; composition kwargs | lib + comp |
| `--exclude-dir*` variants | yes | `search_root_exclude_dir_test.rb`; `session_summary_pipeline_composition_test.rb` | lib + comp |
| `--min-depth`, `--max-depth` | yes | `search_root_max_depth_test.rb`; composition forward | lib + comp |
| `--after`, `--before`, `--time-field` | yes | modified/created time bound tests; composition forward | lib + comp |
| `--git-scope` + git flags | yes | `git_*_scope_test.rb`; `search_run_search_root_composition_test.rb` | lib + comp |
| `--permission fail/warn/silent` | yes | `permission_warn_continue_test.rb`; composition bindings | lib + comp |
| `-h`, `--help` | yes | `usage_help_bin_composition_test.rb`; `cli_test.rb#test_cli_run_help_*` | comp + CLI |
| `-V`, `--version` | yes | `cli_test.rb#test_version_*`; `cli_run_search_composition_test.rb` | CLI + comp |
| Exit 0 / 1 / 2 | yes | `cli_test.rb#test_cli_run_help_and_invalid_option_exit_codes`; invalid regex → 2 | CLI |

**Cross-check result:** Every flag listed in README `--help` snapshot and OptionParser has at least one executable Minitest path (CLI subprocess, in-process `CLI.run`, or library test with documented CLI mapping in IMPL traceability).

**Gaps closed this session:**

- `--match-logic` argv→kwargs binding: new `cli_run_search_composition_test.rb`
- CLI.run in-process search pipeline: new composition test (subprocess also covered in `cli_test.rb`)

**Note:** Library-layer flags (git, time, extensions) are exercised via kwargs in composition tests that mirror CLI `build_search_kwargs` output; full argv→subprocess coverage for every compound example in README is provided by the three documented compound examples matching real flag combinations in `docs/real-world-uses.md` and targeted `git_*` / filter test files.
