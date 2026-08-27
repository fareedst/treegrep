# [IMPL-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH]
# Summary: VALIDATE_SORT_RESULTS; strip :sort_results before SearchRoot; APPLY_SORT_RESULTS when :path ([REQ-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH]).

# [IMPL-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [IMPL-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH] [IMPL-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH]
# How: nil → nil; :path → :path; :modified → :modified; :created → :created; else InvalidSortResultsError ([REQ-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH]). [IMPL-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH]
FUNCTION VALIDATE_SORT_RESULTS(sort_results) -> Symbol or nil:
  # [IMPL-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH]
  # How: VALIDATE_SORT_RESULTS — Layer B active block.
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  ...

# [IMPL-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [IMPL-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH] [IMPL-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH]
# How: nil → same array; :path → path then line_number; :modified → mtime keys; :created → birthtime keys ([REQ-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH]). [IMPL-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH]
END FUNCTION
FUNCTION APPLY_SORT_RESULTS_TO_MATCH_RECORDS(records, sort_results) -> Array:
  # [IMPL-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH]
  # How: APPLY_SORT_RESULTS_TO_MATCH_RECORDS — Layer B active block.
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  ...

# [IMPL-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [IMPL-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH]
# How: kwargs delete :sort_results; uniq lines then SORT_FILENAME_LISTING_LINES ([REQ-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH]). [IMPL-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH]
END FUNCTION
FUNCTION COLLECT_FILENAME_ONLY_TEXT_LISTING_LINES(...):
  # [IMPL-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH]
  # How: COLLECT_FILENAME_ONLY_TEXT_LISTING_LINES — Layer B active block.
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  ...

# [IMPL-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH]
# How: kwargs delete :sort_results; COLLECT_FILENAME_ONLY_MATCH_RECORDS body ends with APPLY_SORT_RESULTS_TO_MATCH_RECORDS ([REQ-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH]). [IMPL-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH]
END FUNCTION
FUNCTION COLLECT_FILENAME_ONLY_MATCH_RECORDS(...):
  # [IMPL-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH]
  # How: COLLECT_FILENAME_ONLY_MATCH_RECORDS — Layer B active block.
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  ...

# [IMPL-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH]
# How: kwargs delete :sort_results; COLLECT_CONTENT_MATCH_HIT_RECORDS ends with APPLY_SORT_RESULTS_TO_MATCH_RECORDS ([REQ-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH]). [IMPL-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH]
END FUNCTION
FUNCTION COLLECT_CONTENT_MATCH_HIT_RECORDS(...):
  # [IMPL-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH]
  # How: COLLECT_CONTENT_MATCH_HIT_RECORDS — Layer B active block.
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  ...
END FUNCTION
