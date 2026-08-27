# [IMPL-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_FAIL_TEXT_MATCH]
# Summary: NORMALIZE_PERMISSION_BEHAVIOR maps :fail to fail_fast so the first EACCES/EPERM still RAISEs and enumeration stops ([REQ-TREEGREP_PERMISSION_FAIL_TEXT_MATCH]).
# How: S11 E2E boundary: none — library Ruby + Minitest only; :fail alias has no native GUI surface; not e2e_only ([REQ-MODULE_VALIDATION] [PROC-TEST_STRATEGY] [PROC-AGENT_REQ_CHECKLIST] Phase H).

# [IMPL-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]
# How: CONTRACT — thin alias IMPL; CONTROL ensures :fail normalizes before READ_PERMISSION_FAILURE_SOFT? ([IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]); full validator body is FUNCTION VALIDATE_PERMISSION_BEHAVIOR in [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH].
CONTRACT NORMALIZE_PERMISSION_FAIL_ALIAS:
  INPUT: permission_behavior (Symbol or nil from caller API; may be :fail)
  OUTPUT: Canonical strict policy symbol :fail_fast when input is :fail; otherwise pass-through to same normalization as WARN IMPL
  CONTROL: :fail MUST normalize before any READ_PERMISSION_FAILURE_SOFT? check so alias never enables soft skip ([IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH])

# [IMPL-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
# How: Maps to SearchRun.normalize_permission_behavior — :fail → :fail_fast branch then remaining branches in SearchRun (shared with FUNCTION VALIDATE_PERMISSION_BEHAVIOR [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]); validate_permission_behavior! accepts :fail and returns :fail_fast. [IMPL-TREEGREP_PERMISSION_FAIL_TEXT_MATCH]
FUNCTION NORMALIZE_PERMISSION_FAIL_ALIAS(permission_behavior) -> symbol:
  # [IMPL-TREEGREP_PERMISSION_FAIL_TEXT_MATCH]
  # How: NORMALIZE_PERMISSION_FAIL_ALIAS — Layer B active block.
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  IF permission_behavior IS fail THEN RETURN fail_fast END IF
  ELSE apply remaining normalize_permission_behavior branches in SearchRun ([IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH])
END FUNCTION
