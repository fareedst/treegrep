# frozen_string_literal: true

module Treegrep
  module ContentTextMatch
    class InvalidContentRegexError < StandardError; end

    module_function

    class << self
      private

      # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH]
      # How: True when a positive Integer limit is set and File.size(path_str) is at or above it (no line reads for content hits).
      def skip_content_line_reads_for_byte_cap?(path_str, max_content_file_bytes)
        max_content_file_bytes.is_a?(Integer) &&
          max_content_file_bytes.positive? &&
          File.size(path_str) >= max_content_file_bytes
      end

      # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH] [REQ-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH]
      # How: Prefix sniff only — NUL byte or invalid UTF-8 in first BINARY_SNIFF_PREFIX_BYTES (or whole file if smaller); empty file → not binary.
      BINARY_SNIFF_PREFIX_BYTES = 8192

      # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH] [REQ-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH]
      # How: Maps to essence_pseudocode CONTENT_FILE_SNIFF_BINARY; syscall errors propagate.
      def content_file_sniff_binary?(path_str)
        sz = File.size(path_str)
        return false if sz.zero?

        len = [sz, BINARY_SNIFF_PREFIX_BYTES].min
        sample = File.binread(path_str, len)
        return true if sample.include?("\0")

        sample.force_encoding(Encoding::UTF_8)
        !sample.valid_encoding?
      end
    end

    # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH]
    # How: True when a non-empty content query after strip should be applied; whitespace-only is inactive (no content filter), aligned with file-name empty-query semantics.
    def content_filter_active?(content_query)
      !content_query.to_s.strip.empty?
    end

    # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_INVALID_REGEX_TEXT_MATCH] [REQ-TREEGREP_CONTENT_INVALID_REGEX_TEXT_MATCH]
    # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_REGEX_TEXT_MATCH] [REQ-TREEGREP_CONTENT_REGEX_TEXT_MATCH]
    # How: Compile once before traversal or before matches_in_file line loop; empty/strip-empty pattern is ArgumentError (matches_in_file inactive query path).
    def content_regexp!(content_query)
      q = content_query.to_s
      if q.strip.empty?
        raise ArgumentError,
              "ContentTextMatch.content_regexp!: pattern must not be empty or whitespace-only"
      end

      Regexp.new(q)
    rescue RegexpError => e
      raise InvalidContentRegexError, "Invalid content regex: #{e.message}"
    end

    # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH]
    # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_CASE_SENSITIVE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_CASE_SENSITIVE_TEXT_MATCH]
    # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_CASE_INSENSITIVE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_CASE_INSENSITIVE_TEXT_MATCH]
    # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_SMART_CASE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_SMART_CASE_TEXT_MATCH]
    # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH]
    # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_REGEX_TEXT_MATCH] [REQ-TREEGREP_CONTENT_REGEX_TEXT_MATCH]
    # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH] [REQ-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH]
    # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_INVALID_REGEX_TEXT_MATCH] [REQ-TREEGREP_CONTENT_INVALID_REGEX_TEXT_MATCH]
    # How: After active-query check, regex mode compiles via content_regexp!(q) when regexp omitted — before max-bytes skip, binary sniff (unless include_binary), and line iteration. Optional positive Integer max_content_file_bytes → skip line reads when at/above cap. include_binary false (default) → prefix sniff marks binary → [] with no line hits. Else UTF-8 lines; 1-based line_number; regex → Regexp#match? per line; else literal substring.
    # DEBUG: Caller must use content_filter_active? before scan or pass non-empty query; avoids conflating "no filter" with "zero hits".
    def matches_in_file(path, content_query, case_sensitive: true, smart_case: false, max_content_file_bytes: nil, regex: false,
                        regexp: nil, include_binary: false)
      unless content_filter_active?(content_query)
        raise ArgumentError,
              "ContentTextMatch.matches_in_file requires a non-empty content query after strip"
      end

      q = content_query.to_s
      path_str = path.to_s
      results = []
      if regex
        # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_REGEX_TEXT_MATCH] [REQ-TREEGREP_CONTENT_REGEX_TEXT_MATCH]
        # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_INVALID_REGEX_TEXT_MATCH] [REQ-TREEGREP_CONTENT_INVALID_REGEX_TEXT_MATCH]
        # How: (regexp || content_regexp!(q)) before byte-cap skip and foreach — InvalidContentRegexError names invalid content regex; no lines read on compile failure.
        re = regexp || content_regexp!(q)
        # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH]
        # How: Byte cap only after successful compile so invalid pattern still fails the run (not silenced by oversize skip).
        return [] if skip_content_line_reads_for_byte_cap?(path_str, max_content_file_bytes)
        # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH] [REQ-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH]
        # How: Default policy skips binary before foreach — no partial matches from skipped files.
        if !include_binary && content_file_sniff_binary?(path_str)
          return []
        end
        File.foreach(path_str, chomp: true, encoding: "UTF-8").each_with_index do |line, idx|
          results << { line_number: idx + 1, line: line } if re.match?(line)
        end
        return results
      end

      # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH]
      # How: Literal branch — byte-cap skip before line reads (unchanged from pre-regex behavior).
      return [] if skip_content_line_reads_for_byte_cap?(path_str, max_content_file_bytes)
      # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH] [REQ-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH]
      if !include_binary && content_file_sniff_binary?(path_str)
        return []
      end

      # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_CASE_SENSITIVE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_CASE_SENSITIVE_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_CASE_INSENSITIVE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_CASE_INSENSITIVE_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_SMART_CASE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_SMART_CASE_TEXT_MATCH]
      # How: UTF-8 foreach — per-line smart_case / case_sensitive and substring match (essence_pseudocode FOR block; max gate already applied above).
      File.foreach(path_str, chomp: true, encoding: "UTF-8").each_with_index do |line, idx|
        effective_sensitive = if smart_case
                                # DEBUG: POSIX upper class; case_sensitive ignored ([REQ-TREEGREP_CONTENT_SMART_CASE_TEXT_MATCH]).
                                q.match?(/[[:upper:]]/)
                              else
                                case_sensitive
                              end
        match = if effective_sensitive
                  # DEBUG: exact codepoint case ([REQ-TREEGREP_CONTENT_CASE_SENSITIVE_TEXT_MATCH]).
                  line.include?(q)
                else
                  # DEBUG: Ruby String#downcase — locale tailoring out of scope ([REQ-TREEGREP_CONTENT_CASE_INSENSITIVE_TEXT_MATCH]).
                  line.downcase.include?(q.downcase)
                end
        results << { line_number: idx + 1, line: line } if match
      end
      results
    end
  end
end
