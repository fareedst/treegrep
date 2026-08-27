# [IMPL-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH]
# Summary: VALIDATE_SORT_RESULTS accepts :modified; MTIME keys for records and listing lines ([REQ-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH]).

# [IMPL-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH] [IMPL-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH]
# How: nil/:path/:modified or InvalidSortResultsError ([REQ-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH]). [IMPL-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH]
FUNCTION VALIDATE_SORT_RESULTS(sort_results):
  # [IMPL-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH]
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

# [IMPL-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH]
# How: File.mtime(path); rescue SystemCallError → epoch ([REQ-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH]). [IMPL-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH]
END FUNCTION
FUNCTION PATH_MTIME_SORT_KEY(path_str):
  # [IMPL-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH]
  # How: PATH_MTIME_SORT_KEY — Layer B active block.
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

# [IMPL-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH]
# How: [mtime, path, line_number] for stable content rows ([REQ-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH]). [IMPL-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH]
END FUNCTION
FUNCTION MATCH_RECORD_MTIME_SORT_KEY(record):
  # [IMPL-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH]
  # How: MATCH_RECORD_MTIME_SORT_KEY — Layer B active block.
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

# [IMPL-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH] [IMPL-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH]
# How: :path branch unchanged; :modified branch uses MATCH_RECORD_MTIME_SORT_KEY ([REQ-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH]). [IMPL-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH]
END FUNCTION
FUNCTION APPLY_SORT_RESULTS_TO_MATCH_RECORDS(records, sort_results):
  # [IMPL-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH]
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

# [IMPL-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH] [IMPL-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH]
# How: COLLECT_FILENAME_ONLY_TEXT_LISTING_LINES ends with SORT_FILENAME_LISTING_LINES ([REQ-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH]). [IMPL-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH]
END FUNCTION
FUNCTION SORT_FILENAME_LISTING_LINES(lines, sort_results):
  # [IMPL-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH]
  # How: SORT_FILENAME_LISTING_LINES — Layer B active block.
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
