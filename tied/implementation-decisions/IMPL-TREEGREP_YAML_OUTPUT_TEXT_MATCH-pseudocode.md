# [IMPL-TREEGREP_YAML_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_YAML_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_YAML_OUTPUT_TEXT_MATCH]
# Summary: BUILD_YAML_SEARCH_DOCUMENT; FORMAT_YAML_SEARCH_OUTPUT via YAML.dump; SEARCH_MATCHES_FOR_STRUCTURED_OUTPUT shared with IMPL-TREEGREP_JSON_OUTPUT_TEXT_MATCH ([REQ-TREEGREP_YAML_OUTPUT_TEXT_MATCH]).
# [IMPL-TREEGREP_YAML_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_YAML_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_YAML_OUTPUT_TEXT_MATCH] How: S11 E2E boundary: none — no native GUI, window server, or OS dialog; structured YAML via SearchRun.format_yaml_search_output / YAML.dump is Minitest-invokable; not e2e_only ([REQ-MODULE_VALIDATION] [PROC-TEST_STRATEGY] [PROC-AGENT_REQ_CHECKLIST] Phase H).

# Composition: composed_with IMPL-TREEGREP_JSON_OUTPUT_TEXT_MATCH — single Ruby SEARCH_MATCHES_FOR_STRUCTURED_OUTPUT; ORDER: build_yaml after same matches as JSON would produce; shared DATA: matches array identical to JSON for same inputs; PRE: same traverse/query kwargs as JSON path; POST: YAML.dump adds search_summary.applied_filters not present in JSON document ([REQ-TREEGREP_YAML_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH]).

# [IMPL-TREEGREP_YAML_OUTPUT_TEXT_MATCH] [IMPL-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_YAML_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_YAML_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH]
# Contract: INPUT effective_root, filename_query, content_query, kwargs; OUTPUT Array of match records — identical branch and collectors as JSON IMPL FUNCTION SEARCH_MATCHES_FOR_STRUCTURED_OUTPUT ([REQ-TREEGREP_YAML_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH]). [IMPL-TREEGREP_YAML_OUTPUT_TEXT_MATCH]
FUNCTION SEARCH_MATCHES_FOR_STRUCTURED_OUTPUT(effective_root, filename_query, content_query, kwargs) -> Array:
  # How: Cross-IMPL invoke COLLECT_CONTENT_MATCH_HIT_RECORDS — Ruby body owned by IMPL-TREEGREP_JSON_OUTPUT_TEXT_MATCH module_function ([IMPL-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH]).
  IF CONTENT_QUERY_ACTIVE(content_query) THEN
    RETURN COLLECT_CONTENT_MATCH_HIT_RECORDS(effective_root, filename_query, content_query, kwargs)
  # How: Cross-IMPL invoke COLLECT_FILENAME_ONLY_MATCH_RECORDS — same module_function ([IMPL-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH]).
  ELSE
    RETURN COLLECT_FILENAME_ONLY_MATCH_RECORDS(effective_root, filename_query, content_query, kwargs)
  END IF
END FUNCTION

# [IMPL-TREEGREP_YAML_OUTPUT_TEXT_MATCH] [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_YAML_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_YAML_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
# Contract: INPUT effective_root, filename_query, content_query, kwargs; OUTPUT Hash — search_summary includes effective_search_root and applied_filters (filename_query, content_query, match_logic strings); matches := SEARCH_MATCHES_FOR_STRUCTURED_OUTPUT. [IMPL-TREEGREP_YAML_OUTPUT_TEXT_MATCH]
FUNCTION BUILD_YAML_SEARCH_DOCUMENT(effective_root, filename_query, content_query, kwargs) -> Hash:
  # How: match_logic default :and when absent (kwargs.fetch) ([REQ-TREEGREP_YAML_OUTPUT_TEXT_MATCH]).
  LET ml := kwargs.fetch(:match_logic, :and)
  # How: applied_filters surfaces queries for YAML consumers; JSON document omits this block per REQ ([REQ-TREEGREP_YAML_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH]).
  RETURN {
    "search_summary" => {
      "effective_search_root" => STRING(effective_root),
      "applied_filters" => {
        "filename_query" => STRING(filename_query),
        "content_query" => STRING(content_query),
        "match_logic" => STRING(ml)
      }
    },
    "matches" => SEARCH_MATCHES_FOR_STRUCTURED_OUTPUT(effective_root, filename_query, content_query, kwargs)
  }
END FUNCTION

# [IMPL-TREEGREP_YAML_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_YAML_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_YAML_OUTPUT_TEXT_MATCH]
# Contract: INPUT same as BUILD_YAML_SEARCH_DOCUMENT; OUTPUT YAML stream String.
# ON serializer failure: PROPAGATE YAML.dump exception (stdlib) ([REQ-TREEGREP_YAML_OUTPUT_TEXT_MATCH]). [IMPL-TREEGREP_YAML_OUTPUT_TEXT_MATCH]
FUNCTION FORMAT_YAML_SEARCH_OUTPUT(effective_root, filename_query, content_query, kwargs) -> String:
  # [IMPL-TREEGREP_YAML_OUTPUT_TEXT_MATCH]
  # How: FORMAT_YAML_SEARCH_OUTPUT implements output/sort/time/permission seam per REQ.
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  # How: Serialize BUILD_YAML_SEARCH_DOCUMENT ([REQ-TREEGREP_YAML_OUTPUT_TEXT_MATCH]).
  RETURN YAML.dump(BUILD_YAML_SEARCH_DOCUMENT(effective_root, filename_query, content_query, kwargs))
END FUNCTION
