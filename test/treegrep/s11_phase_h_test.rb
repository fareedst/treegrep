# frozen_string_literal: true

require "minitest/autorun"

# S11 [PROC-AGENT_REQ_CHECKLIST] Phase H — [PROC-IMPL_CODE_TEST_SYNC] Phase H; impl-code-test-linkage § 4 (The E2E decision).
#
# This file is the S11 “E2E decision” test for this repo: it is not a browser/GUI harness. Phase H applies
# when behavior requires UI-only invocation (native OS menus, visual rendering, platform surfaces that cannot
# be simulated below E2E). This repository ships bin/treegrep for --help/-h only (plain Ruby); that path is
# covered by subprocess tests in concise_usage_help_test.rb — still not e2e_only because no GUI/native dialog
# constraint applies. Permission warn-and-continue + plain-text FORMAT_TEXT_SEARCH_OUTPUT
# ([REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] /
# [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]) — unit/integration in permission_warn_continue_test.rb plus S10
# test_traverse_skipped_array_feeds_format_text_search_output_* in search_run_search_root_composition_test.rb
# (same unreadable_skipped Array from traverse into format_text_search_output); chmod/FS is simulable in Minitest,
# not a native OS menu or renderer — not e2e_only. Count-only search output ([REQ-TREEGREP_COUNT_ONLY_TEXT_MATCH] [ARCH-TREEGREP_COUNT_ONLY_TEXT_MATCH] /
# IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH COUNT_MATCHING + FORMAT_TEXT_SEARCH_OUTPUT) — count_only_search_test.rb
# (unit/integration) plus search_run_search_root_composition_test.rb (S10 kwargs forward to each_matching_path_after_validating_queries);
# no OS dialog or renderer — not e2e_only. Session summary + search pipeline bindings are covered by session_summary_pipeline_composition_test.rb (S10).
# Git history_content_source / commit snapshot ([REQ-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH]
# [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_COMMIT_SNAPSHOT_UNSUPPORTED_TEXT_MATCH] /
# IMPL-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH
# IMPL-TREEGREP_GIT_COMMIT_RANGE_COMMIT_SNAPSHOT_UNSUPPORTED_TEXT_MATCH) — validate_history_content_source! and error paths in
# search_run_test.rb (S09 unit); EACH_MATCHING_BINDING_HISTORY_TRANSPORT wiring in search_run_search_root_composition_test.rb (S10).
# Git subprocess + temp repos are Minitest-simulable — no native OS menus, window server, or visual renderer — not e2e_only.
# Git :untracked scope ([REQ-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] /
# [IMPL-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH]) and hub git_scope validation ([REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] /
# [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]) — git_untracked_scope_test.rb, git_tracked_scope_test.rb, search_run_test.rb,
# S10 test_traverse_for_search_delegates_git_scope_kwargs_* and test_validated_traverse_forwards_git_scope_* in
# search_run_search_root_composition_test.rb; Open3 + tmp git repos — not e2e_only.
# Git :staged scope ([REQ-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] /
# [IMPL-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH]) — git_staged_scope_test.rb, search_run_test.rb (validate_git_scope! :staged),
# S10 test_traverse_for_search_delegates_git_scope_kwargs_to_search_run_validate_staged_* in search_run_search_root_composition_test.rb;
# git diff --cached subprocess + temp repos — not e2e_only (no UI-only surface).
# Git :modified_unstaged scope ([REQ-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] /
# [IMPL-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH]) — git_modified_unstaged_scope_test.rb, search_run_test.rb (validate_git_scope! :modified_unstaged),
# S10 test_traverse_for_search_delegates_git_scope_kwargs_to_search_run_validate_modified_unstaged_* in search_run_search_root_composition_test.rb;
# git diff --name-only (WT vs index) + temp repos — not e2e_only (no UI-only surface).
# Git :specific_commit scope ([REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] /
# [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]) — git_specific_commit_scope_test.rb (S09 unit/integration), S10
# test_traverse_for_search_delegates_git_scope_kwargs_to_search_run_validate_specific_commit_* in search_run_search_root_composition_test.rb;
# git diff-tree / rev-parse + temp repos — not e2e_only (no UI-only surface).
# Git :commit_range scope ([REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] /
# [IMPL-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH]) — git_commit_range_scope_test.rb (S09 unit), search_run_test.rb (validate_git_scope! :commit_range),
# S10 test_traverse_for_search_delegates_git_scope_kwargs_to_search_run_validate_commit_range_* and
# test_traverse_for_search_passes_stripped_commit_range_to_git_commit_range_relative_paths_set_* in search_run_search_root_composition_test.rb;
# git log --name-status + Open3 + temp repos — not e2e_only (no UI-only surface; composition suffices for bindings).
# Include-deleted / missing-worktree supplemental paths ([REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] /
# [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH]) — git_specific_commit_scope_test.rb (S09 EACH_COMMIT_SCOPE_PATH_MISSING_FROM_WORKTREE + mtime skip),
# S10 test_traverse_for_search_passes_modified_time_bounds_to_each_commit_scope_path_missing_from_worktree_* (TRAVERSE_FOR_SEARCH_POST_COMMIT_MISSING_PATHS);
# Open3 git + temp repos — not e2e_only (no window server or GUI; composition covers the binding).
# Include/exclude file extension gates ([REQ-TREEGREP_INCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_EXCLUDE_FILE_EXTENSIONS] /
# IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS IMPL-TREEGREP_EXCLUDE_FILE_EXTENSIONS) are covered by
# search_root_include_extensions_test.rb, search_root_exclude_extensions_test.rb, and S10 extension-kwarg /
# pipeline path_filters composition tests — no UI-only surface.
# Hidden paths default ([REQ-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [REQ-TREEGREP_INCLUDE_HIDDEN_FILES] /
# IMPL-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT) — search_root_hidden_files_test.rb and S10 include_hidden
# forwarding; no window server or GUI — not e2e_only.
# Checklist H2 (e2e_only + e2e_only_reason) and H3 (E2E test + why composition is insufficient) apply only
# to e2e_only slices — see implementation-decisions.md (e2e_only_reason required when testability is e2e_only).
# Outcome when zero UI-only behavior: no separate product E2E suite; composition tests (S10) remain authoritative for bindings.
#
# Named platform constraint for “why not a separate E2E suite”: N/A — no window server, WKWebView,
# Electron shell, or OS file dialog; library and bin entry are Ruby-invokable from Minitest ([PROC-TEST_STRATEGY]).
#
# [REQ-MODULE_VALIDATION] [PROC-TEST_STRATEGY]
# [REQ-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
# [REQ-TREEGREP_MISSING_SEARCH_ROOT] [REQ-TREEGREP_SEARCH_ROOT_DIRECTORY] [REQ-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_REGEX_TEXT_MATCH] [REQ-TREEGREP_CONTENT_INVALID_REGEX_TEXT_MATCH] [REQ-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH] [REQ-TREEGREP_CONTENT_CASE_SENSITIVE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_CASE_INSENSITIVE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_SMART_CASE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH]
# [REQ-TREEGREP_COUNT_ONLY_TEXT_MATCH] [REQ-TREEGREP_INCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_PATH] [REQ-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX] [REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [REQ-TREEGREP_CREATED_TIME_BOUNDS] [REQ-TREEGREP_MAXIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MINIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_RANGE] [REQ-TREEGREP_GIT_COMMIT_RANGE_COMMIT_SNAPSHOT_UNSUPPORTED_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [REQ-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [REQ-TREEGREP_INCLUDE_HIDDEN_FILES]
# [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT]
# [IMPL-TREEGREP_MISSING_SEARCH_ROOT] [IMPL-TREEGREP_SEARCH_ROOT_DIRECTORY] [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH]
# [IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS] [IMPL-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [IMPL-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_PATH] [IMPL-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX] [IMPL-TREEGREP_GIT_COMMIT_RANGE_COMMIT_SNAPSHOT_UNSUPPORTED_TEXT_MATCH] [IMPL-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [IMPL-TREEGREP_CREATED_TIME_BOUNDS] [IMPL-TREEGREP_MAXIMUM_SEARCH_DEPTH] [IMPL-TREEGREP_MINIMUM_SEARCH_DEPTH] [IMPL-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [IMPL-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [IMPL-TREEGREP_MODIFIED_TIME_RANGE] [IMPL-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [IMPL-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT]
class S11PhaseHIntegrationBoundaryTest < Minitest::Test
  # Project TIED corpus lives under tied-project/ (TIED 3.0 client layout); not repo-root tied/.
  TIED_IMPL_DETAIL_DIR = File.expand_path("../../tied-project/implementation-decisions", __dir__)
  # [REQ-MODULE_VALIDATION] [PROC-TEST_STRATEGY] [PROC-AGENT_REQ_CHECKLIST] [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT]
  # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [IMPL-TREEGREP_MISSING_SEARCH_ROOT] [IMPL-TREEGREP_SEARCH_ROOT_DIRECTORY]
  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_COUNT_ONLY_TEXT_MATCH] [REQ-TREEGREP_COUNT_ONLY_TEXT_MATCH] [IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH]
  # [IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS] [IMPL-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [IMPL-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_PATH] [IMPL-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX] [IMPL-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [IMPL-TREEGREP_CREATED_TIME_BOUNDS] [IMPL-TREEGREP_MAXIMUM_SEARCH_DEPTH] [IMPL-TREEGREP_MINIMUM_SEARCH_DEPTH] [IMPL-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [IMPL-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [IMPL-TREEGREP_MODIFIED_TIME_RANGE] [IMPL-TREEGREP_GIT_COMMIT_RANGE_COMMIT_SNAPSHOT_UNSUPPORTED_TEXT_MATCH] [IMPL-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [IMPL-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT]
  # How: Phase H — no Treegrep IMPL is e2e_only; therefore no UI-only platform constraint requires a
  # dedicated E2E harness. Composition tests (S10) exercise bindings without UI — e.g. SearchRoot → SearchRun
  # validated traverse ([REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] / IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH)
  # in test/treegrep/search_run_search_root_composition_test.rb and name_or_content_query_pipeline_composition_test.rb;
  # count-only cardinality/format ([REQ-TREEGREP_COUNT_ONLY_TEXT_MATCH]) — same file (COUNT_MATCHING kwargs forward) plus count_only_search_test.rb;
  # created-time bounds ([REQ-TREEGREP_CREATED_TIME_BOUNDS] / IMPL-TREEGREP_CREATED_TIME_BOUNDS) in search_root_created_time_bounds_test.rb plus TRAVERSE_FOR_SEARCH_ENSURE_CREATED in the same composition file;
  # min/max search depth ([REQ-TREEGREP_MAXIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MINIMUM_SEARCH_DEPTH] / IMPL-TREEGREP_MAXIMUM_SEARCH_DEPTH IMPL-TREEGREP_MINIMUM_SEARCH_DEPTH) in search_root_max_depth_test.rb plus validated min_depth/max_depth forward in search_run_search_root_composition_test.rb;
  # modified-time lower + upper + closed range + permission traverse slices ([REQ-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_RANGE] [REQ-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]) in search_root_modified_time_lower_bound_test.rb, search_root_modified_time_upper_bound_test.rb, search_root_modified_time_range_test.rb, and the same composition file;
  # permission skipped-path → plain-text output ([REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] / IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH + FORMAT_TEXT_SEARCH_OUTPUT in IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH) — test_traverse_skipped_array_feeds_format_text_search_output_* in search_run_search_root_composition_test.rb (S10); composition suffices — no window server or GUI to drive;
  # Git history / snapshot ([REQ-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_COMMIT_SNAPSHOT_UNSUPPORTED_TEXT_MATCH]) — search_run_test.rb + search_run_search_root_composition_test.rb (S10 EACH_MATCHING_BINDING_HISTORY_TRANSPORT); no E2E harness;
  # session summary pipeline in session_summary_pipeline_composition_test.rb; bin/treegrep help via subprocess in concise_usage_help_test.rb.
  # Structured JSON/YAML search output ([REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_YAML_OUTPUT_TEXT_MATCH] /
  # IMPL-TREEGREP_JSON_OUTPUT_TEXT_MATCH IMPL-TREEGREP_YAML_OUTPUT_TEXT_MATCH) — json_output_search_test.rb, yaml_output_search_test.rb (S09),
  # json_yaml_output_composition_test.rb (S10); no window server or GUI — not e2e_only.
  # Include/exclude extension IMPLs ([REQ-TREEGREP_INCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_EXCLUDE_FILE_EXTENSIONS]) —
  # search_root_include_extensions_test.rb, search_root_exclude_extensions_test.rb, S10 extension forwarding + pipeline path_filters.
  # Hidden paths ([REQ-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [REQ-TREEGREP_INCLUDE_HIDDEN_FILES] /
  # IMPL-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT) — search_root_hidden_files_test.rb and S10 include_hidden
  # forwarding; no E2E harness (library + tmp dirs only).
  # Adding a fake “E2E” would duplicate S10 without naming a platform constraint (violates Phase H intent).
  # Max file size for content scan ([REQ-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH] / IMPL-TREEGREP_CONTENT_TEXT_MATCH)
  # is still unit + composition (traverse callback passes max_content_file_bytes) — no window server or GUI.
  # CLI content cap UX ([REQ-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX] [ARCH-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX] /
  # [IMPL-TREEGREP_BYTE_SIZE_PARSE] [IMPL-TREEGREP_CLI]) — byte_size_parse_test.rb (unit), cli_test.rb,
  # cli_byte_size_parse_composition_test.rb (S10); OptionParser + parse_cap is Ruby-invokable — not e2e_only (no UI harness).
  # Git history / snapshot ([REQ-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_COMMIT_SNAPSHOT_UNSUPPORTED_TEXT_MATCH] /
  # IMPL-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH IMPL-TREEGREP_GIT_COMMIT_RANGE_COMMIT_SNAPSHOT_UNSUPPORTED_TEXT_MATCH) —
  # search_run_test.rb (unit) plus test_each_matching_path_wires_history_snapshot_* in search_run_search_root_composition_test.rb (S10); composition suffices — no UI harness.
  # Git tracked/untracked/modified_unstaged scopes ([REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] /
  # IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH IMPL-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH IMPL-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH) — git_*_scope_test.rb, search_run_test.rb,
  # S10 git_scope delegation + kwargs forward in search_run_search_root_composition_test.rb; not e2e_only.
  # Git :specific_commit scope ([REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] / IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH) —
  # git_specific_commit_scope_test.rb plus S10 test_traverse_for_search_delegates_git_scope_kwargs_to_search_run_validate_specific_commit_*; not e2e_only.
  # Include-deleted supplemental paths ([REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] / IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH) —
  # git_specific_commit_scope_test.rb (EACH_COMMIT_SCOPE_PATH_MISSING_FROM_WORKTREE) + search_run_search_root_composition_test.rb (TRAVERSE_FOR_SEARCH_POST_COMMIT_MISSING_PATHS); not e2e_only.
  def test_s11_treegrep_impls_are_not_e2e_only_no_ui_harness_required_REQ_MODULE_VALIDATION
    impl_dir = TIED_IMPL_DETAIL_DIR
    %w[
      IMPL-TREEGREP_DEFAULT_SEARCH_ROOT
      IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT
      IMPL-TREEGREP_MISSING_SEARCH_ROOT
      IMPL-TREEGREP_SEARCH_ROOT_DIRECTORY
      IMPL-TREEGREP_FILENAME_TEXT_MATCH
      IMPL-TREEGREP_CONTENT_TEXT_MATCH
      IMPL-TREEGREP_CREATED_TIME_BOUNDS
      IMPL-TREEGREP_MAXIMUM_SEARCH_DEPTH
      IMPL-TREEGREP_MAX_RESULTS_TEXT_MATCH
      IMPL-TREEGREP_MINIMUM_SEARCH_DEPTH
      IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH
      IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH
      IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH
      IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS
      IMPL-TREEGREP_EXCLUDE_FILE_EXTENSIONS
      IMPL-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_PATH
      IMPL-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX
      IMPL-TREEGREP_GIT_COMMIT_RANGE_COMMIT_SNAPSHOT_UNSUPPORTED_TEXT_MATCH
      IMPL-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH
      IMPL-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH
      IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH
      IMPL-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH
      IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH
      IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH
      IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH
      IMPL-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH
      IMPL-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH
      IMPL-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH
      IMPL-TREEGREP_DECORATED_HELP_DISPLAY
      IMPL-TREEGREP_CLI
      IMPL-TREEGREP_BYTE_SIZE_PARSE
      IMPL-TREEGREP_MODIFIED_TIME_LOWER_BOUND
      IMPL-TREEGREP_MODIFIED_TIME_UPPER_BOUND
      IMPL-TREEGREP_MODIFIED_TIME_RANGE
      IMPL-TREEGREP_PERMISSION_FAIL_TEXT_MATCH
      IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH
      IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH
      IMPL-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT
      IMPL-TREEGREP_JSON_OUTPUT_TEXT_MATCH
      IMPL-TREEGREP_YAML_OUTPUT_TEXT_MATCH
    ].each do |token|
      path = File.join(impl_dir, "#{token}.yaml")
      body = File.read(path, encoding: Encoding::UTF_8)
      refute_match(/^\s*testability:\s+e2e_only\s*$/m, body,
                   "#{token}: must not be e2e_only without UI-only surface (S11 Phase H)")
    end
  end

  def test_active_treegrep_impl_yaml_phase_h_fields_REQ_MODULE_VALIDATION
    impl_dir = TIED_IMPL_DETAIL_DIR
    tokens = %w[
      IMPL-TREEGREP_DEFAULT_SEARCH_ROOT
      IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT
      IMPL-TREEGREP_MISSING_SEARCH_ROOT
      IMPL-TREEGREP_SEARCH_ROOT_DIRECTORY
      IMPL-TREEGREP_FILENAME_TEXT_MATCH
      IMPL-TREEGREP_CONTENT_TEXT_MATCH
      IMPL-TREEGREP_CREATED_TIME_BOUNDS
      IMPL-TREEGREP_MAXIMUM_SEARCH_DEPTH
      IMPL-TREEGREP_MAX_RESULTS_TEXT_MATCH
      IMPL-TREEGREP_MINIMUM_SEARCH_DEPTH
      IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH
      IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH
      IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH
      IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS
      IMPL-TREEGREP_EXCLUDE_FILE_EXTENSIONS
      IMPL-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_PATH
      IMPL-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX
      IMPL-TREEGREP_GIT_COMMIT_RANGE_COMMIT_SNAPSHOT_UNSUPPORTED_TEXT_MATCH
      IMPL-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH
      IMPL-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH
      IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH
      IMPL-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH
      IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH
      IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH
      IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH
      IMPL-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH
      IMPL-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH
      IMPL-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH
      IMPL-TREEGREP_DECORATED_HELP_DISPLAY
      IMPL-TREEGREP_CLI
      IMPL-TREEGREP_BYTE_SIZE_PARSE
      IMPL-TREEGREP_MODIFIED_TIME_LOWER_BOUND
      IMPL-TREEGREP_MODIFIED_TIME_UPPER_BOUND
      IMPL-TREEGREP_MODIFIED_TIME_RANGE
      IMPL-TREEGREP_PERMISSION_FAIL_TEXT_MATCH
      IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH
      IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH
      IMPL-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT
      IMPL-TREEGREP_JSON_OUTPUT_TEXT_MATCH
      IMPL-TREEGREP_YAML_OUTPUT_TEXT_MATCH
    ]
    tokens.each do |token|
      path = File.join(impl_dir, "#{token}.yaml")
      assert File.file?(path), "expected IMPL detail at #{path}"
      body = File.read(path, encoding: Encoding::UTF_8)
      sidecar_path = File.join(impl_dir, "#{token}-pseudocode.md")
      pseudocode_text = if File.file?(sidecar_path)
                          File.read(sidecar_path, encoding: Encoding::UTF_8)
                        else
                          body
                        end
      assert_match(/^\s*testability:\s+"?(unit|integration)"?\s*$/m, body,
                   "#{token}: testability must be unit or integration (no e2e_only surface) for S11")
      assert_includes pseudocode_text, "S11 E2E boundary:",
                      "#{token}: essence_pseudocode must document S11 E2E boundary (Phase H)"
      assert_match(/^\s*e2e_only:\s+false\s*$/m, body,
                   "#{token}: S11 Phase H — s11_phase_h.e2e_only must be false (no UI-only harness in repo)")
      assert_match(/^\s*e2e_only_reason:\s/m, body,
                   "#{token}: S11 Phase H — s11_phase_h.e2e_only_reason required ([PROC-IMPL_CODE_TEST_SYNC] Phase H)")
    end
  end
end
