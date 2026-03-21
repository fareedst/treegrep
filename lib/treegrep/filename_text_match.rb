# frozen_string_literal: true

module Treegrep
  module FilenameTextMatch
    module_function

    # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH]
    # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_CASE_SENSITIVE_TEXT_MATCH] [REQ-TREEGREP_FILENAME_CASE_SENSITIVE_TEXT_MATCH]
    # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_CASE_INSENSITIVE_TEXT_MATCH] [REQ-TREEGREP_FILENAME_CASE_INSENSITIVE_TEXT_MATCH]
    # How: FUNCTION FILE_NAME_TEXT_KEEP — empty/strip-empty query passes; else basename substring match;
    # case_sensitive true → include? (exact case); false → downcase on basename and query (letters case-insensitive; locale tailoring out of scope).
    def keep_path?(path, filename_query, case_sensitive: true)
      q = filename_query.to_s
      return true if q.strip.empty?

      base = File.basename(path.to_s)
      if case_sensitive
        # DEBUG: exact codepoint match; not locale-folded.
        base.include?(q)
      else
        # DEBUG: Ruby String#downcase — not locale-specific tailoring ([REQ-TREEGREP_FILENAME_CASE_INSENSITIVE_TEXT_MATCH]).
        base.downcase.include?(q.downcase)
      end
    end
  end
end
