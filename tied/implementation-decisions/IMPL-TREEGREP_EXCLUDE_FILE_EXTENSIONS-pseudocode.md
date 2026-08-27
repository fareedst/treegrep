# [IMPL-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_EXCLUDE_FILE_EXTENSIONS]
# Summary: Optional exclude_extensions — shared normalization with [IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS]; deny-list runs after include allow-list so the same basename suffix is excluded when both lists match; hidden gate follows extension gates unless include_hidden ([IMPL-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT]).
# S11 E2E boundary: none — no native GUI, window server, WKWebView, Electron shell, or OS file dialog; extension gates and validated-traverse / pipeline composition are library Ruby invocable from Minitest; not e2e_only ([REQ-MODULE_VALIDATION] [PROC-TEST_STRATEGY] [PROC-AGENT_REQ_CHECKLIST] Phase H).

# function normalized_extension_suffix_gate(extension_list)
#   # [IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_INCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_INCLUDE_FILE_EXTENSIONS]
#   # [IMPL-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_EXCLUDE_FILE_EXTENSIONS]
#   INPUT: extension_list nil OR false OR array-like of string-like entries; nil/false → OUTPUT nil before Array() (no gate).
#   OUTPUT: nil OR frozen list of dotted suffix strings; if no valid suffixes remain after normalization return nil.
#   How: Same as normalized_extension_suffix_gate under [IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS] — falsy (nil/false) → nil before Array(); else strip, leading dot, skip blank and lone ".", uniq, freeze.

# function normalized_exclude_extension_suffixes(exclude_extensions)
#   # [IMPL-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_EXCLUDE_FILE_EXTENSIONS]
#   INPUT: exclude_extensions (same shape as normalized_extension_suffix_gate).
#   OUTPUT: same as normalized_extension_suffix_gate.
#   How: RETURN normalized_extension_suffix_gate(exclude_extensions).

# procedure traverse_for_search(..., include_extensions: nil, exclude_extensions: nil, include_hidden: false, ...)
#   # [IMPL-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_EXCLUDE_FILE_EXTENSIONS]
#   # [IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_INCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_INCLUDE_FILE_EXTENSIONS]
#   # [IMPL-TREEGREP_MINIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MINIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MINIMUM_SEARCH_DEPTH]
#   # [IMPL-TREEGREP_MAXIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MAXIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MAXIMUM_SEARCH_DEPTH]
#   # [IMPL-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [ARCH-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [REQ-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT]
#   # How (PRE — cross-IMPL): invoke normalized_include_extension_suffixes from [IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_INCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_INCLUDE_FILE_EXTENSIONS] before deny-list so allow-list and deny-list share one walk.
#   PRE: LET include_ext_suffixes := normalized_include_extension_suffixes(include_extensions); LET exclude_ext_suffixes := normalized_exclude_extension_suffixes(exclude_extensions).
#   # How (ORDER — same gates as lines above): after git-scope + depth from [IMPL-TREEGREP_MINIMUM_SEARCH_DEPTH] [IMPL-TREEGREP_MAXIMUM_SEARCH_DEPTH].
#   ORDER for each regular file: apply include allow-list then exclude deny-list so exclusion wins on overlap; THEN hidden segment gate unless include_hidden; then time bounds and callback per other IMPLs.
#   # How (Git supplemental — same shared DATA as main walk): after depth gates on commit-only paths missing from disk.
#   # [IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_INCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_INCLUDE_FILE_EXTENSIONS] [IMPL-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_EXCLUDE_FILE_EXTENSIONS]
#   # [IMPL-TREEGREP_MINIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MINIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MINIMUM_SEARCH_DEPTH] [IMPL-TREEGREP_MAXIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MAXIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MAXIMUM_SEARCH_DEPTH]
#   # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH]
#   Git supplemental paths missing from worktree: same include_ext_suffixes and exclude_ext_suffixes and ordering as the regular walk after the depth and Git-scope gates above.

# procedure traverse_for_search_after_validating_queries(..., exclude_extensions: nil, include_extensions: nil, ...)
#   # [IMPL-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_EXCLUDE_FILE_EXTENSIONS]
#   # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
#   How: invoke validate_search_run_queries! then invoke traverse_for_search with identical traverse kwargs including exclude_extensions and include_extensions.

# COMPOSITION / COLLISION — Treegrep::SearchRoot traversal ([IMPL-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_INCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_INCLUDE_FILE_EXTENSIONS])
# How: composed_with IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS (shared gate + include-before-exclude ordering), IMPL-TREEGREP_MINIMUM_SEARCH_DEPTH, IMPL-TREEGREP_MAXIMUM_SEARCH_DEPTH, IMPL-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT, IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH — shared DATA include_ext_suffixes and exclude_ext_suffixes per traverse_for_search call; PRE depth/Git then extension pair then hidden; POST match_callback only for paths clearing all gates; exclude gate never re-normalizes without include companion in the same procedure.
