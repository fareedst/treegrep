# [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]
# Summary: SILENT_SKIP uses the same soft-read rescues as WARN for EACCES/EPERM but never APPENDs to unreadable_skipped; FORMAT_UNREADABLE_FILE_WARNINGS stays absent when the collector is empty.
# How: S11 E2E boundary: none — library Ruby + Minitest only; not e2e_only ([REQ-MODULE_VALIDATION] [PROC-TEST_STRATEGY] [PROC-AGENT_REQ_CHECKLIST] Phase H).

# [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
# How: Explicit CONTRACT for this IMPL; mirrors WARN flow while making SILENT_SKIP I/O and control obligations concrete in this detail.
CONTRACT SILENT_SKIP_PERMISSION_POLICY:
  INPUT: permission_behavior; path; optional unreadable_skipped collector; time_field; content_query/options
  OUTPUT: strict paths RAISE EACCES/EPERM; soft paths return unreadable_sentinel or skip file; silent_skip never appends warning path
  DATA: unreadable_sentinel; unreadable_skipped collector (optional); normalized permission symbol
  CONTROL: WARN owns FORMAT_UNREADABLE_FILE_WARNINGS/EACH_MATCHING_PATH/TRAVERSE_ENTRY definitions; this IMPL defines silent-skip deltas and must preserve WARN ordering

# [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
# How: CONTRACT + composition — INPUT/OUTPUT/DATA/CONTROL mirror WARN flow for soft reads; OUTPUT never APPENDs on silent_skip; DATA shares unreadable_sentinel with [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]. ORDER: WARN essence owns FORMAT_UNREADABLE_FILE_WARNINGS, EACH_MATCHING_PATH_WITH_PERMISSION, TRAVERSE_FOR_SEARCH_ENTRY_SEARCHRUN_VALIDATE; this IMPL documents silent_skip deltas, READ_PERMISSION_FAILURE_SOFT?, and TRAVERSE_FILE_TIME_GATE_WITH_SILENT_SKIP naming only ([PROC-IMPL_PSEUDOCODE_TOKENS]).

# [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [IMPL-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_FAIL_TEXT_MATCH]
# How: Documentary slice of shared SearchRun.validate_permission_behavior! — production chains invoke NORMALIZE_PERMISSION_FAIL_ALIAS ([IMPL-TREEGREP_PERMISSION_FAIL_TEXT_MATCH]) then accepts silent_skip alongside fail_fast and warn_and_continue; else InvalidPermissionBehaviorError. [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]
FUNCTION VALIDATE_PERMISSION_BEHAVIOR_WITH_SILENT(permission_behavior) -> symbol:
  # [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]
  # How: VALIDATE_PERMISSION_BEHAVIOR_WITH_SILENT — Layer B active block.
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  IF permission_behavior IS absent OR nil THEN RETURN fail_fast END IF
  IF permission_behavior IS fail_fast OR warn_and_continue OR silent_skip THEN RETURN permission_behavior END IF
  RAISE InvalidPermissionBehaviorError
END FUNCTION

# [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]
# How: READ_PERMISSION_FAILURE_SOFT? true for warn_and_continue and silent_skip — maps to SearchRun.read_permission_failure_soft?. [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]
FUNCTION READ_PERMISSION_FAILURE_SOFT?(permission_behavior) -> boolean:
  # [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]
  # How: READ_PERMISSION_FAILURE_SOFT — Layer B active block.
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  RETURN true IF permission_behavior IS warn_and_continue OR silent_skip
  RETURN false
END FUNCTION

# [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
# How: Cross-IMPL — invoke READ_PERMISSION_FAILURE_SOFT? ([IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]); on EACCES/EPERM during content read, IF soft THEN RETURN unreadable_sentinel ELSE PROPAGATE — maps to ContentTextMatch.matches_in_file rescue.
FUNCTION MATCHES_IN_FILE_SOFT_READ(path, content_query, options, permission_behavior) -> list or absent or unreadable_sentinel:
  # [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]
  # How: MATCHES_IN_FILE_SOFT_READ — Layer B active block.
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  TRY RETURN MATCHES_IN_FILE_BODY(...)
  CATCH EACCES OR EPERM:
    IF READ_PERMISSION_FAILURE_SOFT?(permission_behavior) THEN RETURN unreadable_sentinel END IF
    RAISE
  END TRY
END FUNCTION

# [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH]
# How: On unreadable_sentinel APPEND path ONLY IF warn_and_continue; IF silent_skip omit APPEND — maps to SearchMatch.record_unreadable_skip_and_false!. [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]
PROCEDURE RECORD_SKIP_OR_CONTINUE_AFTER_CONTENT_SENTINEL(path, permission_behavior, unreadable_skipped):
  # [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]
  # How: RECORD_SKIP_OR_CONTINUE_AFTER_CONTENT_SENTINEL — Layer B active block.
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  IF permission_behavior IS warn_and_continue THEN APPEND path TO unreadable_skipped END IF
  RETURN false for path match continuation
END PROCEDURE

# [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [IMPL-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [IMPL-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [IMPL-TREEGREP_CREATED_TIME_BOUNDS] [ARCH-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [ARCH-TREEGREP_CREATED_TIME_BOUNDS] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [REQ-TREEGREP_CREATED_TIME_BOUNDS]
# How: Time metadata TRY/CATCH — IF warn_and_continue APPEND path and SKIP file; IF silent_skip SKIP file without APPEND; ELSE RAISE — maps to SearchRoot.traverse_for_search time-metadata branch. Composition — ORDER: same traverse file branch as [IMPL-TREEGREP_MODIFIED_TIME_LOWER_BOUND]; invoke file_time_for_search_bounds!(path, time_field) via [IMPL-TREEGREP_CREATED_TIME_BOUNDS] before lower/upper compares; shared DATA path, unreadable_skipped, permission_behavior; PRE: permission_behavior validated in TRAVERSE_FOR_SEARCH_ENTRY_SEARCHRUN_VALIDATE ([IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]). [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]
PROCEDURE TRAVERSE_FILE_TIME_GATE_WITH_SILENT_SKIP(path, time_field, permission_behavior, unreadable_skipped):
  # [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]
  # How: TRAVERSE_FILE_TIME_GATE_WITH_SILENT_SKIP — Layer B active block.
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  TRY LET t := file_time_for_search_bounds!(path, time_field)
  CATCH EACCES OR EPERM:
    IF permission_behavior IS warn_and_continue THEN APPEND path TO unreadable_skipped; SKIP TO next file END IF
    IF permission_behavior IS silent_skip THEN SKIP TO next file END IF
    RAISE
  END TRY
  # How: same token set as preceding TRAVERSE_FILE_TIME_GATE_WITH_SILENT_SKIP header — POST TRY, apply shared lower/upper interval compares from [IMPL-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [IMPL-TREEGREP_MODIFIED_TIME_UPPER_BOUND] to t ([PROC-IMPL_PSEUDOCODE_TOKENS] composition).
  APPLY lower/upper bounds to t
END PROCEDURE
