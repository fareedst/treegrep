# [IMPL-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [ARCH-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [REQ-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT]
# [IMPL-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [ARCH-TREEGREP_INCLUDE_HIDDEN_FILES] [REQ-TREEGREP_INCLUDE_HIDDEN_FILES]
# Summary: Default include_hidden false — dot-segment directory prune and file skip; include_hidden true bypasses only the hidden gate; other gates unchanged ([REQ-TREEGREP_INCLUDE_HIDDEN_FILES]).
# S11 E2E boundary: none — no native GUI, window server, WKWebView, Electron shell, or OS file dialog; hidden-path gates and git supplemental paths are library Ruby invocable from Minitest; not e2e_only ([REQ-MODULE_VALIDATION] [PROC-TEST_STRATEGY] [PROC-AGENT_REQ_CHECKLIST] Phase H).
#
# COMPOSITION — ordering, shared data, pre/post ([PROC-IMPL_PSEUDOCODE_TOKENS])
# How: composed_with IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS, IMPL-TREEGREP_EXCLUDE_FILE_EXTENSIONS, IMPL-TREEGREP_MINIMUM_SEARCH_DEPTH, IMPL-TREEGREP_MAXIMUM_SEARCH_DEPTH, IMPL-TREEGREP_EXCLUDE_DIRECTORY_EXACT_NAME, IMPL-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_PATH, IMPL-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX, IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH, IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH, IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH — single traverse_for_search coordinates all gates.
# PRE: min/max depth and extension suffix lists normalized before Find.walk; invalid depth range raises before traversal (companion IMPLs).
# SHARED_DATA: include_hidden; expanded search root; frozen include_ext_suffixes / exclude_ext_suffixes per walk; relative_path_has_hidden_segment?; canonical_relative_file_path_from_search_root.
# POST: match_callback receives only regular file paths that cleared git (when scoped), depth, extension pair, hidden segment, time, and permission gates.
#
# function canonical_relative_file_path_from_search_root(file_abs, root)
#   # [IMPL-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [ARCH-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [REQ-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [ARCH-TREEGREP_INCLUDE_HIDDEN_FILES] [REQ-TREEGREP_INCLUDE_HIDDEN_FILES]
#   # How: relative_path_from root, canonical_relative_path_string; rescue ArgumentError -> nil.
#   INPUT: file_abs (absolute path); root (expanded search root absolute path).
#   OUTPUT: relative path string for hidden check, or nil if not under root (ArgumentError from Pathname.relative_path_from).
#   # [IMPL-TREEGREP_MINIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MINIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MINIMUM_SEARCH_DEPTH]
#   # How: cross-IMPL — same helper supplies file_rel for file_depth_from_search_root (depth IMPL); no duplicate relative-path logic.
#
# function relative_path_has_hidden_segment?(rel_str)
#   # [IMPL-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [ARCH-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [REQ-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [ARCH-TREEGREP_INCLUDE_HIDDEN_FILES] [REQ-TREEGREP_INCLUDE_HIDDEN_FILES]
#   # How: Split on /; any segment start_with?('.') and not '.' or '..' -> true; nil, empty, or rel '.' -> false.
#   INPUT: rel_str (nil or relative path string with forward slashes).
#   OUTPUT: boolean — true if any path segment starts with '.' and is not '.' or '..'.
#
# procedure traverse_for_search(..., include_hidden: false, ...)
#   # [IMPL-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [ARCH-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [REQ-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [ARCH-TREEGREP_INCLUDE_HIDDEN_FILES] [REQ-TREEGREP_INCLUDE_HIDDEN_FILES]
#   # How: main Find walk — directory and file branches.
#   # [IMPL-TREEGREP_EXCLUDE_DIRECTORY_EXACT_NAME] [ARCH-TREEGREP_EXCLUDE_DIRECTORY_EXACT_NAME] [REQ-TREEGREP_EXCLUDE_DIRECTORY_EXACT_NAME]
#   # [IMPL-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_PATH] [ARCH-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_PATH] [REQ-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_PATH]
#   # [IMPL-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX] [ARCH-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX] [REQ-TREEGREP_EXCLUDE_DIRECTORY_RELATIVE_REGEX]
#   # How: DATA — rel from directory_relative_to_search_root(path, root) on directories; shared with exclude-dir IMPLs.
#   # How: ORDER (directory) — hidden Find.prune first when !include_hidden && rel && relative_path_has_hidden_segment?(rel); then exclude_dir_names / exclude_dir_relative_paths / exclude_dir_relative_path_regexes Find.prune.
#   # [IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_INCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_INCLUDE_FILE_EXTENSIONS]
#   # [IMPL-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_EXCLUDE_FILE_EXTENSIONS]
#   # [IMPL-TREEGREP_MINIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MINIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MINIMUM_SEARCH_DEPTH]
#   # [IMPL-TREEGREP_MAXIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MAXIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MAXIMUM_SEARCH_DEPTH]
#   # How: ORDER (file) — git scope when active; depth; include then exclude basename suffix; hidden skip unless include_hidden; time bounds and callback per other IMPLs.
#
# procedure each_commit_scope_path_missing_from_worktree(..., include_hidden, min_depth_gate, max_depth_gate, include_ext_suffixes, exclude_ext_suffixes, lower_bound, upper_bound, ...)
#   # [IMPL-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [ARCH-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [REQ-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [ARCH-TREEGREP_INCLUDE_HIDDEN_FILES] [REQ-TREEGREP_INCLUDE_HIDDEN_FILES]
#   # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH]
#   # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH]
#   # [IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_INCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_INCLUDE_FILE_EXTENSIONS]
#   # [IMPL-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_EXCLUDE_FILE_EXTENSIONS]
#   # [IMPL-TREEGREP_MINIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MINIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MINIMUM_SEARCH_DEPTH]
#   # [IMPL-TREEGREP_MAXIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MAXIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MAXIMUM_SEARCH_DEPTH]
#   # How: cross-IMPL — after main walk, when specific_commit or commit_range with include_deleted or include_renamed; yield missing-worktree absolute paths; reuse depth, extension, hidden gates in same order as regular files; skip when lower_bound or upper_bound (no working-tree mtime for missing paths). Unless include_hidden, skip when file_rel && relative_path_has_hidden_segment?(file_rel).
