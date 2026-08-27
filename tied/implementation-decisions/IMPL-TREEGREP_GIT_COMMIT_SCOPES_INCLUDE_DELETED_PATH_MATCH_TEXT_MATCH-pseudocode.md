# [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH]
# Summary: After the main filesystem walk, optionally yield supplemental absolute paths for repo-relative names in the commit path set that are not regular files on disk, using the same depth, extension, hidden, and symlink gates as traverse; skip when time bounds are active. ContentTextMatch.matches_in_file returns empty hits when there is no regular file at path (deleted/missing) or ENOENT; defers full scan to IMPL-TREEGREP_CONTENT_TEXT_MATCH body ([REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH]).
# S11 E2E boundary: none — EACH_COMMIT_SCOPE_PATH_MISSING_FROM_WORKTREE, TRAVERSE_FOR_SEARCH_POST_COMMIT_MISSING_PATHS (kwargs into supplemental iterator), diff-tree/deleted-path sets with temp repos, and ContentTextMatch.matches_in_file eligibility are Minitest-simulable; no native GUI, window server, WKWebView, Electron shell, or OS file dialog — not e2e_only ([REQ-MODULE_VALIDATION] [PROC-TEST_STRATEGY] [PROC-AGENT_REQ_CHECKLIST] Phase H [REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH]).
# Composition: ORDER — main search_find_each walk completes first; POST — TRAVERSE_FOR_SEARCH_POST_COMMIT_MISSING_PATHS: hub calls EACH_COMMIT_SCOPE_PATH_MISSING_FROM_WORKTREE when emit_missing (include_deleted OR include_renamed per IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH); SHARED DATA — commit_paths_set, git_toplevel, same traverse gate kwargs as walk, including lower_bound and upper_bound from the same normalized after_time/before_time/time_field as TRAVERSE_FILE_TIME_GATE (IMPL-TREEGREP_MODIFIED_TIME_LOWER_BOUND / IMPL-TREEGREP_MODIFIED_TIME_UPPER_BOUND when time_field is :modified); PRE — callback present; collision — supplemental yields must not duplicate in-walk yields ([IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] hub). Phase G — composition test records kwargs into EACH_COMMIT_SCOPE_PATH_MISSING_FROM_WORKTREE ([PROC-IMPL_CODE_TEST_SYNC] Phase G).

# [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH]
# Contract: INPUT emit_missing_worktree_paths (boolean), commit_paths_set (Set), git_toplevel (path), root (expanded search root), follow_symlinks (boolean), min_depth_gate (optional int), max_depth_gate (optional int), include_ext_suffixes (optional list), exclude_ext_suffixes (optional list), include_hidden (boolean), lower_bound (optional time bound), upper_bound (optional time bound), callback block; OUTPUT none; CONTROL yields each eligible abs path at most once; DATA top, rel_git, rel, abs, file_rel, depth, bn. [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH]
PROCEDURE EACH_COMMIT_SCOPE_PATH_MISSING_FROM_WORKTREE(emit_missing_worktree_paths, commit_paths_set, git_toplevel, root, follow_symlinks, min_depth_gate, max_depth_gate, include_ext_suffixes, exclude_ext_suffixes, include_hidden, lower_bound, upper_bound):
  # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH]
  # How: EACH_COMMIT_SCOPE_PATH_MISSING_FROM_WORKTREE implements git scope fragment per REQ.
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  IF NOT emit_missing_worktree_paths OR commit_paths_set IS nil OR git_toplevel IS nil OR no callback THEN RETURN END IF
  top := EXPAND_PATH(git_toplevel)
  # How: Same token set as procedure header — iterate sorted repo-relative names; skip paths that exist as file/dir/symlink (per gates); apply depth/extension/hidden like traverse; skip all supplemental yields when mtime bounds active ([REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH]).
  FOR each rel_git IN SORTED_ARRAY(commit_paths_set):
    rel := DELETE_PREFIX(rel_git, "./")
    abs := EXPAND_PATH(rel with native separators under top)
    IF File.file?(abs) THEN CONTINUE END IF
    IF File.directory?(abs) THEN CONTINUE END IF
    IF NOT follow_symlinks AND File.symlink?(abs) THEN CONTINUE END IF
    file_rel := CANONICAL_RELATIVE_FILE_PATH_FROM_SEARCH_ROOT(abs, root)
    IF file_rel IS nil THEN CONTINUE END IF
    IF min_depth_gate OR max_depth_gate THEN
      depth := FILE_DEPTH_FROM_SEARCH_ROOT(abs, root)
      IF min_depth_gate AND depth < min_depth_gate THEN CONTINUE END IF
      IF max_depth_gate AND depth > max_depth_gate THEN CONTINUE END IF
    END IF
    IF include_ext_suffixes OR exclude_ext_suffixes THEN
      bn := BASENAME(abs)
      IF include_ext_suffixes AND NOT bn ENDS_WITH ANY include_ext_suffixes THEN CONTINUE END IF
      IF exclude_ext_suffixes AND bn ENDS_WITH ANY exclude_ext_suffixes THEN CONTINUE END IF
    END IF
    # [IMPL-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [ARCH-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [REQ-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT]
    # How: Same hidden-segment rule as traverse when include_hidden is false ([REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH]).
    IF NOT include_hidden AND RELATIVE_PATH_HAS_HIDDEN_SEGMENT?(file_rel) THEN CONTINUE END IF
    IF lower_bound OR upper_bound THEN CONTINUE END IF
    YIELD abs
  END FOR

# [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH]
# How: Thin eligibility guard for path-only / deleted-path content queries — non-file or ENOENT → empty Array before delegating body scan; permission soft-fail aligns with [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] ([REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH]).
# [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH]
# How: Cross-IMPL — MATCHES_IN_FILE_BODY implements UTF-8 line scan and regex/literal matching ([REQ-TREEGREP_CONTENT_TEXT_MATCH]); this IMPL documents preconditions only.
# Contract: INPUT path, content_query, content_match_options (case, regex, whole_word, invert_match, max bytes, binary, permission_behavior, ...); OUTPUT hit Array OR nil when invert suppressed OR :unreadable on soft permission; non-file path → empty Array. [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH]
END PROCEDURE
FUNCTION MATCHES_IN_FILE(path, content_query, content_match_options, permission_behavior):
  # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH]
  # How: MATCHES_IN_FILE implements git scope fragment per REQ.
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  IF NOT CONTENT_FILTER_ACTIVE?(content_query) THEN RAISE ArgumentError END IF
  path_str := path AS string
  IF NOT File.file?(path_str) THEN RETURN empty Array END IF
  TRY
    RETURN MATCHES_IN_FILE_BODY(path_str, content_query, content_match_options)
  CATCH Errno::ENOENT
    RETURN empty Array
  CATCH Errno::EACCES OR Errno::EPERM
    IF READ_PERMISSION_FAILURE_SOFT?(permission_behavior) THEN RETURN :unreadable ELSE RAISE END IF
  END TRY
END FUNCTION
