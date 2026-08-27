# [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH]
# Summary: VALIDATE_HISTORY_CONTENT_SOURCE allows :commit_snapshot only for :specific_commit; GIT_FILE_BLOB_AT_COMMIT; MATCHES_IN_BLOB ([REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH]). :commit_range + :commit_snapshot is UnsupportedSearchRunOptionError per IMPL-TREEGREP_GIT_COMMIT_RANGE_COMMIT_SNAPSHOT_UNSUPPORTED_TEXT_MATCH.

# How: S11 E2E boundary: none — snapshot validation, git cat-file blob reads, and ContentTextMatch blob matching are Minitest-simulable; no native GUI, window server, or visual renderer — not e2e_only ([PROC-IMPL_CODE_TEST_SYNC] Phase H [PROC-TEST_STRATEGY] [REQ-MODULE_VALIDATION]).

# [IMPL-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_GIT_COMMIT_RANGE_COMMIT_SNAPSHOT_UNSUPPORTED_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_RANGE_COMMIT_SNAPSHOT_UNSUPPORTED_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_RANGE_COMMIT_SNAPSHOT_UNSUPPORTED_TEXT_MATCH]
# How: nil or :working_tree_only → :working_tree_only; :commit_snapshot with :specific_commit → :commit_snapshot ([REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH]); :commit_snapshot with :commit_range → UnsupportedSearchRunOptionError ([REQ-TREEGREP_GIT_COMMIT_RANGE_COMMIT_SNAPSHOT_UNSUPPORTED_TEXT_MATCH]); other :commit_snapshot git_scope → InvalidSearchRunOptionError ([REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH]). Pass git_scope from validate_git_scope! when validating commit-based scopes ([REQ-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH]). [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH]
FUNCTION VALIDATE_HISTORY_CONTENT_SOURCE(source, git_scope) -> Symbol:
  # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH]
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
  IF source IS nil OR :working_tree_only THEN RETURN :working_tree_only END IF
  IF source IS :commit_snapshot THEN
    IF git_scope IS :specific_commit THEN RETURN :commit_snapshot END IF
    IF git_scope IS :commit_range THEN RAISE UnsupportedSearchRunOptionError END IF
    RAISE InvalidSearchRunOptionError
  END IF
  RAISE InvalidSearchRunOptionError

# [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH]
# How: TOPLEVEL := GIT_REPOSITORY_TOPLEVEL; REL := GIT_PATH_RELATIVE_TO_TOPLEVEL — same helpers as IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH / IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH; rev-parse ref^{commit}; git cat-file -p OID:REL — nil on missing repo, bad ref, or missing blob ([REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH]). [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH]
END FUNCTION
FUNCTION GIT_FILE_BLOB_AT_COMMIT(search_root_expanded, commit_ref, absolute_path) -> String or nil:
  # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH]
  # How: GIT_FILE_BLOB_AT_COMMIT implements git scope fragment per REQ.
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  top := GIT_REPOSITORY_TOPLEVEL(search_root_expanded)
  rel := GIT_PATH_RELATIVE_TO_TOPLEVEL(absolute_path, top)
  RETURN nil IF rel IS nil OR empty
  ref := STRIP(commit_ref); RETURN nil IF ref empty
  CALL git -C top rev-parse --verify (ref + "^{commit}")
  RETURN nil ON non-success
  oid := stdout stripped
  spec := oid + ":" + rel with forward slashes
  CALL git -C top cat-file -p spec
  RETURN nil ON non-success
  RETURN stdout string

# [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH]
# How: delegate to MATCHES_IN_STRING_BODY / UTF-8 line normalization same as file-body content match ([REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH]). [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH]
END FUNCTION
FUNCTION MATCHES_IN_BLOB(blob, content_query, options) -> hits:
  # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH]
  # How: MATCHES_IN_BLOB implements git scope fragment per REQ.
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  RETURN MATCHES_IN_STRING_BODY(blob, content_query, options) per IMPL-TREEGREP_CONTENT_TEXT_MATCH
END FUNCTION
