# [IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_INCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_INCLUDE_FILE_EXTENSIONS]
# Summary: Optional include_extensions — normalize to dotted basename suffixes in SearchRoot; allow-list before exclude deny-list (exclusion wins on overlap); hidden gate follows extension gates unless include_hidden ([IMPL-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [IMPL-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT]).
# S11 E2E boundary: none — no native GUI, window server, WKWebView, Electron shell, or OS file dialog; extension gates and validated-traverse / pipeline composition are library Ruby invocable from Minitest; not e2e_only ([REQ-MODULE_VALIDATION] [PROC-TEST_STRATEGY] [PROC-AGENT_REQ_CHECKLIST] Phase H).

# function normalized_extension_suffix_gate(extension_list)
#   # [IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_INCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_INCLUDE_FILE_EXTENSIONS]
#   # [IMPL-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_EXCLUDE_FILE_EXTENSIONS]
#   INPUT: extension_list nil OR false OR array-like of string-like entries; nil/false → OUTPUT nil before Array() (no gate).
#   OUTPUT: nil OR frozen list of dotted suffix strings (e.g. ".rb"); if no valid suffixes remain after normalization return nil.
#   How: If extension_list is falsy (nil/false in Ruby) return nil before Array(); else strip each entry to string; skip blank; ensure leading dot (prepend when absent); skip degenerate "." alone; uniq; freeze.

# function normalized_include_extension_suffixes(include_extensions)
#   # [IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_INCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_INCLUDE_FILE_EXTENSIONS]
#   INPUT: include_extensions (same shape as normalized_extension_suffix_gate).
#   OUTPUT: same as normalized_extension_suffix_gate.
#   How: RETURN normalized_extension_suffix_gate(include_extensions).

# procedure traverse_for_search(..., include_extensions: nil, exclude_extensions: nil, include_hidden: false, ...)
#   # [IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_INCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_INCLUDE_FILE_EXTENSIONS]
#   # [IMPL-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_EXCLUDE_FILE_EXTENSIONS]
#   # [IMPL-TREEGREP_MINIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MINIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MINIMUM_SEARCH_DEPTH]
#   # [IMPL-TREEGREP_MAXIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MAXIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MAXIMUM_SEARCH_DEPTH]
#   # [IMPL-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [ARCH-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [REQ-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT]
#   # How (PRE — cross-IMPL): invoke normalized_exclude_extension_suffixes from [IMPL-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_EXCLUDE_FILE_EXTENSIONS] so both lists share one frozen suffix representation for this walk.
#   PRE: LET include_ext_suffixes := normalized_include_extension_suffixes(include_extensions); LET exclude_ext_suffixes := normalized_exclude_extension_suffixes(exclude_extensions).
#   # How (ORDER — same gates as lines above): after git-scope + depth from [IMPL-TREEGREP_MINIMUM_SEARCH_DEPTH] [IMPL-TREEGREP_MAXIMUM_SEARCH_DEPTH].
#   ORDER for each regular file: IF include_ext_suffixes THEN basename must end_with? at least one suffix; IF exclude_ext_suffixes THEN skip when basename end_with? any excluded suffix (exclude wins when both lists would match the same suffix); THEN hidden segment gate unless include_hidden; then time bounds and match callback per other IMPLs.
#   # How (Git supplemental — same shared DATA as main walk): after depth gates on commit-only paths missing from disk.
#   # [IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_INCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_INCLUDE_FILE_EXTENSIONS] [IMPL-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_EXCLUDE_FILE_EXTENSIONS]
#   # [IMPL-TREEGREP_MINIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MINIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MINIMUM_SEARCH_DEPTH] [IMPL-TREEGREP_MAXIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MAXIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MAXIMUM_SEARCH_DEPTH]
#   # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH]
#   Git supplemental paths missing from worktree: reuse same include_ext_suffixes and exclude_ext_suffixes as the regular walk after the depth and Git-scope gates above.

# procedure traverse_for_search_after_validating_queries(effective_root, filename_query, content_query, ..., include_extensions: nil, exclude_extensions: nil, ...)
#   # [IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_INCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_INCLUDE_FILE_EXTENSIONS]
#   # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
#   How: invoke validate_search_run_queries! then invoke traverse_for_search with identical traverse kwargs including include_extensions and exclude_extensions.
#   # [IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_INCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_INCLUDE_FILE_EXTENSIONS] [IMPL-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
#   COMPOSITION (Phase G [PROC-IMPL_CODE_TEST_SYNC]): search_run_search_root_composition_test.rb — test_validated_traverse_forwards_include_exclude_extension_kwargs; test_each_matching_path_forwards_include_exclude_extensions_to_traverse — assert kwargs reach traverse_for_search unchanged.

# COMPOSITION / COLLISION — Treegrep::SearchRoot traversal ([IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_INCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_INCLUDE_FILE_EXTENSIONS] [IMPL-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_EXCLUDE_FILE_EXTENSIONS])
# How: composed_with IMPL-TREEGREP_EXCLUDE_FILE_EXTENSIONS (shared gate + ordering), IMPL-TREEGREP_MINIMUM_SEARCH_DEPTH, IMPL-TREEGREP_MAXIMUM_SEARCH_DEPTH, IMPL-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT, IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH (validated traverse entry) — shared DATA include_ext_suffixes and exclude_ext_suffixes computed once per traverse_for_search call; PRE depth/Git gates then extension gates then hidden; POST match_callback sees only paths that cleared all composed gates; no duplicate extension normalization paths.
