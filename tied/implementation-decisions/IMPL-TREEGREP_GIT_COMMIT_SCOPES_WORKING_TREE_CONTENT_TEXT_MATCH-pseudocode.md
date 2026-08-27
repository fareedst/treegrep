# [IMPL-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH]
# Summary: VALIDATE_HISTORY_CONTENT_SOURCE for commit scopes; CONTENT_HITS_FOR_PATH enforces working-tree file for :working_tree_only; :commit_snapshot reads blob at ref ([REQ-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH]).

# [IMPL-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH]
# How: S11 E2E boundary: none — SearchRun/SearchRoot/SearchMatch wiring is Minitest unit + composition (EACH_MATCHING_BINDING_HISTORY_TRANSPORT in search_run_search_root_composition_test.rb); satisfies [REQ-MODULE_VALIDATION] [PROC-TEST_STRATEGY] [PROC-IMPL_CODE_TEST_SYNC] Phase H without UI harness.

# [IMPL-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_GIT_COMMIT_RANGE_COMMIT_SNAPSHOT_UNSUPPORTED_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_RANGE_COMMIT_SNAPSHOT_UNSUPPORTED_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_COMMIT_SNAPSHOT_UNSUPPORTED_TEXT_MATCH]
# How: Branch order matches lib — :commit_snapshot + :commit_range raises before generic invalid snapshot git_scope ([REQ-TREEGREP_GIT_COMMIT_RANGE_COMMIT_SNAPSHOT_UNSUPPORTED_TEXT_MATCH]). Pass git_scope from validate_git_scope! when validating commit-based scopes ([REQ-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH]). [IMPL-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH]
FUNCTION VALIDATE_HISTORY_CONTENT_SOURCE(history_content_source, git_scope) -> Symbol:
  # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH]
  # How: VALIDATE_HISTORY_CONTENT_SOURCE implements git scope fragment per REQ.
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  IF history_content_source IS nil OR :working_tree_only THEN RETURN :working_tree_only END IF
  IF history_content_source IS :commit_snapshot THEN
    IF git_scope IS :specific_commit THEN RETURN :commit_snapshot END IF
    IF git_scope IS :commit_range THEN RAISE UnsupportedSearchRunOptionError END IF
    RAISE InvalidSearchRunOptionError
  END IF
  RAISE InvalidSearchRunOptionError

# [IMPL-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH]
# How: :working_tree_only short-circuits to [] when path is not a regular file; :commit_snapshot uses GIT_FILE_BLOB_AT_COMMIT then matches_in_blob; else matches_in_file ([REQ-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH]). [IMPL-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH]
END FUNCTION
FUNCTION CONTENT_HITS_FOR_PATH(path, content_query, content_match_options, permission_behavior, history_content_source, commit_snapshot_ref, content_git_anchor_root):
  # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH]
  # How: CONTENT_HITS_FOR_PATH implements git scope fragment per REQ.
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  IF history_content_source IS :working_tree_only AND NOT File.file?(path) THEN RETURN [] END IF
  IF history_content_source IS :commit_snapshot THEN
    # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH]
    # How: Cross-IMPL — GIT_FILE_BLOB_AT_COMMIT and blob matching live in IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH / SearchRoot; this block wires anchor root + ref into that path ([REQ-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH]).
    IF content_git_anchor_root IS nil OR commit_snapshot_ref IS nil OR STRIP(commit_snapshot_ref) IS EMPTY THEN RETURN [] END IF
    blob := GIT_FILE_BLOB_AT_COMMIT(content_git_anchor_root, commit_snapshot_ref, path)
    IF blob IS nil THEN RETURN [] END IF
    RETURN ContentTextMatch.matches_in_blob(blob, content_query, **content_match_options, permission_behavior: permission_behavior)
  END IF
  RETURN ContentTextMatch.matches_in_file(path, content_query, **content_match_options, permission_behavior: permission_behavior)

# [IMPL-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH]
# How: validate_max_results and validate_search_run_queries first; match_transport_for_each_matching_path resolves git_scope, history_content_for_match, snapshot_ref, permission, unreadable_skipped; traverse yields candidates; path_matches_search_run? receives history kwargs ([REQ-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH]).
# Composition: ORDERING validate_max_results! → validate_search_run_queries! → match_transport_for_each_matching_path (internally validate_git_scope! [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] then validate_history_content_source! above) → traverse_for_search [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] → path_matches_search_run? / CONTENT_HITS_FOR_PATH; SHARED DATA history_content_for_match, snapshot_ref, perm, skipped plus traverse_kwargs; PRE commit-based git_scope normalized before history_content_source ([REQ-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH]). [IMPL-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH]
END FUNCTION
PROCEDURE EACH_MATCHING_PATH_AFTER_VALIDATING_QUERIES(effective_root, filename_query, content_query, history_content_source: nil, git_scope: nil, commit_ref: nil, commit_range: nil, permission_behavior: :fail_fast, unreadable_skipped: nil, max_results: nil, ...traverse_kwargs):
  # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH]
  # How: EACH_MATCHING_PATH_AFTER_VALIDATING_QUERIES implements git scope fragment per REQ.
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  CALL validate_max_results!(max_results)
  CALL validate_search_run_queries!(filename_query, content_query, ...)
  LET (history_content_for_match, snapshot_ref, perm, skipped) := match_transport_for_each_matching_path(git_scope: git_scope, commit_ref: commit_ref, commit_range: commit_range, history_content_source: history_content_source, permission_behavior: permission_behavior, unreadable_skipped: unreadable_skipped)
  n := 0
  FOR each path FROM traverse_for_search(effective_root, permission_behavior: perm, unreadable_skipped: skipped, git_scope: git_scope, commit_ref: commit_ref, commit_range: commit_range, ...traverse_kwargs) DO
    IF NOT path_matches_search_run?(path, filename_query, content_query, permission_behavior: perm, unreadable_skipped: skipped, history_content_source: history_content_for_match, commit_snapshot_ref: snapshot_ref, content_git_anchor_root: effective_root) THEN CONTINUE END IF
    YIELD path
    n := n + 1
    IF max_results IS NOT nil AND n >= max_results THEN BREAK END IF
  END FOR

# [IMPL-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH]
# How: Phase G label ONLY — EACH_MATCHING_BINDING_HISTORY_TRANSPORT names the binding sequence implemented inside EACH_MATCHING_PATH_AFTER_VALIDATING_QUERIES (match_transport → traverse → path_matches with history kwargs); no separate body ([PROC-IMPL_CODE_TEST_SYNC]).
# Cross-IMPL: alias for composition tests — identical kwargs to EACH_MATCHING_PATH_AFTER_VALIDATING_QUERIES; hub traverse Git gates remain IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH ([REQ-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH]). [IMPL-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH]
END PROCEDURE
PROCEDURE EACH_MATCHING_BINDING_HISTORY_TRANSPORT:
  # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH]
  # How: EACH_MATCHING_BINDING_HISTORY_TRANSPORT implements git scope fragment per REQ.
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  # How: Same token set as EACH_MATCHING_PATH_AFTER_VALIDATING_QUERIES — single implementation path ([PROC-IMPL_PSEUDOCODE_TOKENS]).
  IMPLEMENTED BY EACH_MATCHING_PATH_AFTER_VALIDATING_QUERIES (same match_transport_for_each_matching_path then traverse_for_search then path_matches_search_run? wiring)
END PROCEDURE
