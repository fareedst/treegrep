# frozen_string_literal: true

module Treegrep
  module ContentTextMatch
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
    end

    # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH]
    # How: True when a non-empty content query after strip should be applied; whitespace-only is inactive (no content filter), aligned with file-name empty-query semantics.
    def content_filter_active?(content_query)
      !content_query.to_s.strip.empty?
    end

    # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH]
    # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_CASE_SENSITIVE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_CASE_SENSITIVE_TEXT_MATCH]
    # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_CASE_INSENSITIVE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_CASE_INSENSITIVE_TEXT_MATCH]
    # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_SMART_CASE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_SMART_CASE_TEXT_MATCH]
    # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH]
    # How: After active-query check, optional positive Integer max_content_file_bytes → FILE_BYTE_SIZE via File.size on same path string; if sz >= max return [] before foreach. Else UTF-8 lines; 1-based line_number; literal substring; smart_case / case_sensitive per sibling ARCH/REQ.
    # DEBUG: Caller must use content_filter_active? before scan or pass non-empty query; avoids conflating "no filter" with "zero hits".
    def matches_in_file(path, content_query, case_sensitive: true, smart_case: false, max_content_file_bytes: nil)
      unless content_filter_active?(content_query)
        raise ArgumentError,
              "ContentTextMatch.matches_in_file requires a non-empty content query after strip"
      end

      q = content_query.to_s
      path_str = path.to_s
      # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH]
      # How: Delegate FILE_BYTE_SIZE gate to skip_content_line_reads_for_byte_cap? (essence_pseudocode).
      return [] if skip_content_line_reads_for_byte_cap?(path_str, max_content_file_bytes)

      results = []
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
