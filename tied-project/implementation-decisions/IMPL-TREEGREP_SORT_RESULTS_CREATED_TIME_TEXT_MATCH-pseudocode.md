# [IMPL-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH]
# Summary: FILE_CREATION_TIME_FOR_SORT raises if birthtime missing; :created sort uses cached birthtimes per path ([REQ-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH]).

# [IMPL-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH]
# How: File.stat(path).birthtime; NotImplementedError or SystemCallError → SortResultsCreationTimeUnavailableError ([REQ-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH]). [IMPL-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH]
FUNCTION FILE_CREATION_TIME_FOR_SORT(path_str) -> Time:
  # [IMPL-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH]
  # How: FILE_CREATION_TIME_FOR_SORT — Layer B active block.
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

# [IMPL-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH] [IMPL-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH]
# How: nil/:path/:modified/:created or InvalidSortResultsError ([REQ-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH]). [IMPL-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH]
END FUNCTION
FUNCTION VALIDATE_SORT_RESULTS(sort_results):
  # [IMPL-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH]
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

# [IMPL-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH]
# How: Unique paths → FILE_CREATION_TIME_FOR_SORT each; sort_by birthtime, path, line_number ([REQ-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH]). [IMPL-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH]
END FUNCTION
FUNCTION APPLY_SORT_RESULTS_TO_MATCH_RECORDS(records, :created):
  # [IMPL-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH]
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

# [IMPL-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH]
# How: Each listing path → FILE_CREATION_TIME_FOR_SORT; sort_by birthtime, path ([REQ-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH]). [IMPL-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH]
END FUNCTION
FUNCTION SORT_FILENAME_LISTING_LINES(lines, :created):
  # [IMPL-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH]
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
