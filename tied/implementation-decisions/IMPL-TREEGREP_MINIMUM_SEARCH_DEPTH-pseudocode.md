# [IMPL-TREEGREP_MINIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MINIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MINIMUM_SEARCH_DEPTH]
# Optional min_depth filters regular files by depth from search root; invalid min_depth raises before Find. Composes with [IMPL-TREEGREP_MAXIMUM_SEARCH_DEPTH] max_depth and validate_search_depth_range! when both bounds set and [IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS] / [IMPL-TREEGREP_EXCLUDE_FILE_EXTENSIONS] extension gates and [IMPL-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] include_hidden.
# [IMPL-TREEGREP_MINIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MINIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MINIMUM_SEARCH_DEPTH] How: S11 E2E boundary: none (no native GUI, window server, or OS dialog); min_depth, shared depth metric, and validated-traverse forwarding are library Ruby invocable from Minitest; not e2e_only ([REQ-MODULE_VALIDATION] [PROC-TEST_STRATEGY] [PROC-AGENT_REQ_CHECKLIST] Phase H).
#
# COMPOSITION / ORDERING (cross-IMPL)
# [IMPL-TREEGREP_MINIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MINIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MINIMUM_SEARCH_DEPTH]
# Calls [IMPL-TREEGREP_MAXIMUM_SEARCH_DEPTH] for max_gate and validate_search_depth_range!; exposes file_depth_from_search_root to MAX IMPL and Git paths. Pre: min_gate and max_gate computed before walk. Shared data: expanded_search_root, depth integer, same relative-path metric for min and max. Order: normalized_min_depth! then normalized_max_depth! (companion) then validate_search_depth_range!; per file depth once then gates; then extension then hidden then time/excludes. Post: same as MAX IMPL composed pipeline.
#
# [IMPL-TREEGREP_MINIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MINIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MINIMUM_SEARCH_DEPTH]
# CONTRACT (how): INPUT min_depth (nil | Integer); OUTPUT min_gate (nil or non-negative Integer). Shared depth metric with [IMPL-TREEGREP_MAXIMUM_SEARCH_DEPTH].
#
# class InvalidMinDepthError < StandardError
#   # [IMPL-TREEGREP_MINIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MINIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MINIMUM_SEARCH_DEPTH]
#   # Invalid-value error for negative or non-Integer min_depth.
#
# function normalized_min_depth!(min_depth)
#   # [IMPL-TREEGREP_MINIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MINIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MINIMUM_SEARCH_DEPTH]
#   # INPUT min_depth; OUTPUT nil or non-negative Integer; nil -> nil; Integer and min_depth >= 0 -> min_depth; else raise InvalidMinDepthError.
#
# function file_depth_from_search_root(file_absolute_path, expanded_search_root)
#   # [IMPL-TREEGREP_MINIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MINIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MINIMUM_SEARCH_DEPTH]
#   # [IMPL-TREEGREP_MAXIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MAXIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MAXIMUM_SEARCH_DEPTH]
#   # [IMPL-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [ARCH-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [REQ-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT]
#   # INPUT absolute file path and expanded search root; OUTPUT Integer depth. Uses private helper canonical_relative_file_path_from_search_root (same module) then count '/' segments; rel nil -> 0.
#
# procedure traverse_for_search(..., min_depth: nil, max_depth: nil, include_extensions: nil, exclude_extensions: nil, include_hidden: false, ...)
#   # [IMPL-TREEGREP_MINIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MINIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MINIMUM_SEARCH_DEPTH]
#   # [IMPL-TREEGREP_MAXIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MAXIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MAXIMUM_SEARCH_DEPTH]
#   # [IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_INCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_INCLUDE_FILE_EXTENSIONS]
#   # [IMPL-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_EXCLUDE_FILE_EXTENSIONS]
#   # [IMPL-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [ARCH-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [REQ-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT]
#   # min_gate = normalized_min_depth!(min_depth); max_gate per [IMPL-TREEGREP_MAXIMUM_SEARCH_DEPTH]; validate_search_depth_range!(min_gate, max_gate); FOR each file: IF min_gate OR max_gate THEN depth = file_depth_from_search_root once; skip if depth < min_gate OR depth > max_gate; include then exclude basename gates; hidden path gate unless include_hidden; else time/exclude dirs and callback.
#
# procedure each_commit_scope_path_missing_from_worktree(..., min_depth_gate, max_depth_gate, ...)
#   # [IMPL-TREEGREP_MINIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MINIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MINIMUM_SEARCH_DEPTH]
#   # [IMPL-TREEGREP_MAXIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MAXIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MAXIMUM_SEARCH_DEPTH]
#   # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH]
#   # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH]
#   # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH]
#   # Same depth gates as main walk for commit-only paths not on disk; skip when time bounds active.
