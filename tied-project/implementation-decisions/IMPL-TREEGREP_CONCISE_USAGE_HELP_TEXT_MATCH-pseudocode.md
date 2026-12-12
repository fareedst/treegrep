# [IMPL-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [ARCH-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [REQ-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH]
# Summary: CONCISE_USAGE_TEXT returns static help copy; BIN_MAIN prints help and exits without search, or warns and exits when help was not requested ([REQ-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH]).
# S11 E2E boundary: none — bin/treegrep is plain Ruby; concise_usage_help_test.rb subprocess tests cover --help/-h (exit 0), BIN_MAIN ELSE (exit 1 + stderr via test_bin_non_help_exits_one_with_stderr_hint_REQ_TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH), and usage_help_bin_composition_test.rb Phase G (stdout == concise_usage_text) (no native GUI, window server, or OS dialog); not e2e_only ([REQ-MODULE_VALIDATION] [PROC-TEST_STRATEGY] [PROC-AGENT_REQ_CHECKLIST] Phase H).

# [IMPL-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [ARCH-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [REQ-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH]
# How: CONTRACT — argv, exit codes, and static help boundaries; no SearchRoot/SearchRun ([REQ-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH]).
CONTRACT:
  INPUT: CONCISE_USAGE_TEXT — none. BIN_MAIN — argv (list of command-line strings). HELP_REQUESTED predicate uses same argv.
  OUTPUT: CONCISE_USAGE_TEXT — multiline String. BIN_MAIN — process exit code 0 on help, 1 on non-help; stderr line on non-help.
  DATA: Help text documents file name search, content search, time bounds, excluded directories, Git scope; states help does not run a search.
  CONTROL: No Git subprocess; no traversal; both branches exit without invoking SearchRoot or SearchRun.

# [IMPL-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [ARCH-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [REQ-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH]
# How: No cross-IMPL CALL — concise help does not invoke [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] or other search IMPLs; bin/treegrep is help-only in this repository ([REQ-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH]).
# Composition: ORDER — require treegrep/usage_help → Treegrep::UsageHelp.help_requested?(ARGV) → print concise_usage_text + exit 0 OR warn + exit 1. SHARED_DATA: ARGV only. Collision / future CLI: any non-help search path must not run until after this guard; help branch stays first in bin/treegrep ([REQ-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH]).

# [IMPL-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [ARCH-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [REQ-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH]
# How: Pure string producer — implementation is a frozen heredoc in lib/treegrep/usage_help.rb ([REQ-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH]).
FUNCTION CONCISE_USAGE_TEXT() -> String:
  Contract:
    INPUT: none
    OUTPUT: multiline String — static concise usage copy
    PRE: none
    POST: returned string documents main query types and major filters per REQ
    EFFECTS: Pure read of frozen heredoc — no I/O
  RETURN static_multiline_string covering main query types and major filters per REQ
END FUNCTION

# [IMPL-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [ARCH-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [REQ-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH]
# How: Predicate only — Treegrep::UsageHelp.help_requested?(argv); BIN_MAIN delegates ARGV to it ([REQ-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH]).
FUNCTION HELP_REQUESTED?(argv) -> boolean:
  Contract:
    INPUT: argv — list of command-line strings
    OUTPUT: Boolean — true when help flag present
    PRE: argv is a list
    POST: true iff argv contains "--help" or "-h"
    EFFECTS: Pure scan of argv — no I/O
  RETURN argv CONTAINS "--help" OR argv CONTAINS "-h"
END FUNCTION

# [IMPL-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [ARCH-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [REQ-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH]
# How: Cross-IMPL — BIN_MAIN delegates to CLI_RUN ([IMPL-TREEGREP_CLI]); help prints CLI.help_text = concise_usage_text + CliHelp.synopsis_and_flags_body ([IMPL-TREEGREP_DECORATED_HELP_DISPLAY]); ORDER: concise first, --- CLI usage ---, SYNOPSIS_AND_FLAGS_BODY (includes content cap UX per [REQ-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX]); SHARED_DATA: ARGV only.
PROCEDURE BIN_MAIN(argv):
  # [IMPL-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [ARCH-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH] [REQ-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH]
  # How: entry point delegates argv to CLI_RUN and exits with its status.
  Contract:
    INPUT: argv — list of command-line strings
    OUTPUT: process exit code from CLI_RUN (0 help, 1 usage, 2 library error)
    PRE: argv is a list
    POST: process exits with CLI_RUN status; no search when help branch taken inside CLI_RUN
    EFFECTS: Process — delegates to CLI_RUN and exits with its status
    FAILURE_MODES: USAGE_ERROR; LIBRARY_STANDARD_ERROR
  EXIT process with status CLI_RUN(argv) from [IMPL-TREEGREP_CLI]
END PROCEDURE
