# [IMPL-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH]
# Summary: VALIDATE_INCLUDE_DELETED for commit scopes; GIT_COMMIT_PATHS_SET_FROM_NAME_STATUS_OUTPUT subtracts deleted/rename-source paths unless include_deleted ([REQ-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH]).
# Composition: INPUT name-status text from IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH (diff-tree) or IMPL-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH (git log); SHARED DATA touched/deleted Sets; ORDERING full parse then union or minus; POST Set passed to hub traverse gate ([IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]).

# [IMPL-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH]
# How: Duplicate of hub IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH VALIDATE_INCLUDE_DELETED — keep identical ([PROC-IMPL_CODE_TEST_SYNC]). [IMPL-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH]
FUNCTION VALIDATE_INCLUDE_DELETED(include_deleted) -> boolean:
  # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH]
  # How: VALIDATE_INCLUDE_DELETED implements git scope fragment per REQ.
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  IF include_deleted IS nil OR false THEN RETURN false END IF
  IF include_deleted IS true THEN RETURN true END IF
  RAISE InvalidSearchRunOptionError

# [IMPL-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH] [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH]
# How: invoke semantics — aggregates name-status from diff-tree (IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH) or git log (IMPL-TREEGREP_GIT_COMMIT_RANGE_SCOPE_TEXT_MATCH); R/C branching defers to include_renamed per IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH; touched ± deleted per include_deleted. [IMPL-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH]
END FUNCTION
FUNCTION GIT_COMMIT_PATHS_SET_FROM_NAME_STATUS_OUTPUT(out, include_deleted, include_renamed) -> Set:
  # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH]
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

# [IMPL-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH] [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH]
# How: TRAVERSE entry — only :specific_commit / :commit_range validate include_deleted kwarg; see hub TRAVERSE_FOR_SEARCH ([IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]). [IMPL-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH]
END FUNCTION
PROCEDURE TRAVERSE_FOR_SEARCH_COMMIT_INCLUDE_DELETED_HOOK(git_scope_n, include_deleted):
  # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH]
  # How: TRAVERSE_FOR_SEARCH_COMMIT_INCLUDE_DELETED_HOOK implements git scope fragment per REQ.
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  IF git_scope_n IN (:specific_commit, :commit_range) THEN RETURN VALIDATE_INCLUDE_DELETED(include_deleted) END IF
  RETURN false
END PROCEDURE
