# [IMPL-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH]
# Summary: VALIDATE_OUTPUT_MODE; SEARCH_MATCHES_FOR_STRUCTURED_OUTPUT; COLLECT_*; BUILD_JSON_SEARCH_DOCUMENT; FORMAT_JSON_SEARCH_OUTPUT via JSON.generate ([REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH]).
# [IMPL-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH] How: S11 E2E boundary: none — no native GUI, window server, WKWebView, Electron shell, or OS file dialog; structured JSON via SearchRun.format_json_search_output / JSON.generate is Minitest-invokable; not e2e_only ([REQ-MODULE_VALIDATION] [PROC-TEST_STRATEGY] [PROC-AGENT_REQ_CHECKLIST] Phase H).

# Composition: composed_with IMPL-TREEGREP_YAML_OUTPUT_TEXT_MATCH — single Ruby implementation for SEARCH_MATCHES_FOR_STRUCTURED_OUTPUT, COLLECT_CONTENT_MATCH_HIT_RECORDS, COLLECT_FILENAME_ONLY_MATCH_RECORDS; ORDER: callers run validate_search_run_queries! / traverse before collectors (IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH); shared DATA: kwargs forwarded to EACH_MATCHING_PATH and matchers; PRE: queries active per collector precondition; POST: BUILD_JSON_SEARCH_DOCUMENT wraps matches for JSON.generate ([REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_YAML_OUTPUT_TEXT_MATCH]).

# [IMPL-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [IMPL-TREEGREP_YAML_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_YAML_OUTPUT_TEXT_MATCH]
# Contract: INPUT output_mode (nil or Symbol); OUTPUT normalized Symbol :text | :json | :yaml.
# ON invalid mode: RAISE InvalidOutputModeError (message lists accepted modes) ([REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_YAML_OUTPUT_TEXT_MATCH]). [IMPL-TREEGREP_JSON_OUTPUT_TEXT_MATCH]
FUNCTION VALIDATE_OUTPUT_MODE(mode) -> Symbol:
  # How: nil or plain-text alias → :text ([REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_YAML_OUTPUT_TEXT_MATCH]).
  IF mode IS nil OR mode == :text THEN RETURN :text
  # How: structured JSON branch ([REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH]).
  IF mode == :json THEN RETURN :json
  # How: structured YAML branch — same validator as JSON ([REQ-TREEGREP_YAML_OUTPUT_TEXT_MATCH]).
  IF mode == :yaml THEN RETURN :yaml
  # How: reject unsupported symbols ([REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_YAML_OUTPUT_TEXT_MATCH]).
  RAISE InvalidOutputModeError
END FUNCTION

# [IMPL-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [IMPL-TREEGREP_YAML_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_YAML_OUTPUT_TEXT_MATCH]
# Contract: INPUT effective_root, filename_query, content_query, kwargs; OUTPUT Array of match record Hash (string keys). [IMPL-TREEGREP_JSON_OUTPUT_TEXT_MATCH]
FUNCTION SEARCH_MATCHES_FOR_STRUCTURED_OUTPUT(effective_root, filename_query, content_query, kwargs) -> Array:
  # How: Cross-IMPL invoke COLLECT_CONTENT_MATCH_HIT_RECORDS — shared with IMPL-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH / YAML ([REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH]).
  IF CONTENT_QUERY_ACTIVE(content_query) THEN
    RETURN COLLECT_CONTENT_MATCH_HIT_RECORDS(effective_root, filename_query, content_query, kwargs)
  # How: Cross-IMPL invoke COLLECT_FILENAME_ONLY_MATCH_RECORDS — shared with IMPL-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH / YAML ([REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH]).
  ELSE
    RETURN COLLECT_FILENAME_ONLY_MATCH_RECORDS(effective_root, filename_query, content_query, kwargs)
  END IF
END FUNCTION

# [IMPL-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [IMPL-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH]
# Contract: INPUT effective_root, filename_query, content_query, kwargs; OUTPUT Array of Hash with path, line_number, line, kind content (string keys), after APPLY_SORT_RESULTS_TO_MATCH_RECORDS.
# ON precondition: WHEN NOT CONTENT_QUERY_ACTIVE(content_query) — RAISE ArgumentError.
# How: Enumerate hits for JSON/YAML/text-map; MATCH_TRANSPORT and PATH_MATCHES ordering aligned with IMPL-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH ([REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH]). [IMPL-TREEGREP_JSON_OUTPUT_TEXT_MATCH]
FUNCTION COLLECT_CONTENT_MATCH_HIT_RECORDS(effective_root, filename_query, content_query, kwargs) -> Array of Hash:
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  IF NOT CONTENT_QUERY_ACTIVE(content_query) THEN RAISE ArgumentError END IF
  LET kw := COPY(kwargs)
  LET sort_results := VALIDATE_SORT_RESULTS(kw.remove(:sort_results))
  LET absolute_paths := VALIDATE_ABSOLUTE_PATHS(kw.remove(:absolute_paths))
  LET fn := kw.remove(:filename_match_options) OR {}
  LET co := kw.remove(:content_match_options) OR {}
  LET ml := kw.remove(:match_logic) OR :and
  LET perm := VALIDATE_PERMISSION_BEHAVIOR(kw.fetch(:permission_behavior, :fail_fast))
  SET kw[:permission_behavior] := perm
  IF perm == :warn_and_continue AND kw[:unreadable_skipped] IS nil THEN SET kw[:unreadable_skipped] := new empty list END IF
  # Cross-IMPL invoke: MATCH_TRANSPORT_FOR_EACH_MATCHING_PATH — defined in IMPL-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH; tuple must match EACH_MATCHING_PATH + CONTENT_HITS kwargs ([IMPL-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH]).
  LET history_content_for_match, snapshot_ref, _, _ := MATCH_TRANSPORT_FOR_EACH_MATCHING_PATH(git_scope: kw[:git_scope], commit_ref: kw[:commit_ref], commit_range: kw[:commit_range], history_content_source: kw[:history_content_source], permission_behavior: perm, unreadable_skipped: kw[:unreadable_skipped])
  LET out := empty list
  # Cross-IMPL invoke: EACH_MATCHING_PATH_AFTER_VALIDATING_QUERIES — IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH + SearchRoot ([REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]).
  FOR EACH path IN EACH_MATCHING_PATH_AFTER_VALIDATING_QUERIES(effective_root, filename_query, content_query, filename_match_options: fn, content_match_options: co, match_logic: ml, **kw) DO
    # Cross-IMPL invoke: CONTENT_HITS_FOR_SEARCH_RUN_PATH — SearchMatch + IMPL-TREEGREP_CONTENT_TEXT_MATCH scan semantics ([REQ-TREEGREP_CONTENT_TEXT_MATCH]).
    LET hits := CONTENT_HITS_FOR_SEARCH_RUN_PATH(path, content_query, co, perm, history_content_source: history_content_for_match, commit_snapshot_ref: snapshot_ref, content_git_anchor_root: effective_root)
    IF hits IS NOT Array THEN CONTINUE END IF
    IF co[:invert_match] THEN CONTINUE END IF
    LET disp := MATCH_PATH_FOR_OUTPUT(path, effective_root, absolute_paths)
    FOR EACH h IN hits DO
      APPEND { "path" => disp, "line_number" => h[:line_number], "line" => h[:line], "kind" => "content" } TO out
    END FOR
  END FOR
  # Cross-IMPL invoke: APPLY_SORT_RESULTS_TO_MATCH_RECORDS — IMPL-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH | MODIFIED | CREATED ([REQ-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH]).
  RETURN APPLY_SORT_RESULTS_TO_MATCH_RECORDS(out, sort_results)
END FUNCTION

# [IMPL-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [IMPL-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH] [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
# Contract: INPUT effective_root, filename_query, content_query, kwargs; OUTPUT Array of Hash path + kind filename.
# ON precondition: WHEN NOT (NAME_QUERY_ACTIVE(filename_query) AND NOT CONTENT_QUERY_ACTIVE(content_query)) — RAISE ArgumentError.
# How: Filename-only structured rows — UNIQ dedupe shared with text listing IMPL ([REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH]). [IMPL-TREEGREP_JSON_OUTPUT_TEXT_MATCH]
FUNCTION COLLECT_FILENAME_ONLY_MATCH_RECORDS(effective_root, filename_query, content_query, kwargs) -> Array of Hash:
  IF NOT (NAME_QUERY_ACTIVE(filename_query) AND NOT CONTENT_QUERY_ACTIVE(content_query)) THEN RAISE ArgumentError END IF
  LET kw := COPY(kwargs)
  LET sort_results := VALIDATE_SORT_RESULTS(kw.remove(:sort_results))
  LET absolute_paths := VALIDATE_ABSOLUTE_PATHS(kw.remove(:absolute_paths))
  LET paths := empty list
  # Cross-IMPL invoke: EACH_MATCHING_PATH_AFTER_VALIDATING_QUERIES — IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH ([REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]).
  FOR EACH path IN EACH_MATCHING_PATH_AFTER_VALIDATING_QUERIES(effective_root, filename_query, content_query, **kw) DO
    APPEND MATCH_PATH_FOR_OUTPUT(path, effective_root, absolute_paths) TO paths
  END FOR
  # Cross-IMPL invoke: UNIQ_TEXT_LISTING_LINES — IMPL-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH ([REQ-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH]).
  LET records := MAP each p IN UNIQ_TEXT_LISTING_LINES(paths) TO { "path" => p, "kind" => "filename" }
  # Cross-IMPL invoke: APPLY_SORT_RESULTS_TO_MATCH_RECORDS — sort IMPLs ([REQ-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH]).
  RETURN APPLY_SORT_RESULTS_TO_MATCH_RECORDS(records, sort_results)
END FUNCTION

# [IMPL-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
# Contract: INPUT effective_root, filename_query, content_query, kwargs; OUTPUT Hash with string keys search_summary, matches. [IMPL-TREEGREP_JSON_OUTPUT_TEXT_MATCH]
FUNCTION BUILD_JSON_SEARCH_DOCUMENT(effective_root, filename_query, content_query, kwargs) -> Hash:
  # How: effective_search_root string matches DISPLAY_PATH contract ([REQ-TREEGREP_DEFAULT_SEARCH_ROOT]); matches array from SEARCH_MATCHES_FOR_STRUCTURED_OUTPUT ([REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH]).
  RETURN {
    "search_summary" => { "effective_search_root" => STRING(effective_root) },
    "matches" => SEARCH_MATCHES_FOR_STRUCTURED_OUTPUT(effective_root, filename_query, content_query, kwargs)
  }
END FUNCTION

# [IMPL-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH]
# Contract: INPUT same as BUILD_JSON_SEARCH_DOCUMENT; OUTPUT UTF-8 JSON String.
# ON serializer failure: PROPAGATE JSON.generate exception (stdlib) ([REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH]). [IMPL-TREEGREP_JSON_OUTPUT_TEXT_MATCH]
FUNCTION FORMAT_JSON_SEARCH_OUTPUT(effective_root, filename_query, content_query, kwargs) -> String:
  # [IMPL-TREEGREP_JSON_OUTPUT_TEXT_MATCH]
  # How: FORMAT_JSON_SEARCH_OUTPUT implements output/sort/time/permission seam per REQ.
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  # How: Serialize document from BUILD_JSON_SEARCH_DOCUMENT ([REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH]).
  RETURN JSON.generate(BUILD_JSON_SEARCH_DOCUMENT(effective_root, filename_query, content_query, kwargs))
END FUNCTION
