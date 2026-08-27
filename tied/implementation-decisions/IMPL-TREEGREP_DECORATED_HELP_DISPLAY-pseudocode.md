# [IMPL-TREEGREP_DECORATED_HELP_DISPLAY] [ARCH-TREEGREP_DECORATED_HELP_DISPLAY] [REQ-TREEGREP_DECORATED_HELP_DISPLAY]
# Summary: DATA SECTION_ROWS of sections and flag rows; COMPUTE max left width; EMIT Usage banner, each section title, padded rows, EXAMPLES_BLOCK, exit codes — plain text only ([REQ-TREEGREP_DECORATED_HELP_DISPLAY]).
# S11 E2E boundary: cli_help_layout_test.rb, usage_help_bin_composition_test.rb --help; not e2e_only ([REQ-MODULE_VALIDATION] [PROC-TEST_STRATEGY] Phase H).

# [IMPL-TREEGREP_DECORATED_HELP_DISPLAY] [ARCH-TREEGREP_DECORATED_HELP_DISPLAY] [REQ-TREEGREP_DECORATED_HELP_DISPLAY]
# How: CONTRACT — static layout data to one help string ([REQ-TREEGREP_DECORATED_HELP_DISPLAY]).
CONTRACT:
  INPUT: none (reads static SECTION_ROWS, EXAMPLES_BLOCK, fixed Usage/requirement lines)
  OUTPUT: multiline String (plain text, no ANSI)

# [IMPL-TREEGREP_DECORATED_HELP_DISPLAY] [ARCH-TREEGREP_DECORATED_HELP_DISPLAY] [REQ-TREEGREP_DECORATED_HELP_DISPLAY] [IMPL-TREEGREP_CLI] [ARCH-TREEGREP_CLI] [REQ-TREEGREP_CLI] [ARCH-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX] [REQ-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX]
# How: Cross-IMPL composition — SYNOPSIS_AND_FLAGS_BODY is consumed by Treegrep::CLI#help_text (IMPL-TREEGREP_CLI) after UsageHelp.concise_usage_text; SECTION_ROWS includes content cap flag rows; ORDER: caller concatenates concise + synopsis; SHARED_DATA: static strings only.

# [IMPL-TREEGREP_DECORATED_HELP_DISPLAY] [ARCH-TREEGREP_DECORATED_HELP_DISPLAY] [REQ-TREEGREP_DECORATED_HELP_DISPLAY]
# How: FUNCTION SYNOPSIS_AND_FLAGS_BODY — builds fixed-column help string from SECTION_ROWS ([REQ-TREEGREP_DECORATED_HELP_DISPLAY]).
FUNCTION SYNOPSIS_AND_FLAGS_BODY():
  # [IMPL-TREEGREP_DECORATED_HELP_DISPLAY] [ARCH-TREEGREP_DECORATED_HELP_DISPLAY] [REQ-TREEGREP_DECORATED_HELP_DISPLAY]
  # How: assemble fixed-column synopsis and flag sections from SECTION_ROWS.
  Contract:
    INPUT: none (reads static SECTION_ROWS, EXAMPLES_BLOCK)
    OUTPUT: multiline String — synopsis, flag sections, examples, exit codes
    PRE: SECTION_ROWS and EXAMPLES_BLOCK are defined
    POST: returned string is plain text with padded flag columns and trailing examples/exit codes
    EFFECTS: Pure string assembly — no I/O
  max_left := MAX length of left strings in SECTION_ROWS
  EMIT "Usage: treegrep [options] [--] [PATH]" and requirement line
  FOR each (title, rows) in SECTION_ROWS:
    EMIT title
    FOR each (left, desc) in rows:
      IF left empty THEN EMIT continuation indent + desc
      ELSE EMIT left + PAD to max_left + gap + desc
  EMIT EXAMPLES_BLOCK
  EMIT exit codes line
  RETURN joined lines
END FUNCTION
