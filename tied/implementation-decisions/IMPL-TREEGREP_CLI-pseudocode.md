# [IMPL-TREEGREP_CLI] [ARCH-TREEGREP_CLI] [REQ-TREEGREP_CLI]
# Summary: PARSE argv; HELP exits 0; APPLY_DEFAULT_MAX_CONTENT_FILE_BYTES! when content active and cap flag not user-set; VALIDATE queries; BUILD_SEARCH_KWARGS including BUILD_CONTENT_MATCH_OPTIONS (positive max_content_file_bytes only); RUN SearchRun/SearchRoot; exit 1 usage, 2 on library StandardError ([REQ-TREEGREP_CLI] [ARCH-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX] [REQ-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX]).
# S11 E2E boundary: cli_test.rb, usage_help_bin_composition_test.rb; not e2e_only ([REQ-MODULE_VALIDATION] [PROC-TEST_STRATEGY] Phase H).

# [IMPL-TREEGREP_CLI] [ARCH-TREEGREP_CLI] [REQ-TREEGREP_CLI]
# How: CONTRACT — argv to stdout/stderr and integer exit ([REQ-TREEGREP_CLI]).
CONTRACT:
  INPUT: ARGV list of strings
  OUTPUT: Printed results or errors; process exit 0 | 1 | 2

# How: PROCEDURE APPLY_DEFAULT_MAX_CONTENT_FILE_BYTES! — maps to Ruby apply_default_max_content_file_bytes!; CLI-only default 1 GiB ([IMPL-TREEGREP_CLI] [ARCH-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX] [REQ-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX]).
PROCEDURE APPLY_DEFAULT_MAX_CONTENT_FILE_BYTES!(opts, content_query):
  Contract:
    INPUT: opts map with max_content_file_bytes and max_content_file_bytes_user_set; content_query string or nil
    OUTPUT: opts.max_content_file_bytes may be set to DEFAULT_MAX_CONTENT_FILE_BYTES
    PRE: opts is a mutable map
    POST: when content query inactive or user set cap flag, opts unchanged; else default cap applied
    EFFECTS: Mutates opts in place — no I/O
    DATA_TRANSITION: opts.max_content_file_bytes unset→DEFAULT_MAX_CONTENT_FILE_BYTES when content active and cap not user-set; otherwise unchanged
  IF NOT CONTENT_QUERY_ACTIVE(content_query) THEN RETURN END IF
  IF opts.max_content_file_bytes_user_set THEN RETURN END IF
  opts.max_content_file_bytes := DEFAULT_MAX_CONTENT_FILE_BYTES
END PROCEDURE

# How: FUNCTION BUILD_CONTENT_MATCH_OPTIONS — maps to Ruby build_content_match_options; forwards positive Integer max_content_file_bytes only ([IMPL-TREEGREP_CLI] [REQ-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH]).
FUNCTION BUILD_CONTENT_MATCH_OPTIONS(opts) -> map:
  Contract:
    INPUT: opts map with content regex/case/invert/binary flags and max_content_file_bytes
    OUTPUT: map suitable for content matcher keyword args
    PRE: opts is a map
    POST: max_content_file_bytes forwarded only when positive Integer; invert and regex flags reflected
    EFFECTS: Pure map construction — no I/O
  LET h := { regex: opts.content_regex, smart_case: false, whole_word: opts.word_regexp, include_binary: opts.content_include_binary }
  IF opts.invert_content THEN h.invert_match := true END IF
  LET cap := opts.max_content_file_bytes
  IF cap IS Integer AND cap > 0 THEN h.max_content_file_bytes := cap END IF
  IF opts.content_regex AND opts.ignore_case AND CONTENT_QUERY_ACTIVE(opts.content) THEN h.regexp := case-insensitive compiled pattern END IF
  IF NOT opts.content_regex THEN h.case_sensitive := NOT opts.ignore_case END IF
  RETURN h
END FUNCTION

# How: FUNCTION BUILD_FILENAME_MATCH_OPTIONS — maps to Ruby build_filename_match_options ([IMPL-TREEGREP_CLI] [REQ-TREEGREP_CLI]).
FUNCTION BUILD_FILENAME_MATCH_OPTIONS(opts) -> map:
  Contract:
    INPUT: opts map with name regex/case/invert flags
    OUTPUT: map suitable for filename matcher keyword args
    PRE: opts is a map
    POST: invert and regex/case flags reflected in returned map
    EFFECTS: Pure map construction — no I/O
  LET h := { regex: opts.name_regex, smart_case: false }
  IF opts.invert_name THEN h.invert_match := true END IF
  IF opts.name_regex AND opts.ignore_case AND NAME_QUERY_ACTIVE(opts.name) THEN h.regexp := case-insensitive compiled pattern END IF
  IF NOT opts.name_regex THEN h.case_sensitive := NOT opts.ignore_case END IF
  RETURN h
END FUNCTION

# How: FUNCTION BUILD_SEARCH_KWARGS — maps to Ruby build_search_kwargs; composes BUILD_FILENAME_MATCH_OPTIONS with BUILD_CONTENT_MATCH_OPTIONS plus traversal/git/time/extension filters ([IMPL-TREEGREP_CLI] [REQ-TREEGREP_CLI]).
FUNCTION BUILD_SEARCH_KWARGS(opts) -> map:
  Contract:
    INPUT: opts map with query, traversal, git, time, extension, and output flags
    OUTPUT: keyword map for SearchRun
    PRE: opts is a map
    POST: returned map includes composed filename and content match options plus all supported filter keys
    EFFECTS: Pure map construction — no I/O
  RETURN map containing match_logic; filename_match_options := BUILD_FILENAME_MATCH_OPTIONS(opts); content_match_options := BUILD_CONTENT_MATCH_OPTIONS(opts); include_hidden; follow_symlinks; permission_behavior; unreadable_skipped when warn; git_scope; commit_ref; commit_range; history_content_source; min_depth; max_depth; after_time; before_time; time_field; max_results; include_extensions; exclude_extensions; exclude_dir_*; include_deleted; include_renamed as implemented in lib/treegrep/cli.rb
END FUNCTION

# [IMPL-TREEGREP_CLI] [ARCH-TREEGREP_CLI] [REQ-TREEGREP_CLI] [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
# How: COMPOSITION — search path uses SearchRoot + SearchRun after validate per IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH; ORDER: resolve effective_root → validate queries → traverse/collect; SHARED_DATA: opts, search_kw; PRE: at least one active query; POST: formatted stdout or count.

# [IMPL-TREEGREP_CLI] [ARCH-TREEGREP_CLI] [REQ-TREEGREP_CLI] [IMPL-TREEGREP_DECORATED_HELP_DISPLAY] [ARCH-TREEGREP_DECORATED_HELP_DISPLAY] [REQ-TREEGREP_DECORATED_HELP_DISPLAY] [IMPL-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [ARCH-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [REQ-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH]
# How: COMPOSITION — help_text concatenates UsageHelp.concise_usage_text with CliHelp.synopsis_and_flags_body ([IMPL-TREEGREP_DECORATED_HELP_DISPLAY]); ORDER: concise block then --- CLI usage --- then SYNOPSIS_AND_FLAGS_BODY (includes content cap rows [REQ-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX]); SHARED_DATA: static strings; PRE: none; POST: help branch exits 0 before search.

# [IMPL-TREEGREP_CLI] [ARCH-TREEGREP_CLI] [REQ-TREEGREP_CLI] [IMPL-TREEGREP_BYTE_SIZE_PARSE] [ARCH-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX] [REQ-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX]
# How: Cross-IMPL dependency — PARSE_CAP from IMPL-TREEGREP_BYTE_SIZE_PARSE; BUILD_CONTENT_MATCH_OPTIONS forwards positive Integer cap; 0 omits cap key (unlimited opt-out).

# [IMPL-TREEGREP_CLI] [ARCH-TREEGREP_CLI] [REQ-TREEGREP_CLI] [IMPL-TREEGREP_BYTE_SIZE_PARSE] [ARCH-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX] [REQ-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX]
# How: PROCEDURE CLI_RUN — orchestrates parse (including CALL PARSE_CAP from IMPL-TREEGREP_BYTE_SIZE_PARSE), APPLY_DEFAULT, root, BUILD_SEARCH_KWARGS, output branches ([REQ-TREEGREP_CLI] [ARCH-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX] [REQ-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX]).
PROCEDURE CLI_RUN(argv):
  Contract:
    INPUT: argv — list of command-line strings
    OUTPUT: process exit code 0 (success/help), 1 (usage), or 2 (library error); formatted stdout/stderr
    PRE: argv is a list
    POST: help exits 0 before search; usage errors exit 1; library StandardError exits 2; success paths print formatted output
    EFFECTS: I/O — stdout/stderr; Process — may invoke SearchRoot and SearchRun; File reads during search
    FAILURE_MODES: USAGE_ERROR; EMPTY_SEARCH_QUERIES; MULTIPLE_PATHS; LIBRARY_STANDARD_ERROR
  PARSE argv into opts and paths via OptionParser; --max-content-file-bytes SIZE and --max-content-size SIZE call PARSE_CAP from IMPL-TREEGREP_BYTE_SIZE_PARSE; on ArgumentError from PARSE_CAP raise OptionParser InvalidArgument
  IF opts.help THEN PRINT help_text; RETURN 0
  IF more than one positional path THEN warn; RETURN 1
  LET filename_query := opts.name; LET content_query := opts.content
  CALL APPLY_DEFAULT_MAX_CONTENT_FILE_BYTES!(opts, content_query)
  IF neither NAME_QUERY_ACTIVE(filename_query) nor CONTENT_QUERY_ACTIVE(content_query) THEN warn; RETURN 1
  LET effective_root := RESOLVE SearchRoot.effective_search_root(opts.root or paths.first or "", cwd)
  LET search_kw := BUILD_SEARCH_KWARGS(opts)
  IF count mode THEN count_matching_paths_after_validating_queries; PRINT format_text_search_output count_only; RETURN 0
  IF format json THEN PRINT format_json_search_output(...)
  IF format yaml THEN PRINT format_yaml_search_output(...)
  ELSE collect text listing lines; PRINT format_text_search_output
  RETURN 0
END PROCEDURE

# [IMPL-TREEGREP_CLI] [ARCH-TREEGREP_CLI] [REQ-TREEGREP_CLI]
# How: RESCUE — OptionParser errors and EmptySearchQueriesError exit 1; other StandardError warn and exit 2 ([REQ-TREEGREP_CLI]).
