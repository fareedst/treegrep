# [IMPL-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH]
# Summary: BUILD_SESSION_SUMMARY_CONTENT builds a merge-ready string-keyed map of effective search settings and result_count; optional top-level keys omitted when empty or default-hidden per REQ ([REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH]). When perm is silent_skip, warns stays 0 so warning_count is never emitted ([REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]).
# S11 E2E boundary: none — no native GUI, window server, or OS dialog; library API plus SearchRoot pipeline composition (session_summary_pipeline_composition_test.rb); not e2e_only ([REQ-MODULE_VALIDATION] [PROC-TEST_STRATEGY] [PROC-AGENT_REQ_CHECKLIST] Phase H).

# How: CONTRACT — machine-readable INPUT/OUTPUT/DATA/CONTROL (same IMPL/ARCH/REQ scope as top-of-essence).
CONTRACT:
  INPUT: effective_root; filename_query; content_query; match_count (Integer-coercible); warning_count optional (nil means derive warns from unreadable_skipped after permission_behavior branch); kwargs aligned with validated traverse/search run (exclude_dir_names, exclude_dir_relative_paths, exclude_dir_relative_path_regexes, after_time, before_time, time_field, min_depth, max_depth, include_extensions, exclude_extensions, include_hidden default false, follow_symlinks default false, filename_match_options, content_match_options, match_logic default :and, max_results, permission_behavior default :fail_fast, unreadable_skipped, git_scope, commit_ref, commit_range, include_deleted, include_renamed, history_content_source; plus sort_results, absolute_paths, output_mode, count_only consumed from kwargs then removed before reading the rest).
  OUTPUT: Map with string keys (JSON/YAML-friendly) for caller merge into run_summary.
  DATA: effective_search_root = STRING(effective_root); query activity via NAME_QUERY_ACTIVE and CONTENT_QUERY_ACTIVE ([IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]); permission via Cross-IMPL CALL SearchRun.validate_permission_behavior! (FUNCTION VALIDATE_PERMISSION_BEHAVIOR [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] + :fail alias [IMPL-TREEGREP_PERMISSION_FAIL_TEXT_MATCH]; same accepted symbols and errors as traverse).
  CONTROL: Omit optional sections when empty; emit warning_count only when warns > 0; emit permission_behavior only when normalized value is not :fail_fast; when perm is silent_skip, warns MUST be 0 regardless of unreadable_skipped or explicit warning_count ([REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]).

# How: Main builder FUNCTION — numbered steps mirror lib/treegrep/search_run.rb (same IMPL/ARCH/REQ scope as top-of-essence). [IMPL-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH]
FUNCTION BUILD_SESSION_SUMMARY_CONTENT(effective_root, filename_query, content_query, match_count, warning_count, **kwargs) -> Map:
  # [IMPL-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH]
  # How: BUILD_SESSION_SUMMARY_CONTENT implements output/sort/time/permission seam per REQ.
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
    TERMINATION: normal completion via RETURN; RAISE paths documented under FAILURE_MODES
  # How: Steps 1–2 — shallow-copy kwargs; strip output_options keys early; read traverse-aligned fields from kw ([REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH]).
  1. LET kw := COPY(kwargs); REMOVE keys sort_results, absolute_paths, output_mode, count_only from kw into locals deleted early.
  2. READ exclude_dir_names, exclude_dir_relative_paths, exclude_dir_relative_path_regexes, after_time, before_time, time_field, min_depth, max_depth, include_extensions, exclude_extensions, include_hidden (default false), follow_symlinks (default false), filename_match_options (default empty map), content_match_options (default empty map), match_logic (default :and), max_results, permission_behavior (default :fail_fast), unreadable_skipped, git_scope, commit_ref, commit_range, include_deleted, include_renamed, history_content_source from kw.
  # [IMPL-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [IMPL-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] [ARCH-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] [REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_FAIL_TEXT_MATCH]
  # How: Step 3 — Cross-IMPL invoke SearchRun.validate_permission_behavior! (chains [IMPL-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] normalize :fail → :fail_fast then [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] accepted set); ON unsupported value RAISE InvalidPermissionBehaviorError (accepted :fail_fast, :warn_and_continue, :silent_skip; nil/absent maps to :fail_fast).
  3. LET perm := VALIDATE_PERMISSION_BEHAVIOR(permission_behavior) — maps to SearchRun.validate_permission_behavior!; ON unsupported value RAISE InvalidPermissionBehaviorError (accepted :fail_fast, :warn_and_continue, :silent_skip; nil/absent maps to :fail_fast per that routine).
  # [IMPL-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [ARCH-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]
  # How: Step 4 — warns drives optional warning_count key; silent_skip forces 0 (no reporting of skipped paths) even if unreadable_skipped is mistakenly non-empty or warning_count is supplied; else derive from warning_count or unreadable_skipped ([REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH]).
  4. LET warns := IF perm IS silent_skip THEN 0 ELSE IF warning_count IS nil THEN SIZE(ARRAY(unreadable_skipped)) ELSE INTEGER(warning_count) — ON coercion failure PROPAGATE Ruby ArgumentError (invalid string for Integer) or TypeError where applicable (caller supplies coercible values when not silent_skip branch).
  # [IMPL-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  # How: Step 5 — invoke NAME_QUERY_ACTIVE / CONTENT_QUERY_ACTIVE from [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] so summary flags match validate_search_run_queries! semantics for the same strings ([REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH]).
  5. LET out := Map with keys effective_search_root = STRING(effective_root); queries = Map filename_query STRING(filename_query), content_query STRING(content_query), filename_query_active = NAME_QUERY_ACTIVE(filename_query), content_query_active = CONTENT_QUERY_ACTIVE(content_query), match_logic STRING(match_logic); result_count = INTEGER(match_count).
  # How: Steps 6–16 — matcher option maps, exclusions, time_bounds, path_filters, max_results, permission_behavior string, git block, output_options, warning_count, return ([REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH]).
  6. LET fmo := SESSION_SUMMARY_SERIALIZE_OPTIONS_MAP(filename_match_options); IF fmo non-empty SET out["filename_match_options"] := fmo.
  7. LET cmo := SESSION_SUMMARY_SERIALIZE_OPTIONS_MAP(content_match_options); IF cmo non-empty SET out["content_match_options"] := cmo.
  8. BUILD exclusions Map: IF exclude_dir_names is non-empty array SET exclude_dir_names list of strings; IF exclude_dir_relative_paths non-empty array SET paths as strings; IF exclude_dir_relative_path_regexes non-empty array SET each entry Regexp.source else string; IF exclusions Map non-empty SET out["exclusions"].
  9. IF after_time OR before_time OR time_field SET out["time_bounds"] with stringified after, before, field when present.
  # [IMPL-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_INCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_INCLUDE_FILE_EXTENSIONS] [IMPL-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH]
  # How: Step 10 — path_filters extension arrays stringify caller kwargs as-is; SearchRoot traversal applies normalized dotted suffixes per INCLUDE/EXCLUDE IMPLs so summary may list "rb" while gates use ".rb" when the caller omits the leading dot (cross-IMPL documentation only; no circular invoke).
  10. BUILD path_filters: min_depth, max_depth when not nil; include_extensions / exclude_extensions when non-empty arrays of strings (caller literals, not SearchRoot-normalized); include_hidden true only when true; follow_symlinks true only when true; IF path_filters non-empty SET out["path_filters"].
  11. IF max_results not nil SET out["max_results"] := max_results.
  12. IF perm != :fail_fast SET out["permission_behavior"] := STRING(perm).
  13. IF git_scope not nil BUILD git Map scope STRING(git_scope); IF commit_ref strip non-empty SET commit_ref; IF commit_range strip non-empty SET commit_range; IF include_deleted not nil SET include_deleted; IF include_renamed not nil SET include_renamed; IF history_content_source THEN LET hcs := STRING(history_content_source).strip; IF hcs non-empty SET history_content_source := hcs in git Map; SET out["git"] := git Map ([IMPL-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [PROC-IMPL_CODE_TEST_SYNC] [PROC-LEAP]).
  14. BUILD output_options: IF sort_results not nil SET sort_results STRING; IF absolute_paths == true SET absolute_paths true; IF output_mode SET output_mode STRING; IF count_only == true SET count_only true ([ARCH-TREEGREP_COUNT_ONLY_TEXT_MATCH] [REQ-TREEGREP_COUNT_ONLY_TEXT_MATCH] text cardinality mode; aligns with FORMAT_TEXT_SEARCH_OUTPUT in [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]); IF output_options non-empty SET out["output_options"].
  15. IF warns > 0 SET out["warning_count"] := warns.
  16. RETURN out.
END FUNCTION

# [IMPL-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH]
# How: SESSION_SUMMARY_SERIALIZE_OPTIONS_MAP — INPUT MUST be nil or a Map (Hash); non-Map RAISEs TypeError in Ruby; string keys; Symbol→string; booleans unchanged; Regexp→pattern source for JSON/YAML merge; other scalars pass through ([REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH]). [IMPL-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH]
FUNCTION SESSION_SUMMARY_SERIALIZE_OPTIONS_MAP(opts) -> Map:
  # [IMPL-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH]
  # How: SESSION_SUMMARY_SERIALIZE_OPTIONS_MAP implements output/sort/time/permission seam per REQ.
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
    TERMINATION: normal completion via RETURN; RAISE paths documented under FAILURE_MODES
  # How: Guard clauses before iteration — same IMPL/ARCH/REQ as function header; nil → empty Map; non-Hash → TypeError; empty Map → empty Map ([REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH]).
  IF opts IS nil RETURN empty Map
  IF opts IS not a Map RAISE TypeError
  IF opts is empty Map RETURN empty Map
  # How: Non-empty opts — stringify Symbol keys to strings; preserve booleans; Regexp → pattern source string for JSON/YAML merge; other scalars pass through ([REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH]).
  FOR EACH (key, value) IN opts:
    LET sk := STRING(key)
    LET sv := IF value is Symbol THEN STRING(value) ELSE IF value is boolean THEN value ELSE IF value is Regexp THEN REGEXP_SOURCE(value) ELSE value
    ACCUMULATE sk -> sv into result Map
  RETURN result Map
END FUNCTION

# [IMPL-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
# How: Composition — binding between validated search pipeline and session summary; path_filters echo kwargs while SearchRoot normalizes extensions ([IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS] [IMPL-TREEGREP_EXCLUDE_FILE_EXTENSIONS]) on the traverse side — ordering is pipeline collects paths first (with normalized gates), summary second (with raw path_filters strings). [IMPL-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH]
PROCEDURE COMPOSITION_PIPELINE_SESSION_SUMMARY(effective_root, filename_query, content_query, **pipeline_kwargs):
  # [IMPL-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH]
  # How: COMPOSITION_PIPELINE_SESSION_SUMMARY implements output/sort/time/permission seam per REQ.
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
    TERMINATION: normal completion via RETURN; RAISE paths documented under FAILURE_MODES
  # TRIGGER: SearchRoot.each_matching_path_after_validating_queries (validate_max_results!, validate_search_run_queries!, traverse, PATH_MATCHES_SEARCH_RUN) — [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] and neighbors; Phase G composition tests in session_summary_pipeline_composition_test.rb include test_pipeline_include_extensions_align_paths_and_summary_path_filters and test_pipeline_git_tracked_whitespace_history_content_source_omitted_in_summary ([PROC-IMPL_CODE_TEST_SYNC]).
  1. LET paths := COLLECT each yielded path from EACH_MATCHING_PATH_AFTER_VALIDATING_QUERIES(effective_root, filename_query, content_query, **pipeline_kwargs).
  # How: invoke FUNCTION BUILD_SESSION_SUMMARY_CONTENT (same IMPL) — forwards permission_behavior and unreadable_skipped after EACH_MATCHING_PATH_WITH_PERMISSION ([IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]) has populated skipped_collector only for warn_and_continue; silent_skip leaves collector nil ([IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]).
  2. LET summary := BUILD_SESSION_SUMMARY_CONTENT(effective_root, filename_query, content_query, match_count: SIZE(paths), **summary_kwargs) WHERE summary_kwargs ALIGNS with pipeline_kwargs for forwarded keys.
  # EFFECT: summary["queries"]["filename_query_active"] and ["content_query_active"] match NAME_QUERY_ACTIVE / CONTENT_QUERY_ACTIVE for the same strings used in step 1; summary["result_count"] == SIZE(paths); serialized matcher maps match SESSION_SUMMARY_SERIALIZE_OPTIONS_MAP output for the same Ruby option hashes; when summary_kwargs carry output presentation flags, summary["output_options"] aligns with sort_results, absolute_paths, output_mode, count_only (true only) ([REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_COUNT_ONLY_TEXT_MATCH]); when summary_kwargs forward git_scope and optional git fields (commit_ref, commit_range, include_deleted, include_renamed, history_content_source), summary["git"] matches BUILD_SESSION_SUMMARY_CONTENT step 13 (history_content_source blank-after-strip omitted; [PROC-IMPL_CODE_TEST_SYNC] Phase G).
  3. ASSERT alignment as in EFFECT.
END PROCEDURE
# [IMPL-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS] [IMPL-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [ARCH-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_INCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_INCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]
# How: composed_with ordering — (1) NAME_OR_CONTENT: PRE validate_search_run_queries! before summary; shared DATA filename_query, content_query. (2) INCLUDE/EXCLUDE: traverse normalizes extension gates; summary echoes raw path_filters; ORDER traverse then summary. (3) SILENT_SKIP: perm silent_skip ⇒ BUILD_SESSION_SUMMARY_CONTENT step 4 forces warns=0 so JSON/YAML summary never surfaces suppressed skips as warning_count ([REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]).
# Collision note: build_session_summary_content does not invoke traverse; callers compose ordering — no circular invoke ([REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH]).
