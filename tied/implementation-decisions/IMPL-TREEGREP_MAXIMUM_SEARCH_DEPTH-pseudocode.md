# [IMPL-TREEGREP_MAXIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MAXIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MAXIMUM_SEARCH_DEPTH]
# Optional max_depth caps file depth; invalid max_depth or min>max range fails before Find; composes with [IMPL-TREEGREP_MINIMUM_SEARCH_DEPTH] and [IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS] [IMPL-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [IMPL-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT].
# [IMPL-TREEGREP_MAXIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MAXIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MAXIMUM_SEARCH_DEPTH] How: S11 E2E boundary: none (no native GUI, window server, or OS dialog); depth gates, Git supplemental depth, and validated-traverse forwarding are library Ruby invocable from Minitest; not e2e_only ([REQ-MODULE_VALIDATION] [PROC-TEST_STRATEGY] [PROC-AGENT_REQ_CHECKLIST] Phase H).
#
# COMPOSITION / ORDERING (cross-IMPL)
# [IMPL-TREEGREP_MAXIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MAXIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MAXIMUM_SEARCH_DEPTH]
# Depends on [IMPL-TREEGREP_MINIMUM_SEARCH_DEPTH] for min_gate, file_depth_from_search_root, and shared InvalidSearchDepthRangeError story; depends on [IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS] / [IMPL-TREEGREP_EXCLUDE_FILE_EXTENSIONS] / [IMPL-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] after depth. Pre: min_gate and max_gate normalized and validate_search_depth_range! before Find.walk or Git supplemental iterator. Shared data: expanded_search_root, min_depth_gate, max_depth_gate, per-file depth. Order per candidate: depth skip (min then max) then extension basename gates then hidden segment gate then time/exclude-dir (other IMPLs). Post: block receives only paths that passed all composed gates.
#
# [IMPL-TREEGREP_MAXIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MAXIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MAXIMUM_SEARCH_DEPTH]
# CONTRACT (how): INPUT max_depth (nil | Integer); OUTPUT max_gate (nil or non-negative Integer). file_depth_from_search_root defined under [IMPL-TREEGREP_MINIMUM_SEARCH_DEPTH].
#
# class InvalidMaxDepthError < StandardError
#   # [IMPL-TREEGREP_MAXIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MAXIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MAXIMUM_SEARCH_DEPTH]
#   # Invalid-value for negative or non-Integer max_depth.
#
# class InvalidSearchDepthRangeError < StandardError
#   # [IMPL-TREEGREP_MAXIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MAXIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MAXIMUM_SEARCH_DEPTH]
#   # [IMPL-TREEGREP_MINIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MINIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MINIMUM_SEARCH_DEPTH]
#   # Both min_depth and max_depth set and min_depth > max_depth.
#
# function normalized_max_depth!(max_depth)
#   # [IMPL-TREEGREP_MAXIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MAXIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MAXIMUM_SEARCH_DEPTH]
#   # INPUT max_depth; OUTPUT nil or non-negative Integer; nil -> nil; Integer >= 0 -> value; else raise InvalidMaxDepthError.
#
# function validate_search_depth_range!(min_gate, max_gate)
#   # [IMPL-TREEGREP_MAXIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MAXIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MAXIMUM_SEARCH_DEPTH]
#   # [IMPL-TREEGREP_MINIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MINIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MINIMUM_SEARCH_DEPTH]
#   # INPUT min_gate, max_gate; IF both non-nil AND min_gate > max_gate THEN raise InvalidSearchDepthRangeError.
#
# procedure traverse_for_search(..., min_depth: nil, max_depth: nil, include_extensions: nil, exclude_extensions: nil, include_hidden: false, ...)
#   # [IMPL-TREEGREP_MAXIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MAXIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MAXIMUM_SEARCH_DEPTH]
#   # [IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_INCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_INCLUDE_FILE_EXTENSIONS]
#   # [IMPL-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_EXCLUDE_FILE_EXTENSIONS]
#   # [IMPL-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [ARCH-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [REQ-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT]
#   # max_gate = normalized_max_depth!(max_depth); min_gate from companion IMPL; validate_search_depth_range!(min_gate, max_gate); FOR each regular file from walk: depth = file_depth_from_search_root (see [IMPL-TREEGREP_MINIMUM_SEARCH_DEPTH]); IF max_gate AND depth > max_gate THEN skip; ELSE extension and hidden gates per companion IMPLs.
#
# procedure each_commit_scope_path_missing_from_worktree(..., min_depth_gate, max_depth_gate, ...)
#   # [IMPL-TREEGREP_MAXIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MAXIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MAXIMUM_SEARCH_DEPTH]
#   # [IMPL-TREEGREP_MINIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MINIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MINIMUM_SEARCH_DEPTH]
#   # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH]
#   # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH]
#   # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH]
#   # After main walk, Git commit-set paths missing from worktree: IF min_depth_gate OR max_depth_gate THEN depth = file_depth_from_search_root(abs, root); skip if too shallow or too deep; THEN extension/hidden gates; IF time bounds active THEN skip (no working-tree mtime for missing paths).
