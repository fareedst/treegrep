# [IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH]
# Summary: Dual-query path evaluation — DATA SUPPORTED_MATCH_LOGICS; CONTRACT PATH_MATCHES_SEARCH_RUN; FUNCTION CONTENT_PATH_PASSES_CONTENT_GATE (nil / invert / empty vs non-empty per [IMPL-TREEGREP_CONTENT_TEXT_MATCH]); PATH_MATCHES_SEARCH_RUN CALLs NAME_QUERY_ACTIVE / CONTENT_QUERY_ACTIVE ([IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]), FILE_NAME_TEXT_KEEP ([IMPL-TREEGREP_FILENAME_TEXT_MATCH]), MATCHES_IN_FILE ([IMPL-TREEGREP_CONTENT_TEXT_MATCH]), and delegates :or to PATH_MATCHES_SEARCH_RUN_OR_BRANCH ([IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH]).

# [IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH]
# S11 E2E boundary: no UI, native OS menus, or visual rendering to exercise — SearchMatch path semantics are library-only; bin/treegrep exists but is help-only (no traversal search), so Phase H does not require an E2E test file for this IMPL ([PROC-IMPL_CODE_TEST_SYNC] Phase H [REQ-MODULE_VALIDATION] [PROC-TEST_STRATEGY]).

DATA:
  Primitives (cross-IMPL references):
    NAME_QUERY_ACTIVE — defined in IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH
    CONTENT_QUERY_ACTIVE — defined in IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH
    FILE_NAME_TEXT_KEEP — defined in IMPL-TREEGREP_FILENAME_TEXT_MATCH
    MATCHES_IN_FILE — defined in IMPL-TREEGREP_CONTENT_TEXT_MATCH
    PATH_MATCHES_SEARCH_RUN_OR_BRANCH — defined in IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH
    content_hits_for_search_run_path - Ruby transport in SearchMatch
    # [IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH]
    # How: DATA SUPPORTED_MATCH_LOGICS — frozen [:and, :or]; Ruby constant Treegrep::SearchMatch::SUPPORTED_MATCH_LOGICS; single source for PATH_MATCHES_SEARCH_RUN dual-query guard and supported_match_logics.
    DATA SUPPORTED_MATCH_LOGICS := frozen list of symbols [:and, :or]
    # [IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH]
    # How: FUNCTION SUPPORTED_MATCH_LOGIC_VALUES — Ruby Treegrep::SearchMatch.supported_match_logics returns DATA SUPPORTED_MATCH_LOGICS.
    FUNCTION SUPPORTED_MATCH_LOGIC_VALUES() -> frozen list of symbols:
    # How: contract precision for Layer B validation.
    Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
    RETURN SUPPORTED_MATCH_LOGICS
    END FUNCTION
    # [IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH] [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH]
    # How: CONTRACT for Treegrep::SearchMatch.path_matches_search_run? — maps to this FUNCTION; dual-query :or delegates to PATH_MATCHES_SEARCH_RUN_OR_BRANCH ([IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH]).
    CONTRACT PATH_MATCHES_SEARCH_RUN:
    INPUT: path (path_string); filename_query; content_query; match_logic (symbol, default :and when both queries active in Ruby API); filename_match_options (map — keywords for FILE_NAME_TEXT_KEEP per IMPL-TREEGREP_FILENAME_TEXT_MATCH, e.g. case_sensitive, smart_case, regex, regexp, invert_match); content_match_options (map — keywords forwarded to content scan per IMPL-TREEGREP_CONTENT_TEXT_MATCH, e.g. case_sensitive, smart_case, max_content_file_bytes, regex, regexp, include_binary, whole_word, invert_match, permission_behavior)
    OUTPUT: boolean — true iff path satisfies active queries per match_logic
    CONTROL: Orchestration should call after VALIDATE_SEARCH_RUN_QUERIES ([IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]). If both queries inactive, RAISE ArgumentError (defensive). If both active and match_logic NOT IN DATA SUPPORTED_MATCH_LOGICS, RAISE UnsupportedMatchLogicError. Production SearchMatch may route content through content_hits_for_path (git snapshot / working_tree_only) before the gate; essence uses CALL MATCHES_IN_FILE for the core hit union. Soft permission may yield :unreadable — orchestration records and treats as non-match before CONTENT_PATH_PASSES_CONTENT_GATE. nil hits (suppressed invert scan) → gate false. CALL FILE_NAME_TEXT_KEEP and content scan errors PROPAGATE (InvalidFilenameRegexError, InvalidContentRegexError, syscall).
    # [IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH] [REQ-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH]
    # How: Maps to Treegrep::SearchMatch.content_path_passes_content_gate? (public singleton method) — same gate for :and and :or PATH_MATCHES_SEARCH_RUN branches; nil → false (suppressed invert scan not eligible); invert_match → empty hit list passes; else non-empty passes ([IMPL-TREEGREP_CONTENT_TEXT_MATCH]).
    FUNCTION CONTENT_PATH_PASSES_CONTENT_GATE(hits, content_match_options) -> boolean:
    # How: contract precision for Layer B validation.
    Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
    IF hits IS nil THEN RETURN false END IF
    LET inv := content_match_options[:invert_match] IS truthy
    IF inv THEN RETURN hits IS empty list ELSE RETURN hits NOT EMPTY END IF
    END FUNCTION
    # [IMPL-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [ARCH-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH]
    # [IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH]
    # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH] [REQ-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH]
    # How: COMPOSITION — CALL content_hits_for_search_run_path (Ruby transport; same hits as MATCHES_IN_FILE path inside PATH_MATCHES_SEARCH_RUN) then invoke CONTENT_PATH_PASSES_CONTENT_GATE yields the content-only boolean that PATH_MATCHES_SEARCH_RUN uses after name gates ([IMPL-TREEGREP_CONTENT_TEXT_MATCH]).
    PROCEDURE COMPOSITION_CONTENT_HITS_AND_GATE(path, content_query, content_match_options, permission_behavior):
    # How: contract precision for Layer B validation.
    Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
    LET hits := content_hits_for_search_run_path(path, content_query, content_match_options, permission_behavior)
    RETURN CALL CONTENT_PATH_PASSES_CONTENT_GATE(hits, content_match_options)
    END PROCEDURE
    # [IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
    # How: Activity predicates — invoke NAME_QUERY_ACTIVE and CONTENT_QUERY_ACTIVE ([IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]); Ruby SearchRun.name_query_active? / content_query_active?.
    FUNCTION PATH_MATCHES_SEARCH_RUN(path, filename_query, content_query, match_logic, filename_match_options, content_match_options) -> boolean:
    # How: contract precision for Layer B validation.
    Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
    LET name_on := NAME_QUERY_ACTIVE(filename_query) ([IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH])
    LET content_on := CONTENT_QUERY_ACTIVE(content_query) ([IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH])
    # [IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
    # How: Both inactive — ArgumentError if matcher invoked without prior validate_search_run_queries! ([IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]).
    IF NOT name_on AND NOT content_on THEN
    RAISE ArgumentError WITH message stating both queries inactive
    END IF
    # [IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH]
    # How: Dual-query requires match_logic IN SUPPORTED_MATCH_LOGICS; otherwise UnsupportedMatchLogicError ([REQ-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH]); Ruby SUPPORTED_MATCH_LOGICS.include?(match_logic).
    IF name_on AND content_on AND match_logic NOT IN SUPPORTED_MATCH_LOGICS THEN
    RAISE UnsupportedMatchLogicError WITH message stating match_logic must be :and or :or
    END IF
    # [IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH]
    # How: Dual-query OR — RETURN from invoke PATH_MATCHES_SEARCH_RUN_OR_BRANCH (sibling IMPL; union semantics with name short-circuit).
    IF name_on AND content_on AND match_logic == :or THEN
    RETURN PATH_MATCHES_SEARCH_RUN_OR_BRANCH(path, filename_query, content_query, filename_match_options, content_match_options) ([IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH])
    END IF
    # [IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH]
    # How: AND / single-query name gate — invoke FILE_NAME_TEXT_KEEP with OPTIONS_FROM filename_match_options; false excludes path before any content read.
    IF name_on AND NOT FILE_NAME_TEXT_KEEP(path, filename_query, OPTIONS_FROM filename_match_options) ([IMPL-TREEGREP_FILENAME_TEXT_MATCH]) THEN
    RETURN false
    END IF
    # [IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH] [REQ-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH]
    # How: Content gate — CALL MATCHES_IN_FILE with OPTIONS_FROM content_match_options (excluding keys handled only by orchestration); invoke CONTENT_PATH_PASSES_CONTENT_GATE so invert_match and nil suppressed-scan semantics match Ruby ([IMPL-TREEGREP_CONTENT_TEXT_MATCH]).
    IF content_on THEN
    LET hits := MATCHES_IN_FILE(path, content_query, OPTIONS_FROM content_match_options) ([IMPL-TREEGREP_CONTENT_TEXT_MATCH])
    IF NOT CALL CONTENT_PATH_PASSES_CONTENT_GATE(hits, content_match_options) THEN
    RETURN false
    END IF
    END IF
    RETURN true
    END FUNCTION

