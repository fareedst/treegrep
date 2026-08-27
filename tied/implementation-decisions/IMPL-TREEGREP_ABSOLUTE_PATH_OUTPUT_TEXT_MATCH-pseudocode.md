# [IMPL-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH]
# Summary: VALIDATE_ABSOLUTE_PATHS and MATCH_PATH_FOR_OUTPUT implement display-path normalization; Ruby entry points SearchRun.validate_absolute_paths! and SearchRun.match_path_for_output ([REQ-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH]).

# Composition — callers strip :absolute_paths before SearchRoot; this IMPL owns only validation + display path ([ARCH-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH]).
# ORDER: In each collector, LET absolute_paths := VALIDATE_ABSOLUTE_PATHS(kw.remove(:absolute_paths)) then pass **kw without :absolute_paths into EACH_MATCHING_PATH_AFTER_VALIDATING_QUERIES; per yielded path, LET disp := MATCH_PATH_FOR_OUTPUT(path, effective_root, absolute_paths) ([REQ-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH]).
# Phase G — COLLECTORS_TO_EACH_MATCHING_KWARGS: composition tests wrap SearchRoot.each_matching_path_after_validating_queries; SearchRun.collect_filename_only_text_listing_lines, collect_filename_only_match_records, collect_content_match_hit_records must pass **kw without :absolute_paths ([PROC-IMPL_CODE_TEST_SYNC] Phase G [REQ-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH] search_run_search_root_composition_test.rb).
# Cross-IMPL invoke — IMPL-TREEGREP_JSON_OUTPUT_TEXT_MATCH COLLECT_CONTENT_MATCH_HIT_RECORDS and COLLECT_FILENAME_ONLY_MATCH_RECORDS invoke VALIDATE_ABSOLUTE_PATHS / MATCH_PATH_FOR_OUTPUT after MATCH_TRANSPORT_FOR_EACH_MATCHING_PATH tuple setup ([IMPL-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH]).
# Cross-IMPL invoke — IMPL-TREEGREP_YAML_OUTPUT_TEXT_MATCH SEARCH_MATCHES_FOR_STRUCTURED_OUTPUT delegates to the same COLLECT_* as JSON ([IMPL-TREEGREP_YAML_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_YAML_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH]).
# Cross-IMPL invoke — IMPL-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH COLLECT_CONTENT_MATCH_TEXT_LISTING_LINES and COLLECT_CONTENT_MATCH_HIT_RECORDS share the same strip/validate/display sequence ([IMPL-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [REQ-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH]).
# Cross-IMPL invoke — IMPL-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH COLLECT_FILENAME_ONLY_TEXT_LISTING_LINES appends MATCH_PATH_FOR_OUTPUT per path after EACH_MATCHING_PATH ([IMPL-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH] [REQ-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH]).
# Related — IMPL-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH BUILD_SESSION_SUMMARY_CONTENT copies absolute_paths into output_options for reporting only; it does not call MATCH_PATH_FOR_OUTPUT ([IMPL-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH]).

# Phase H — E2E boundary: No UI-only behavior for this IMPL. Treegrep search output is produced via library APIs (SearchRun / SearchRoot) invocable from Minitest without a window server, native OS menus, or platform dialogs ([PROC-IMPL_CODE_TEST_SYNC] Phase H [PROC-TEST_STRATEGY]). REQ-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH out_of_scope excludes CLI subprocess wiring; composition tests already cover SearchRun→SearchRoot kwargs. Therefore e2e_only applies false and no Phase H E2E test is required for this REQ.

# How: Nil or false → false; true → true; otherwise raise typed error ([REQ-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH]). [IMPL-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH]
FUNCTION VALIDATE_ABSOLUTE_PATHS(flag) -> Boolean:
  # [IMPL-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH]
  # How: VALIDATE_ABSOLUTE_PATHS — Layer B active block.
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  IF flag IS nil OR flag == false THEN
    RETURN false
  END IF
  IF flag == true THEN
    RETURN true
  END IF
  RAISE InvalidAbsolutePathsFlagError WITH message listing accepted true, false, nil and actual got flag
END FUNCTION

# How: Coerce path to string; when absolute_paths false return unchanged string; when true return File.expand_path(s, effective_root) — no File.realpath; propagate stdlib errors from expand ([REQ-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH]). [IMPL-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH]
FUNCTION MATCH_PATH_FOR_OUTPUT(path, effective_root, absolute_paths) -> String:
  # [IMPL-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH]
  # How: MATCH_PATH_FOR_OUTPUT — Layer B active block.
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  LET s := STRING(path)
  IF NOT absolute_paths THEN
    RETURN s
  END IF
  RETURN File.expand_path(s, STRING(effective_root))
END FUNCTION
