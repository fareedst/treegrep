# [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]
# Summary: :specific_commit branch — VERIFY_COMMIT_OID then diff-tree -M --name-status; set math via GIT_COMMIT_PATHS_SET_FROM_NAME_STATUS_OUTPUT(include_deleted, include_renamed); TRAVERSE gate per hub ([REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]).
# Contract: INPUT git_scope, commit_ref, search_root_expanded, walk paths, include_deleted, include_renamed; OUTPUT (Set, toplevel) and gated callbacks; DATA specific_commit_set, rel_git, oid; CONTROL validate ref before diff-tree then membership gate before sibling gates ([REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]).
# Composition: ORDER SearchRun.validate_git_scope! then TRAVERSE_FOR_SEARCH loads set; SHARED DATA (specific_commit_set, git_toplevel); PRE symlink/file skip per hub; POST Git gate then depth/extension/hidden/time/permission ([IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]). Cross-IMPL: GIT_COMMIT_PATHS_SET_FROM_NAME_STATUS_OUTPUT from IMPL-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH + IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH.
# Phase G [PROC-IMPL_CODE_TEST_SYNC]: TRAVERSE_FOR_SEARCH_ENTRY_GIT_SCOPE_VALIDATE — traverse_for_search passes git_scope, commit_ref, commit_range to SearchRun.validate_git_scope! before GIT_SPECIFIC_COMMIT_RELATIVE_PATHS_SET ([IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] search_root.rb; composition test test_traverse_for_search_delegates_git_scope_kwargs_to_search_run_validate_specific_commit_REQ_TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH).
# S11 E2E boundary: none — git rev-parse, diff-tree, and validate_git_scope! with temp repos are Minitest-simulable; no native GUI, window server, WKWebView, Electron shell, or OS file dialog — not e2e_only ([REQ-MODULE_VALIDATION] [PROC-TEST_STRATEGY] [PROC-AGENT_REQ_CHECKLIST] Phase H [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]).

# [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]
# How: :specific_commit requires non-empty STRIP(commit_ref) → RAISE MissingGitCommitRefError; full VALIDATE_GIT_SCOPE is canonical in IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH ([REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]).
BRANCH specific_commit_validation:
  IF git_scope IS :specific_commit AND STRIP(commit_ref) IS EMPTY THEN RAISE MissingGitCommitRefError END IF

# [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]
# How: git -C top rev-parse --verify "ref^{commit}"; non-success → InvalidGitCommitRefError with stderr or default message ([REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]). [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]
FUNCTION VERIFY_COMMIT_OID(top, commit_ref) -> oid_string:
  # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]
  # How: VERIFY_COMMIT_OID implements git scope fragment per REQ.
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  CALL git -C top rev-parse --verify (STRIP(commit_ref) + "^{commit}")
  RAISE InvalidGitCommitRefError ON non-success OR empty oid
  RETURN oid stripped

# [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]
# How: diff-tree --root -M --no-commit-id --name-status -r oid; -M for R/C lines; non-success → InvalidGitCommitRefError ([REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH] [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH]). [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]
END FUNCTION
FUNCTION GIT_SPECIFIC_COMMIT_RELATIVE_PATHS_SET(search_root_expanded, commit_ref, include_deleted, include_renamed) -> (Set, toplevel_path):
  # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]
  # How: GIT_SPECIFIC_COMMIT_RELATIVE_PATHS_SET implements git scope fragment per REQ.
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  top := GIT_REPOSITORY_TOPLEVEL(search_root_expanded)  # CALL IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH
  oid := VERIFY_COMMIT_OID(top, commit_ref)
  CALL git -C top diff-tree --root -M --no-commit-id --name-status -r oid
  RAISE InvalidGitCommitRefError ON diff-tree non-success
  set := GIT_COMMIT_PATHS_SET_FROM_NAME_STATUS_OUTPUT(stdout, include_deleted, include_renamed)  # CALL IMPL-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH + IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH
  RETURN (set, top)

# [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]
# How: Identical algorithm to hub IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH GIT_PATH_RELATIVE_TO_TOPLEVEL ([IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]). [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]
END FUNCTION
FUNCTION GIT_PATH_RELATIVE_TO_TOPLEVEL(path, toplevel_expanded) -> string or nil:
  # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]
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

# [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]
# How: Fragment — full ordering in hub TRAVERSE_FOR_SEARCH; pass include_deleted_flag and include_renamed_flag into GIT_SPECIFIC_COMMIT_RELATIVE_PATHS_SET ([IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]). [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]
END FUNCTION
PROCEDURE TRAVERSE_FOR_SEARCH_specific_commit_fragment(git_scope_n, root, commit_ref, include_deleted_flag, include_renamed_flag):
  # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]
  # How: TRAVERSE_FOR_SEARCH_specific_commit_fragment implements git scope fragment per REQ.
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  IF git_scope_n IS :specific_commit THEN
    (specific_commit_set, git_toplevel) := GIT_SPECIFIC_COMMIT_RELATIVE_PATHS_SET(root, STRIP(commit_ref), include_deleted_flag, include_renamed_flag)
  END IF
  FOR each file path FROM walk:
    IF specific_commit_set IS NOT nil THEN
      rel_git := GIT_PATH_RELATIVE_TO_TOPLEVEL(path, git_toplevel)
      CONTINUE IF rel_git IS nil OR NOT specific_commit_set.contains(rel_git)
    END IF
    APPLY subsequent traverse gates per hub
END PROCEDURE
