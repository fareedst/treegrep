# [IMPL-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [ARCH-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH]
# Summary: MATCH_TRANSPORT_FOR_EACH_MATCHING_PATH then EACH_MATCHING_PATH_AFTER_VALIDATING_QUERIES + CONTENT_HITS_FOR_SEARCH_RUN_PATH per path; FORMAT_CONTENT_MATCH_TEXT_LINE per hit; optional record sort ([REQ-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH]).
# Cross-IMPL / composition: [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] — validate + traverse + PATH_MATCHES yields; [IMPL-TREEGREP_CONTENT_TEXT_MATCH] — line scan / blob hits inside CONTENT_HITS; [ARCH-TREEGREP_COUNT_ONLY_TEXT_MATCH] [REQ-TREEGREP_COUNT_ONLY_TEXT_MATCH] — invoke FORMAT_TEXT_SEARCH_OUTPUT only in [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]; [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] — FORMAT_UNREADABLE_FILE_WARNINGS when plain-text output includes unreadable_skipped ([ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]). Ordering: MATCH_TRANSPORT before enumerate paths so snapshot_ref and history_content_for_match align with each_matching_path and content_hits ([REQ-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH]).

# [IMPL-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH]
# Contract: INPUT git_scope, commit_ref, commit_range, history_content_source, permission_behavior, unreadable_skipped; OUTPUT Tuple (history_content_for_match, snapshot_ref, normalized_permission_behavior, unreadable_skipped_collector).
# ON error: VALIDATE_GIT_SCOPE / VALIDATE_HISTORY_CONTENT_SOURCE / VALIDATE_PERMISSION_BEHAVIOR RAISE on invalid inputs per SearchRun validators; WHEN permission_behavior is warn_and_continue AND unreadable_skipped is absent — USE new empty mutable list. [IMPL-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH]
FUNCTION MATCH_TRANSPORT_FOR_EACH_MATCHING_PATH(git_scope, commit_ref, commit_range, history_content_source, permission_behavior, unreadable_skipped) -> Tuple:
  LET git_scope_n := VALIDATE_GIT_SCOPE(git_scope, commit_ref, commit_range)
  LET history_content_for_match := IF git_scope_n IN (:specific_commit, :commit_range) THEN VALIDATE_HISTORY_CONTENT_SOURCE(history_content_source, git_scope: git_scope_n) ELSE null END IF
  LET snapshot_ref := IF history_content_for_match == :commit_snapshot THEN STRIP_NON_EMPTY(commit_ref) ELSE null END IF
  LET perm := VALIDATE_PERMISSION_BEHAVIOR(permission_behavior)
  LET skipped := unreadable_skipped
  # How: Same collector default as EACH_MATCHING_PATH_AFTER_VALIDATING_QUERIES — [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] pipeline; unreadable_skipped population for warn_and_continue per [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH].
  IF perm == :warn_and_continue AND skipped IS null THEN
    LET skipped := new empty list
  END IF
  RETURN (history_content_for_match, snapshot_ref, perm, skipped)
END FUNCTION

# [IMPL-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH]
# Contract: INPUT effective_root, filename_query, content_query, kwargs; OUTPUT Array of String lines path:line_number:line_text.
# ON error: WHEN NOT CONTENT_QUERY_ACTIVE(content_query) — RAISE ArgumentError; other failures PROPAGATE from MATCH_TRANSPORT, EACH_MATCHING_PATH_AFTER_VALIDATING_QUERIES, CONTENT_HITS_FOR_SEARCH_RUN_PATH, or matcher internals. [IMPL-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH]
FUNCTION COLLECT_CONTENT_MATCH_TEXT_LISTING_LINES(effective_root, filename_query, content_query, kwargs) -> Array of String:
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  IF NOT CONTENT_QUERY_ACTIVE(content_query) THEN
    RAISE ArgumentError WITH message requiring active content query
  END IF
  LET kw := COPY(kwargs)
  LET sort_results := VALIDATE_SORT_RESULTS(kw.remove(:sort_results))
  LET absolute_paths := VALIDATE_ABSOLUTE_PATHS(kw.remove(:absolute_paths))
  LET fn := kw.remove(:filename_match_options) OR {}
  LET co := kw.remove(:content_match_options) OR {}
  LET ml := kw.remove(:match_logic) OR :and
  LET perm := VALIDATE_PERMISSION_BEHAVIOR(kw.fetch(:permission_behavior, :fail_fast))
  SET kw[:permission_behavior] := perm
  IF perm == :warn_and_continue AND kw[:unreadable_skipped] IS null THEN
    SET kw[:unreadable_skipped] := new empty list
  END IF
  # Cross-IMPL: invoke MATCH_TRANSPORT_FOR_EACH_MATCHING_PATH (this IMPL) before loop — tuple must match each_matching_path + content_hits kwargs ([IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] Phase G parity).
  LET history_content_for_match, snapshot_ref, _, _ := MATCH_TRANSPORT_FOR_EACH_MATCHING_PATH(kw[:git_scope], kw[:commit_ref], kw[:commit_range], kw[:history_content_source], perm, kw[:unreadable_skipped])
  LET records := empty list of content hit records
  # Cross-IMPL: EACH_MATCHING_PATH_AFTER_VALIDATING_QUERIES — [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT]; PATH_MATCHES_SEARCH_RUN already applied on yields.
  FOR EACH path IN EACH_MATCHING_PATH_AFTER_VALIDATING_QUERIES(effective_root, filename_query, content_query, filename_match_options: fn, content_match_options: co, match_logic: ml, **kw) DO
    # Cross-IMPL: CONTENT_HITS_FOR_SEARCH_RUN_PATH — [IMPL-TREEGREP_CONTENT_TEXT_MATCH] + SearchMatch; git snapshot uses snapshot_ref from tuple above ([REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] when applicable).
    LET hits := CONTENT_HITS_FOR_SEARCH_RUN_PATH(path, content_query, co, perm, history_content_source: history_content_for_match, commit_snapshot_ref: snapshot_ref, content_git_anchor_root: effective_root)
    IF hits IS NOT Array THEN CONTINUE
    IF co.invert_match THEN CONTINUE
    LET disp := MATCH_PATH_FOR_OUTPUT(path, effective_root, absolute_paths)
    FOR EACH h IN hits DO
      APPEND { path: disp, line_number: h.line_number, line: h.line, kind: "content" } TO records
    END FOR
  END FOR
  LET records := APPLY_SORT_RESULTS_TO_MATCH_RECORDS(records, sort_results)
  RETURN MAP each record IN records TO FORMAT_CONTENT_MATCH_TEXT_LINE(record.path, record.line_number, record.line)
END FUNCTION

# [IMPL-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [ARCH-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH]
# Contract: INPUT path String, line_number Integer, line_text String; OUTPUT single String. [IMPL-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH]
FUNCTION FORMAT_CONTENT_MATCH_TEXT_LINE(path, line_number, line_text) -> String:
  # [IMPL-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH]
  # How: FORMAT_CONTENT_MATCH_TEXT_LINE implements output/sort/time/permission seam per REQ.
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  # How: Fixed colon separators — one line per hit ([REQ-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH]).
  RETURN CONCAT(path, ":", STRING(line_number), ":", line_text)
END FUNCTION

# [IMPL-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [ARCH-TREEGREP_COUNT_ONLY_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [REQ-TREEGREP_COUNT_ONLY_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
# How: Count-only plain text — invoke FORMAT_TEXT_SEARCH_OUTPUT in [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]; listing mode — pass COLLECT_CONTENT_MATCH_TEXT_LISTING_LINES output as listing_lines when count_only false ([REQ-TREEGREP_COUNT_ONLY_TEXT_MATCH]); optional unreadable_skipped to FORMAT_TEXT_SEARCH_OUTPUT delegates warning line to FORMAT_UNREADABLE_FILE_WARNINGS in [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH].
# Cross-IMPL dependency: IMPL-A (this IMPL) → IMPL-B [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] FORMAT_TEXT_SEARCH_OUTPUT → IMPL-C [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] FORMAT_UNREADABLE_FILE_WARNINGS; ORDER: MATCH_TRANSPORT then enumerate paths and hits, then format; SHARED_DATA: same permission_behavior and unreadable_skipped reference through MATCH_TRANSPORT and each_matching_path; PRE: content query active; POST: optional warning append when skips non-empty ([REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]).
NOTE: FUNCTION FORMAT_TEXT_SEARCH_OUTPUT — single canonical definition in IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH essence_pseudocode; FORMAT_UNREADABLE_FILE_WARNINGS — IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH.
