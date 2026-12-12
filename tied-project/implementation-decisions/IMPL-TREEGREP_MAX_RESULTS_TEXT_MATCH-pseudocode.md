# [IMPL-TREEGREP_MAX_RESULTS_TEXT_MATCH] [ARCH-TREEGREP_MAX_RESULTS_TEXT_MATCH] [REQ-TREEGREP_MAX_RESULTS_TEXT_MATCH]
# [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
# Summary: Cap matching-path yields — validate_max_results! before traverse; each_matching_path_after_validating_queries breaks after N yields ([REQ-TREEGREP_MAX_RESULTS_TEXT_MATCH]).
# How: S11 E2E boundary: none — library Ruby + Minitest; not e2e_only ([REQ-MODULE_VALIDATION] [PROC-TEST_STRATEGY] [PROC-AGENT_REQ_CHECKLIST] Phase H).

# [IMPL-TREEGREP_MAX_RESULTS_TEXT_MATCH] [ARCH-TREEGREP_MAX_RESULTS_TEXT_MATCH] [REQ-TREEGREP_MAX_RESULTS_TEXT_MATCH]
# How: nil or positive Integer; zero/negative/non-Integer → InvalidMaxResultsError before I/O. [IMPL-TREEGREP_MAX_RESULTS_TEXT_MATCH]
PROCEDURE VALIDATE_MAX_RESULTS(max_results):
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  IF max_results IS nil THEN RETURN
  END IF
  IF NOT (max_results IS Integer AND max_results > 0) THEN
    RAISE InvalidMaxResultsError
  END IF
END PROCEDURE

# [IMPL-TREEGREP_MAX_RESULTS_TEXT_MATCH] [ARCH-TREEGREP_MAX_RESULTS_TEXT_MATCH] [REQ-TREEGREP_MAX_RESULTS_TEXT_MATCH]
# [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
# How: Full definition lives in IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH essence FUNCTION EACH_MATCHING_PATH_AFTER_VALIDATING_QUERIES — invoke VALIDATE_MAX_RESULTS; LET n := 0; on each yield n := n + 1; IF max_results AND n >= max_results THEN break ([REQ-TREEGREP_MAX_RESULTS_TEXT_MATCH]).
NOTE: EACH_MATCHING_PATH_AFTER_VALIDATING_QUERIES max_results branch — canonical in IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH; this IMPL owns validate contract and REQ pairing.
