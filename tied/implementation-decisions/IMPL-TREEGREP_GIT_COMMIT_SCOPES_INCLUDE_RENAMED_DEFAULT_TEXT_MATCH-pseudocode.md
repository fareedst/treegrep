# [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH]
# Summary: VALIDATE_INCLUDE_RENAMED; R/C paths in touched when default-on; post-walk missing paths when include_renamed or include_deleted ([REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH]).
# Contract: INPUT include_renamed, name_status text, include_deleted; OUTPUT boolean or Set; GIT_COMMIT_PATHS_SET_FROM_NAME_STATUS_OUTPUT duplicate MUST match IMPL-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH ([PROC-IMPL_CODE_TEST_SYNC]).
# Composition: IMPL-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH owns canonical GIT_COMMIT_PATHS_SET_FROM_NAME_STATUS_OUTPUT; this IMPL duplicates for R/C semantics traceability; callers IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH + IMPL-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH pass include_renamed into same Ruby helper ([ARCH-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH]). Supplemental walk: PRE main walk finished; POST EACH_COMMIT_SCOPE_PATH_MISSING_FROM_WORKTREE when emit_missing ([IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]).

# [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH]
# How: nil/true→true; false→false; else InvalidSearchRunOptionError — SearchRun.validate_include_renamed! ([REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH]). [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH]
FUNCTION VALIDATE_INCLUDE_RENAMED(include_renamed) -> boolean:
  # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH]
  # How: VALIDATE_INCLUDE_RENAMED implements git scope fragment per REQ.
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  IF include_renamed IS nil OR true THEN RETURN true END IF
  IF include_renamed IS false THEN RETURN false END IF
  RAISE InvalidSearchRunOptionError

# [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH] [IMPL-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH]
# How: IDENTICAL loop to IMPL-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH GIT_COMMIT_PATHS_SET_FROM_NAME_STATUS_OUTPUT — duplicated for traceability; keep aligned ([PROC-IMPL_CODE_TEST_SYNC]). [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH]
END FUNCTION
FUNCTION GIT_COMMIT_PATHS_SET_FROM_NAME_STATUS_OUTPUT(out, include_deleted, include_renamed) -> Set:
  # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH]
  # How: GIT_COMMIT_PATHS_SET_FROM_NAME_STATUS_OUTPUT implements git scope fragment per REQ.
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  touched := empty Set; deleted := empty Set
  FOR each non-empty line IN out.lines:
    parts := split line by tab
    kind := first character of parts[0]
    IF kind IS "D" THEN deleted ADD parts[1] IF non-empty END IF
    ELSE IF kind IS "R" OR "C" THEN
      oldp := parts[1]; newp := parts[2]
      IF include_renamed THEN touched ADD oldp AND newp when non-empty
      ELSE deleted ADD oldp when non-empty; touched ADD newp when non-empty
      END IF
    ELSE IF kind IN ("A", "M", "T", "U") THEN touched ADD parts[1] IF non-empty
    ELSE touched ADD parts[1] IF non-empty
    END IF
  END FOR
  IF include_deleted THEN RETURN touched UNION deleted ELSE RETURN touched MINUS deleted END IF

# [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH] [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH]
# How: emit_missing := include_deleted_flag OR include_renamed_flag; when emit_missing and commit_paths_set active, hub calls EACH_COMMIT_SCOPE_PATH_MISSING_FROM_WORKTREE after walk with same depth/extension/hidden gates ([REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH] [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]). [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH]
END FUNCTION
PROCEDURE TRAVERSE_FOR_SEARCH_commit_scope_supplemental_paths(include_deleted_flag, include_renamed_flag, commit_paths_set, git_toplevel, root):
  # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH]
  # How: TRAVERSE_FOR_SEARCH_commit_scope_supplemental_paths implements git scope fragment per REQ.
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  emit_missing := include_deleted_flag OR include_renamed_flag
  IF NOT emit_missing THEN RETURN END IF
  IF commit_paths_set IS nil THEN RETURN END IF
  CALL EACH_COMMIT_SCOPE_PATH_MISSING_FROM_WORKTREE per hub ordering
END PROCEDURE
