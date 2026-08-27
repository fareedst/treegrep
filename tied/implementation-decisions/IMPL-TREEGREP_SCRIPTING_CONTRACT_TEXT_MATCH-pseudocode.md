# [IMPL-TREEGREP_SCRIPTING_CONTRACT_TEXT_MATCH] [ARCH-TREEGREP_SCRIPTING_CONTRACT_TEXT_MATCH] [REQ-TREEGREP_SCRIPTING_CONTRACT_TEXT_MATCH]
# Summary: EMIT stderr header before search stdout; COLOR policy for text ([REQ-TREEGREP_SCRIPTING_CONTRACT_TEXT_MATCH]).
# S11 E2E boundary: scripting_contract_test.rb; not e2e_only ([REQ-MODULE_VALIDATION] [PROC-TEST_STRATEGY] Phase H).

# [IMPL-TREEGREP_SCRIPTING_CONTRACT_TEXT_MATCH] [ARCH-TREEGREP_SCRIPTING_CONTRACT_TEXT_MATCH] [REQ-TREEGREP_SCRIPTING_CONTRACT_TEXT_MATCH]
# How: RUN_SEARCH first line — unless no_header, WARN report line ([REQ-TREEGREP_SCRIPTING_CONTRACT_TEXT_MATCH]).
PROCEDURE RUN_SEARCH:
  Contract:
    INPUT: opts map with :no_header and search result lines
    OUTPUT: formatted matches on stdout; optional stderr report header
    PRE: opts is a map; search results are ready to format
    POST: when not no_header, stderr report header precedes stdout body; stdout carries matches only
    EFFECTS: I/O — writes to stderr and stdout
  IF NOT opts[:no_header] THEN EMIT_STDERR_REPORT_HEADER END IF
  LET text_color := STDOUT_TEXT_COLOR_ENABLED(opts)
  PRINT formatted matches to stdout only
END PROCEDURE

# [IMPL-TREEGREP_SCRIPTING_CONTRACT_TEXT_MATCH] [ARCH-TREEGREP_SCRIPTING_CONTRACT_TEXT_MATCH] [REQ-TREEGREP_SCRIPTING_CONTRACT_TEXT_MATCH]
# How: NO_COLOR or --no-color → false; else tty ([REQ-TREEGREP_SCRIPTING_CONTRACT_TEXT_MATCH]).
FUNCTION STDOUT_TEXT_COLOR_ENABLED(opts) -> Boolean:
  # [IMPL-TREEGREP_SCRIPTING_CONTRACT_TEXT_MATCH] [ARCH-TREEGREP_SCRIPTING_CONTRACT_TEXT_MATCH] [REQ-TREEGREP_SCRIPTING_CONTRACT_TEXT_MATCH]
  # How: resolve whether stdout text color is enabled per NO_COLOR and tty policy.
  Contract:
    INPUT: opts map with optional :no_color; ENV may contain NO_COLOR
    OUTPUT: Boolean — true when ANSI color is permitted for stdout text
    PRE: opts is a map
    POST: returns false when opts[:no_color] or ENV["NO_COLOR"] is set; else reflects $stdout.tty?
    EFFECTS: Pure read of opts and environment; no writes
  RETURN false IF opts[:no_color] OR ENV["NO_COLOR"] non-empty
  RETURN $stdout.tty?
END FUNCTION
