# [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH] [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT] [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT] [IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH]
# Summary: Before traversal, ensure at least one of file-name or content query is non-empty after strip; otherwise RAISE EmptySearchQueriesError. NAME_QUERY_ACTIVE and CONTENT_QUERY_ACTIVE align with FILE_NAME_TEXT_KEEP strip-empty no-op and CONTENT_FILTER_ACTIVE. Pipeline order — EFFECTIVE_SEARCH_ROOT, ATTACH_SUMMARY_SEARCH_ROOT, VALIDATE_SEARCH_RUN_QUERIES, TRAVERSE_FOR_SEARCH; each traversed file_path is accepted or rejected by invoke PATH_MATCHES_SEARCH_RUN ([IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] — production Treegrep::SearchMatch.path_matches_search_run?) with match_logic :and or :or when both queries active, which forwards to FILE_NAME_TEXT_KEEP and MATCHES_IN_FILE per those IMPLs. Single-query modes use the same entry point (inactive dimension does not filter).

# [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
# S11 E2E boundary: none in repository (bin/treegrep help-only, no GUI); not e2e_only — coverage is unit and composition only ([REQ-MODULE_VALIDATION] [PROC-TEST_STRATEGY]). Count-only slice ([REQ-TREEGREP_COUNT_ONLY_TEXT_MATCH] [ARCH-TREEGREP_COUNT_ONLY_TEXT_MATCH]) — same boundary; see s11_phase_h.count_only_phase_h_note in IMPL detail YAML.

DATA:
  Primitives (cross-IMPL references):
    PATH_MATCHES_SEARCH_RUN — defined in IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH
    EACH_MATCHING_PATH_AFTER_VALIDATING_QUERIES — defined in IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT (SearchRoot)
    FORMAT_UNREADABLE_FILE_WARNINGS — defined in IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH
    traverse_for_search - Ruby entry in IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT
    SearchRun.validate_search_run_queries! - maps to VALIDATE_SEARCH_RUN_QUERIES (this IMPL)
    # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH]
    # How: True when file-name query is non-empty after strip — dual of FILE_NAME_TEXT_KEEP strip-empty RETURN true branch.
    FUNCTION NAME_QUERY_ACTIVE(filename_query) -> boolean:
    # How: contract precision for Layer B validation.
    Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
    RETURN NOT (STRING(filename_query).strip IS EMPTY)
    END FUNCTION
    # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH]
    # How: Same predicate as CONTENT_FILTER_ACTIVE in IMPL-TREEGREP_CONTENT_TEXT_MATCH — one definition for content query active.
    FUNCTION CONTENT_QUERY_ACTIVE(content_query) -> boolean:
    # How: contract precision for Layer B validation.
    Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
    RETURN NOT (STRING(content_query).strip IS EMPTY)
    END FUNCTION
    # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
    # How: Run gate only — both inactive forbidden at orchestration layer; per-module empty semantics unchanged.
    PROCEDURE VALIDATE_SEARCH_RUN_QUERIES(filename_query, content_query):
    # How: contract precision for Layer B validation.
    Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
    LET name_active := NAME_QUERY_ACTIVE(filename_query)
    LET content_active := CONTENT_QUERY_ACTIVE(content_query)
    # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
    # How: Single-run invalid state — RAISE before any TRAVERSE_FOR_SEARCH; no I/O after this guard passes.
    IF NOT name_active AND NOT content_active THEN
    RAISE EmptySearchQueriesError WITH message stating file-name and content queries cannot both be empty or whitespace-only
    END IF
    END PROCEDURE
    # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT] [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT] [IMPL-TREEGREP_MISSING_SEARCH_ROOT] [ARCH-TREEGREP_MISSING_SEARCH_ROOT] [REQ-TREEGREP_MISSING_SEARCH_ROOT] [IMPL-TREEGREP_SEARCH_ROOT_DIRECTORY] [ARCH-TREEGREP_SEARCH_ROOT_DIRECTORY] [REQ-TREEGREP_SEARCH_ROOT_DIRECTORY] [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH] [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH]
    # How: End-to-end ordering for a conforming search run; resolver error slices (missing path, non-directory canonical) live in IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT with IMPL-TREEGREP_MISSING_SEARCH_ROOT and IMPL-TREEGREP_SEARCH_ROOT_DIRECTORY. Dual-query AND/OR per-path semantics live in IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH and IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH (invoke PATH_MATCHES_SEARCH_RUN from traverse callback — not hardcoded name-then-skip-then-content only, so :or can match on content when basename does not match).
    COMPOSITION (composed_with IMPL-TREEGREP_DEFAULT_SEARCH_ROOT, IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT, IMPL-TREEGREP_MISSING_SEARCH_ROOT, IMPL-TREEGREP_SEARCH_ROOT_DIRECTORY, IMPL-TREEGREP_FILENAME_TEXT_MATCH, IMPL-TREEGREP_CONTENT_TEXT_MATCH, IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH, IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH):
    # How: Composition / collision — pairwise composed_with IMPLs run only in ORDER below; filename+content matcher overlap is confined to PATH_MATCHES_SEARCH_RUN ([IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH]) so TRAVERSE does not double-invoke FILE_NAME_TEXT_KEEP or MATCHES_IN_FILE; :or short-circuit skips content read when name matches ([IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH]). Resolver failures never reach TRAVERSE ([IMPL-TREEGREP_MISSING_SEARCH_ROOT] [IMPL-TREEGREP_SEARCH_ROOT_DIRECTORY]).
    # How: ORDER — root + summary ([IMPL-TREEGREP_DEFAULT_SEARCH_ROOT]); VALIDATE_SEARCH_RUN_QUERIES (this IMPL); TRAVERSE_FOR_SEARCH ([IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT]); per file_path orchestrating caller invoke PATH_MATCHES_SEARCH_RUN with path, filename_query, content_query, match_logic, filename_match_options, content_match_options ([IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] — lib/treegrep/search_match.rb); PATH_MATCHES_SEARCH_RUN internally CALLs NAME_QUERY_ACTIVE, CONTENT_QUERY_ACTIVE, FILE_NAME_TEXT_KEEP ([IMPL-TREEGREP_FILENAME_TEXT_MATCH]), MATCHES_IN_FILE ([IMPL-TREEGREP_CONTENT_TEXT_MATCH]). Single-query — inactive dimension skipped inside PATH_MATCHES_SEARCH_RUN. Dual-query :and — sequential name then content intersection. Dual-query :or — PATH_MATCHES_SEARCH_RUN_OR_BRANCH ([IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH]) with name short-circuit before content read when basename matches.
    ORDER: EFFECTIVE_SEARCH_ROOT (IMPL-TREEGREP_DEFAULT_SEARCH_ROOT) → ATTACH_SUMMARY_SEARCH_ROOT → VALIDATE_SEARCH_RUN_QUERIES (this IMPL) → TRAVERSE_FOR_SEARCH (IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT) → for each file_path invoke PATH_MATCHES_SEARCH_RUN (IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH / IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH via Treegrep::SearchMatch.path_matches_search_run?)
    # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT] [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT] [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH] [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH]
    # How: SHARED_DATA — effective_root and traversal stream from SearchRoot; queries, match_logic, and matcher option maps from caller; validate predicates in SearchRun (this IMPL); PATH_MATCHES_SEARCH_RUN delegates matcher I/O to filename/content IMPLs. Dual-query match_logic must be in DATA SUPPORTED_MATCH_LOGICS ([IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH]); CALL SUPPORTED_MATCH_LOGIC_VALUES / Treegrep::SearchMatch.supported_match_logics enumerates allowed symbols for orchestration (S10 composition test iterates each).
    SHARED_DATA: lib/treegrep/search_root.rb for root + traverse; lib/treegrep/search_run.rb for validate; lib/treegrep/search_match.rb for PATH_MATCHES_SEARCH_RUN, content_path_passes_content_gate?, supported_match_logics; filename_query; content_query; match_logic; filename_match_options; content_match_options (name — case_sensitive, smart_case, regex, regexp, invert_match; content — case_sensitive, smart_case, max_content_file_bytes, regex, regexp, include_binary, whole_word, invert_match; permission_behavior and git snapshot keys are orchestration-level on path_matches_search_run? — stripped from content_match_options before MATCHES_IN_FILE / matches_in_blob)
    # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT] [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT] [IMPL-TREEGREP_MISSING_SEARCH_ROOT] [ARCH-TREEGREP_MISSING_SEARCH_ROOT] [REQ-TREEGREP_MISSING_SEARCH_ROOT] [IMPL-TREEGREP_SEARCH_ROOT_DIRECTORY] [ARCH-TREEGREP_SEARCH_ROOT_DIRECTORY] [REQ-TREEGREP_SEARCH_ROOT_DIRECTORY]
    # How: PRE — EFFECTIVE_SEARCH_ROOT success path only; process_cwd and user_root_path contracts per IMPL-TREEGREP_DEFAULT_SEARCH_ROOT / RESOLVE_EXPLICIT_SEARCH_ROOT ([IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT]) including missing ([IMPL-TREEGREP_MISSING_SEARCH_ROOT]) and directory ([IMPL-TREEGREP_SEARCH_ROOT_DIRECTORY]) slices before ATTACH.
    PRE: EFFECTIVE_SEARCH_ROOT succeeded; run_summary ready for ATTACH; same preconditions as IMPL-TREEGREP_DEFAULT_SEARCH_ROOT COMPOSITION for process_cwd and user_root_path
    # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH]
    # How: POST — Neither-query runs never traverse. Valid runs — each path included per PATH_MATCHES_SEARCH_RUN (single-query name-only or content-only, or dual-query :and / :or per sibling REQs).
    POST: Neither-query runs do not reach TRAVERSE; after VALIDATE, per-path inclusion follows PATH_MATCHES_SEARCH_RUN with dual-query semantics fully specified in IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH and IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH (not deferred)
    # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT] [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT] [IMPL-TREEGREP_MISSING_SEARCH_ROOT] [ARCH-TREEGREP_MISSING_SEARCH_ROOT] [REQ-TREEGREP_MISSING_SEARCH_ROOT] [IMPL-TREEGREP_SEARCH_ROOT_DIRECTORY] [ARCH-TREEGREP_SEARCH_ROOT_DIRECTORY] [REQ-TREEGREP_SEARCH_ROOT_DIRECTORY] [IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH] [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH]
    # How: ON failure — collision ordering: EmptySearchQueriesError (this IMPL) before traverse; resolver InvalidSearchRootError before ATTACH/TRAVERSE; PATH_MATCHES_SEARCH_RUN UnsupportedMatchLogicError / ArgumentError when matcher preconditions fail; filename/content matcher errors PROPAGATE from delegated CALLs.
    ON failure: EmptySearchQueriesError — no traversal (resolver failures still InvalidSearchRootError per IMPL-TREEGREP_MISSING_SEARCH_ROOT / IMPL-TREEGREP_SEARCH_ROOT_DIRECTORY / default-branch rules); PATH_MATCHES_SEARCH_RUN failures as above
    # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [IMPL-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [IMPL-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
    # How: Phase G [PROC-IMPL_CODE_TEST_SYNC] — traverse_for_search_after_validating_queries calls validate_search_run_queries! then traverse_for_search with the same traverse keyword arguments the caller passed (after_time, before_time, time_field, permission_behavior, unreadable_skipped, git_*, exclude_*, depth, extensions, hidden, symlinks); thin forward — maps to SearchRoot.traverse_for_search_after_validating_queries. Composition test captures kwargs and asserts after_time, before_time, time_field, permission_behavior, unreadable_skipped identity ([REQ-TREEGREP_MODIFIED_TIME_UPPER_BOUND] before_time forward).
    PROCEDURE VALIDATED_TRAVERSE_THIN_WRAPPER:
    # How: contract precision for Layer B validation.
    Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
    # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
    # How: VALIDATE_SEARCH_RUN_QUERIES before any traversal — same EmptySearchQueriesError contract as PROCEDURE VALIDATE_SEARCH_RUN_QUERIES.
    CALL SearchRun.validate_search_run_queries!(filename_query, content_query, filename_match_options:, content_match_options:)
    # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
    # How: TRAVERSE_FOR_SEARCH with kwargs forwarded unchanged — composition test asserts after_time, before_time, permission_behavior, unreadable_skipped identity ([REQ-TREEGREP_MODIFIED_TIME_UPPER_BOUND]).
    CALL traverse_for_search(effective_root, **same_traverse_kwargs_as_caller)
    END PROCEDURE
    # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_COUNT_ONLY_TEXT_MATCH] [REQ-TREEGREP_COUNT_ONLY_TEXT_MATCH] [IMPL-TREEGREP_MAX_RESULTS_TEXT_MATCH] [ARCH-TREEGREP_MAX_RESULTS_TEXT_MATCH] [REQ-TREEGREP_MAX_RESULTS_TEXT_MATCH]
    # How: Matching-path cardinality — reuses EACH_MATCHING_PATH_AFTER_VALIDATING_QUERIES with identical kwargs including max_results early stop; no duplicate PATH_MATCHES implementation ([REQ-TREEGREP_COUNT_ONLY_TEXT_MATCH] [REQ-TREEGREP_MAX_RESULTS_TEXT_MATCH]).
    # How: Phase G [PROC-IMPL_CODE_TEST_SYNC] — COUNT_MATCHING_TO_EACH_MATCHING_KWARGS_FORWARD: production count_matching_paths_after_validating_queries passes **kwargs unchanged into each_matching_path_after_validating_queries (composition test search_run_search_root_composition_test.rb).
    # Contract: INPUT same keyword contract as EACH_MATCHING_PATH_AFTER_VALIDATING_QUERIES; OUTPUT non-negative Integer count of yielded paths.
    FUNCTION COUNT_MATCHING_PATHS_AFTER_VALIDATING_QUERIES(effective_root, filename_query, content_query, kwargs) -> Integer:
    # How: contract precision for Layer B validation.
    Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
    LET n := 0
    # Cross-IMPL: EACH_MATCHING_PATH_AFTER_VALIDATING_QUERIES — SearchRoot procedure bundling [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] traverse + this IMPL validate + PATH_MATCHES_SEARCH_RUN; same kwargs as listing including max_results ([ARCH-TREEGREP_MAX_RESULTS_TEXT_MATCH] [REQ-TREEGREP_MAX_RESULTS_TEXT_MATCH]).
    invoke EACH_MATCHING_PATH_AFTER_VALIDATING_QUERIES(effective_root, filename_query, content_query, kwargs) WITH callback that sets n := n + 1 for each yielded path
    RETURN n
    END FUNCTION
    # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_COUNT_ONLY_TEXT_MATCH] [REQ-TREEGREP_COUNT_ONLY_TEXT_MATCH] [IMPL-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH] [ARCH-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH] [IMPL-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [ARCH-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
    # How: Plain-text presentation — count_only true emits INTEGER(match_count) with word "match" or "matches"; listing_lines ignored ([REQ-TREEGREP_COUNT_ONLY_TEXT_MATCH]). count_only false joins listing_lines with newline ([REQ-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH] path-per-line; [REQ-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] path:line:text per line from collector). Optional unreadable_skipped — when FORMAT_UNREADABLE_FILE_WARNINGS yields a line ([IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]), append NEWLINE then that line to base text (base empty → warning only).
    # Contract: INPUT count_only boolean; match_count coercible to integer when count_only true; listing_lines optional sequence of String; unreadable_skipped optional path list; OUTPUT single String.
    # ON error: WHEN count_only true AND INTEGER coercion fails — RAISE language-defined conversion error (production Ruby Integer(match_count)).
    FUNCTION FORMAT_TEXT_SEARCH_OUTPUT(count_only, match_count, listing_lines, unreadable_skipped) -> String:
    # How: contract precision for Layer B validation.
    Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
    # How: Branch on count_only — same token set as function header; consumers in [IMPL-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH] and [IMPL-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] supply listing_lines or match_count.
    IF count_only THEN
    # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_COUNT_ONLY_TEXT_MATCH] [REQ-TREEGREP_COUNT_ONLY_TEXT_MATCH]
    # How: Sub-step of FORMAT_TEXT_SEARCH_OUTPUT count_only branch — INTEGER(match_count) and singular/plural word; production SearchRun.format_count_only_match_line (private).
    LET n := INTEGER(match_count)
    # How: Singular vs plural label for aggregate path count ([REQ-TREEGREP_COUNT_ONLY_TEXT_MATCH]).
    IF n == 1 THEN
    LET word := "match"
    ELSE
    LET word := "matches"
    END IF
    LET base := CONCAT(STRING(n), " ", word)
    ELSE
    # How: Listing join — path lines or path:line:text lines from collectors; no semantic interpretation here ([REQ-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH]).
    LET base := JOIN(Array(listing_lines), NEWLINE)
    END IF
    # [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
    # How: invoke FORMAT_UNREADABLE_FILE_WARNINGS from [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]; absent → RETURN base unchanged ([REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] no-warning boundary).
    LET w := invoke FORMAT_UNREADABLE_FILE_WARNINGS(unreadable_skipped)
    IF w IS absent THEN RETURN base END IF
    IF base IS empty THEN RETURN w END IF
    RETURN CONCAT(base, NEWLINE, w)
    END FUNCTION

