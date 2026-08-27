# [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
# Summary: VALIDATE_PERMISSION_BEHAVIOR before traverse; WARN_AND_CONTINUE records unreadable paths from time metadata and content reads; FORMAT_UNREADABLE_FILE_WARNINGS builds optional user-facing line; FAIL_FAST propagates EACCES/EPERM.
# How: Composition — paired with [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] for READ_PERMISSION_FAILURE_SOFT?, silent_skip acceptance, and skip-without-APPEND branches; shared DATA unreadable_sentinel and permission_behavior across content and traverse paths.
# How: S11 E2E boundary: none — no native GUI, window server, or OS dialog; permission policy is SearchRun + SearchRoot from Minitest; not e2e_only ([REQ-MODULE_VALIDATION] [PROC-TEST_STRATEGY] [PROC-AGENT_REQ_CHECKLIST] Phase H).

# [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [IMPL-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_FAIL_TEXT_MATCH]
# How: Cross-IMPL — SearchRun.validate_permission_behavior! chains invoke NORMALIZE_PERMISSION_FAIL_ALIAS ([IMPL-TREEGREP_PERMISSION_FAIL_TEXT_MATCH]) then nil → fail_fast; :fail_fast, :warn_and_continue, :silent_skip accepted; else InvalidPermissionBehaviorError (silent_skip acceptance also documented in [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]). [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
FUNCTION VALIDATE_PERMISSION_BEHAVIOR(permission_behavior) -> symbol:
  # [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
  # How: VALIDATE_PERMISSION_BEHAVIOR — Layer B active block.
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

# [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
# How: Map paths to STRING, STRIP whitespace, reject empty-after-strip; IF no entries remain THEN absent (same as empty input); ELSE one Warning line with count and sorted paths — maps to SearchRun.format_unreadable_file_warnings.
# How: Cross-IMPL — plain-text invoke SearchRun.format_text_search_output (FORMAT_TEXT_SEARCH_OUTPUT [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]) may APPEND the same string after match listing or count line when unreadable_skipped is non-empty. [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
FUNCTION FORMAT_UNREADABLE_FILE_WARNINGS(paths) -> optional string:
  # [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
  # How: FORMAT_UNREADABLE_FILE_WARNINGS — Layer B active block.
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  LET normalized := FOR EACH path IN paths MAP STRING(path) STRIP THEN reject if empty after STRIP
  IF normalized IS empty THEN RETURN absent END IF
  RETURN string describing skipped unreadable files from sorted normalized
END FUNCTION

# [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]
# How: Cross-IMPL — invoke READ_PERMISSION_FAILURE_SOFT? defined in [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]; on EACCES/EPERM during size/binread/foreach, IF soft RETURN unreadable_sentinel ELSE PROPAGATE — maps to ContentTextMatch.matches_in_file rescue. [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
FUNCTION MATCHES_IN_FILE_WITH_PERMISSION_POLICY(path, content_query, options, permission_behavior) -> list or absent or unreadable_sentinel:
  # [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
  # How: MATCHES_IN_FILE_WITH_PERMISSION_POLICY — Layer B active block.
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

# [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]
# How: Ruby Treegrep::SearchMatch.path_matches_search_run? — content hits from invoke content_hits_for_path (delegates to ContentTextMatch.matches_in_file / matches_in_blob per git snapshot and working_tree rules [IMPL-TREEGREP_CONTENT_TEXT_MATCH]); EACCES/EPERM soft read yields unreadable_sentinel same as MATCHES_IN_FILE_WITH_PERMISSION_POLICY. [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
PROCEDURE PATH_MATCHES_WITH_SKIPS:
  # [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
  # How: PATH_MATCHES_WITH_SKIPS — Layer B active block.
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  INPUT: path; filename_query; content_query; match_logic; filename_match_options; content_match_options; permission_behavior; unreadable_skipped optional mutable list; history_content_source optional; commit_snapshot_ref optional; content_git_anchor_root optional (aligns with CONTRACT PATH_MATCHES_SEARCH_RUN [IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH])
  OUTPUT: boolean matched
  DATA: hits from content scan (ARRAY | nil | unreadable_sentinel) before CONTENT_PATH_PASSES_CONTENT_GATE
  CONTROL: IF hits IS unreadable_sentinel THEN IF permission_behavior IS warn_and_continue THEN APPEND path TO unreadable_skipped END IF; RETURN false (silent_skip omits APPEND [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]). ELSE apply PATH_MATCHES_SEARCH_RUN AND/OR gate on hits.
  LET hits := content_hits_for_path equivalent to MATCHES_IN_FILE_WITH_PERMISSION_POLICY for working-tree reads
  IF hits IS unreadable_sentinel THEN IF permission_behavior IS warn_and_continue THEN APPEND path TO unreadable_skipped END IF; RETURN false END IF
  CONTINUE existing AND/OR content gate
END PROCEDURE

# [IMPL-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [IMPL-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [IMPL-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [IMPL-TREEGREP_CREATED_TIME_BOUNDS] [ARCH-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [ARCH-TREEGREP_CREATED_TIME_BOUNDS] [REQ-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [REQ-TREEGREP_CREATED_TIME_BOUNDS]
# How: Before time filter, TRY LET t := file_time_for_search_bounds!(path, time_field) from [IMPL-TREEGREP_CREATED_TIME_BOUNDS]; CATCH EACCES/EPERM — warn_and_continue APPEND+SKIP; silent_skip SKIP without APPEND; else RAISE (fail_fast / :fail via [IMPL-TREEGREP_PERMISSION_FAIL_TEXT_MATCH]) — maps to SearchRoot.traverse_for_search (dual procedure names TRAVERSE_FILE_TIME_GATE and TRAVERSE_FILE_TIME_GATE_WITH_SILENT_SKIP in [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]). Composition — ORDER/DATA/PRE same as SILENT traverse block essence. [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
PROCEDURE TRAVERSE_FILE_TIME_GATE(path, time_field, ...):
  # [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
  # How: TRAVERSE_FILE_TIME_GATE — Layer B active block.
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
  # How: same token set as preceding TRAVERSE_FILE_TIME_GATE header — POST TRY, apply shared lower/upper interval compares from [IMPL-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [IMPL-TREEGREP_MODIFIED_TIME_UPPER_BOUND] to t before yield eligibility ([PROC-IMPL_PSEUDOCODE_TOKENS] composition).
  APPLY lower/upper bounds to t
END PROCEDURE

# [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
# How: Maps to SearchRoot.each_matching_path_after_validating_queries — PRE validate_max_results! and validate_search_run_queries!; invoke SearchRun.match_transport_for_each_matching_path → perm and skipped_collector; invoke traverse_for_search with permission_behavior perm and unreadable_skipped skipped_collector; each candidate path uses PATH_MATCHES_WITH_SKIPS semantics inside PATH_MATCHES_SEARCH_RUN. [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
PROCEDURE EACH_MATCHING_PATH_WITH_PERMISSION:
  # [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
  # How: EACH_MATCHING_PATH_WITH_PERMISSION — Layer B active block.
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  INPUT: effective_root; filename_query; content_query; kwargs (max_results; permission_behavior; unreadable_skipped; git_scope; commit_ref; commit_range; history_content_source; traverse filters; matcher option maps; match_logic; same keyword contract as EACH_MATCHING_PATH_AFTER_VALIDATING_QUERIES [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH])
  OUTPUT: yields each matching path string; mutates unreadable_skipped only when warn_and_continue
  PRE: CALL validate_max_results!(kwargs.max_results); CALL validate_search_run_queries!(filename_query, content_query, ...)
  LET perm, skipped_collector := CALL SearchRun.match_transport_for_each_matching_path(permission_behavior from kwargs, unreadable_skipped from kwargs, git_scope, commit_ref, commit_range, history_content_source) — allocate skipped_collector := [] when perm IS warn_and_continue AND unreadable_skipped IS nil; silent_skip leaves skipped_collector nil
  CALL SearchRoot.traverse_for_search(effective_root, permission_behavior: perm, unreadable_skipped: skipped_collector, ...traverse kwargs from kwargs); FOR each file path WHEN inner PATH_MATCHES_SEARCH_RUN with PATH_MATCHES_WITH_SKIPS THEN YIELD path; respect max_results early stop
END PROCEDURE

# [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [IMPL-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
# How: Phase G [PROC-IMPL_CODE_TEST_SYNC] — TRAVERSE_FOR_SEARCH_ENTRY_SEARCHRUN_VALIDATE: SearchRoot.traverse_for_search calls SearchRun.validate_permission_behavior!(permission_behavior) (chains [IMPL-TREEGREP_PERMISSION_FAIL_TEXT_MATCH]) then validate_git_scope! and conditional validate_include_deleted! / validate_include_renamed! before Find-backed walk; perm flows into TRAVERSE_FILE_TIME_GATE and matchers. [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
PROCEDURE TRAVERSE_FOR_SEARCH_ENTRY_SEARCHRUN_VALIDATE(permission_behavior, git_scope, commit_ref, commit_range, include_deleted, include_renamed):
  # [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
  # How: TRAVERSE_FOR_SEARCH_ENTRY_SEARCHRUN_VALIDATE — Layer B active block.
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  LET perm := CALL SearchRun.validate_permission_behavior!(permission_behavior)
  LET git_scope_n := CALL SearchRun.validate_git_scope!(git_scope, commit_ref kwarg, commit_range kwarg)
  IF git_scope_n IS :specific_commit OR :commit_range THEN CALL SearchRun.validate_include_deleted!(include_deleted); CALL SearchRun.validate_include_renamed!(include_renamed) END IF
  CONTINUE TRAVERSE_FOR_SEARCH walk holding perm
END PROCEDURE
