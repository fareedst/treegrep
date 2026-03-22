# frozen_string_literal: true

module Treegrep
  module FilenameTextMatch
    class InvalidFilenameRegexError < StandardError; end

    module_function

    # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_INVALID_REGEX_TEXT_MATCH] [REQ-TREEGREP_FILENAME_INVALID_REGEX_TEXT_MATCH]
    # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_REGEX_TEXT_MATCH] [REQ-TREEGREP_FILENAME_REGEX_TEXT_MATCH]
    # How: Compile once before traversal; empty/whitespace-only pattern is rejected (use keep_path? no-op for no filter).
    def filename_regexp!(filename_query)
      q = filename_query.to_s
      if q.strip.empty?
        raise ArgumentError,
              "FilenameTextMatch.filename_regexp!: pattern must not be empty or whitespace-only"
      end

      Regexp.new(q)
    rescue RegexpError => e
      raise InvalidFilenameRegexError, "Invalid file-name regex: #{e.message}"
    end

    # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH]
    # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_CASE_SENSITIVE_TEXT_MATCH] [REQ-TREEGREP_FILENAME_CASE_SENSITIVE_TEXT_MATCH]
    # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_CASE_INSENSITIVE_TEXT_MATCH] [REQ-TREEGREP_FILENAME_CASE_INSENSITIVE_TEXT_MATCH]
    # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_REGEX_TEXT_MATCH] [REQ-TREEGREP_FILENAME_REGEX_TEXT_MATCH]
    # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_INVALID_REGEX_TEXT_MATCH] [REQ-TREEGREP_FILENAME_INVALID_REGEX_TEXT_MATCH]
    # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_SMART_CASE_TEXT_MATCH] [REQ-TREEGREP_FILENAME_SMART_CASE_TEXT_MATCH]
    # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_INVERT_MATCH_TEXT_MATCH] [REQ-TREEGREP_FILENAME_INVERT_MATCH_TEXT_MATCH]
    # How: FUNCTION FILE_NAME_TEXT_KEEP — empty/strip-empty query passes; else basename substring match;
    # case_sensitive true → include? (exact case); false → downcase on basename and query (letters case-insensitive; locale tailoring out of scope).
    # smart_case true → derive sensitivity from query: any [[:upper:]] → sensitive; else insensitive (case_sensitive ignored).
    # regex true → (regexp || filename_regexp!(q)).match?(basename); case_sensitive and smart_case ignored; invalid pattern → InvalidFilenameRegexError.
    # invert_match true → negate positive basename match; requires active name query — SearchRun.validate_search_run_queries! enforces ([REQ-TREEGREP_FILENAME_INVERT_MATCH_TEXT_MATCH]).
    def keep_path?(path, filename_query, case_sensitive: true, smart_case: false, regex: false, regexp: nil, invert_match: false)
      q = filename_query.to_s
      return true if q.strip.empty?

      base = File.basename(path.to_s)
      positive = if regex
                   # DEBUG: whole-string match is pattern’s job (anchors in q); capture/replace out of scope ([REQ-TREEGREP_FILENAME_REGEX_TEXT_MATCH]).
                   re = regexp || filename_regexp!(q)
                   re.match?(base)
                 else
                   effective_sensitive = if smart_case
                                           # DEBUG: POSIX upper class; not locale-tailored beyond Ruby regexp ([REQ-TREEGREP_FILENAME_SMART_CASE_TEXT_MATCH]).
                                           q.match?(/[[:upper:]]/)
                                         else
                                           case_sensitive
                                         end
                   if effective_sensitive
                     # DEBUG: exact codepoint match; not locale-folded.
                     base.include?(q)
                   else
                     # DEBUG: Ruby String#downcase — not locale-specific tailoring ([REQ-TREEGREP_FILENAME_CASE_INSENSITIVE_TEXT_MATCH]).
                     base.downcase.include?(q.downcase)
                   end
                 end

      invert_match ? !positive : positive
    end
  end
end
