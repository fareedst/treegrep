# [IMPL-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH] [ARCH-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH] [REQ-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH]
# Summary: CLI parse defaults text_style to grouped; VALIDATE_TEXT_STYLE; PLAIN keeps path:line:text; GROUPED builds path headers + TAB-separated escaped hit lines; STRIP text_style/text_color before SearchRoot; COLOR optional on grouped path and line number ([REQ-TREEGREP_SCRIPTING_CONTRACT_TEXT_MATCH]).

# How: FUNCTION VALIDATE_TEXT_STYLE — nil|:plain → :plain; :grouped → :grouped; else InvalidTextStyleError ([REQ-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH]). [IMPL-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH]
FUNCTION VALIDATE_TEXT_STYLE(text_style):
  # [IMPL-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH]
  # How: VALIDATE_TEXT_STYLE — Layer B active block.
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  ...

# How: FUNCTION ESCAPE_GROUPED_BODY — backslash via block gsub then \r \n \t ([REQ-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH]). [IMPL-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH]
END FUNCTION
FUNCTION ESCAPE_GROUPED_BODY(line_text):
  # [IMPL-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH]
  # How: ESCAPE_GROUPED_BODY — Layer B active block.
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  ...

# How: PROCEDURE BUILD_GROUPED_CONTENT_LINES — group records by path order; blank between files; FORMAT_PATH_LINE and FORMAT_HIT_LINE ([REQ-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH]). [IMPL-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH]
END FUNCTION
PROCEDURE BUILD_GROUPED_CONTENT_LINES(records, text_color):
  # [IMPL-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH]
  # How: BUILD_GROUPED_CONTENT_LINES — Layer B active block.
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
  ...

# How: COLLECT_CONTENT_TEXT_LISTING — delete text_style and text_color; hit_records; branch plain vs grouped ([REQ-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH]).
END PROCEDURE
