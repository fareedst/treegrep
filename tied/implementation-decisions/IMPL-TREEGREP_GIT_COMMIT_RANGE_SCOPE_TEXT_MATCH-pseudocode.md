# [IMPL-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH]
# Summary: :commit_range — git log --name-status over rev range; GIT_COMMIT_PATHS_SET_FROM_NAME_STATUS_OUTPUT(include_deleted, include_renamed); InvalidGitCommitRangeError on log failure ([REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH]).
# Phase G [PROC-IMPL_CODE_TEST_SYNC]: TRAVERSE_FOR_SEARCH_ENTRY_GIT_SCOPE_VALIDATE + STRIP(commit_range)→GIT_COMMIT_RANGE_RELATIVE_PATHS_SET — search_run_search_root_composition_test.rb test_traverse_for_search_delegates_*_commit_range_* and test_traverse_for_search_passes_stripped_commit_range_* ([IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]).
# S11 E2E boundary: none — git log --name-status, validate_git_scope!, Open3 + temp repos are Minitest-simulable; no native GUI, window server, WKWebView, Electron shell, or OS file dialog — not e2e_only ([REQ-MODULE_VALIDATION] [PROC-TEST_STRATEGY] [PROC-AGENT_REQ_CHECKLIST] Phase H [REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH]).

# [IMPL-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH]
# Contract (fragment IMPL; full TRAVERSE INPUT/OUTPUT/DATA/CONTROL in IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH):
# INPUT: search_root_expanded, commit_range string, include_deleted, include_renamed; walk paths from hub depth-first walk
# OUTPUT: (commit_range_set Set, git_toplevel) from GIT_COMMIT_RANGE_RELATIVE_PATHS_SET; per candidate file rel_git forward-slash string or nil
# DATA: commit_range_set, git_toplevel, rel_git
# CONTROL: Membership gate before min_depth, max_depth, extensions, hidden, time_bounds, permission_behavior ([IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH])

# [IMPL-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH]
# How: Empty STRIP(commit_range) → MissingGitCommitRangeError; full VALIDATE_GIT_SCOPE in hub IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH ([REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH]).
BRANCH commit_range_validation:
  IF git_scope IS :commit_range AND STRIP(commit_range) IS EMPTY THEN RAISE MissingGitCommitRangeError END IF

# [IMPL-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH]
# How: git -C top log --pretty=format: --name-status [-- commit_range_token] when range starts with "-"; non-success → InvalidGitCommitRangeError ([REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH]).
# Composition: PRE GIT_REPOSITORY_TOPLEVEL ([IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]); POST stdout → GIT_COMMIT_PATHS_SET_FROM_NAME_STATUS_OUTPUT with include_deleted/include_renamed ([IMPL-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH] [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH]); collision — same name-status aggregation as diff-tree path in IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH, different git subcommand ([REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH]). [IMPL-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH]
FUNCTION GIT_COMMIT_RANGE_RELATIVE_PATHS_SET(search_root_expanded, commit_range, include_deleted, include_renamed) -> (Set, toplevel_path):
  # [IMPL-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH]
  # How: GIT_COMMIT_RANGE_RELATIVE_PATHS_SET implements git scope fragment per REQ.
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  top := GIT_REPOSITORY_TOPLEVEL(search_root_expanded)
  cr := STRIP(commit_range)
  BUILD cmd := git -C top log --pretty=format: --name-status
  IF cr starts_with "-" THEN APPEND -- THEN APPEND cr ELSE APPEND cr END IF
  CALL cmd
  RAISE InvalidGitCommitRangeError ON git exit non-success
  set := GIT_COMMIT_PATHS_SET_FROM_NAME_STATUS_OUTPUT(stdout, include_deleted, include_renamed)  # CALL IMPL-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH
  RETURN (set, top)

# [IMPL-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH]
# How: Same as hub GIT_PATH_RELATIVE_TO_TOPLEVEL ([IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]). [IMPL-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH]
END FUNCTION
FUNCTION GIT_PATH_RELATIVE_TO_TOPLEVEL(path, toplevel_expanded) -> string or nil:
  # [IMPL-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH]
  # How: GIT_PATH_RELATIVE_TO_TOPLEVEL implements git scope fragment per REQ.
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  (expand path and toplevel; relative_path_from; cleanpath; reject .. prefix; forward slashes; ArgumentError → nil)

# [IMPL-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH]
# How: Hub TRAVERSE_FOR_SEARCH passes include_renamed_flag; fragment shows commit_range_set gate only ([IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]). [IMPL-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH]
END FUNCTION
PROCEDURE TRAVERSE_FOR_SEARCH_commit_range_fragment(git_scope_n, root, commit_range, include_deleted_flag, include_renamed_flag):
  # [IMPL-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH]
  # How: TRAVERSE_FOR_SEARCH_commit_range_fragment implements git scope fragment per REQ.
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  IF git_scope_n IS :commit_range THEN
    (commit_range_set, git_toplevel) := GIT_COMMIT_RANGE_RELATIVE_PATHS_SET(root, STRIP(commit_range), include_deleted_flag, include_renamed_flag)
  END IF
  FOR each file path FROM walk:
    IF commit_range_set IS NOT nil THEN
      # How: Same membership gate pattern as hub TRAVERSE_FOR_SEARCH commit_range_set branch ([IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]).
      rel_git := GIT_PATH_RELATIVE_TO_TOPLEVEL(path, git_toplevel)
      CONTINUE IF rel_git IS nil OR NOT commit_range_set.contains(rel_git)
    END IF
    APPLY subsequent traverse gates per hub
END PROCEDURE
