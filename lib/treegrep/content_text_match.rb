# frozen_string_literal: true

module Treegrep
  module ContentTextMatch
    class InvalidContentRegexError < StandardError; end

    module_function

    class << self
      private

      # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH] [REQ-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH]
      # How: Prefix sniff only — NUL byte or invalid UTF-8 in first BINARY_SNIFF_PREFIX_BYTES (or whole file if smaller); empty file → not binary.
      BINARY_SNIFF_PREFIX_BYTES = 8192

      # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH]
      # How: True when a positive Integer limit is set and byte_size is at or above it (no line reads for content hits).
      def skip_content_scan_for_byte_cap_on_size?(byte_size, max_content_file_bytes)
        max_content_file_bytes.is_a?(Integer) &&
          max_content_file_bytes.positive? &&
          byte_size >= max_content_file_bytes
      end

      # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH]
      # How: File.size(path_str) forwarded to skip_content_scan_for_byte_cap_on_size? ([REQ-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH]).
      def skip_content_line_reads_for_byte_cap?(path_str, max_content_file_bytes)
        skip_content_scan_for_byte_cap_on_size?(File.size(path_str), max_content_file_bytes)
      end

      # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH] [REQ-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH]
      # How: Maps to essence_pseudocode CONTENT_FILE_SNIFF_BINARY; syscall errors propagate unless caller rescues ([REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]).
      def content_file_sniff_binary?(path_str)
        sz = File.size(path_str)
        return false if sz.zero?

        len = [sz, BINARY_SNIFF_PREFIX_BYTES].min
        sample = File.binread(path_str, len)
        return true if sample.include?("\0")

        sample.force_encoding(Encoding::UTF_8)
        !sample.valid_encoding?
      end

      # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH] [REQ-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH]
      # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH]
      # How: Prefix sniff on in-memory bytes — same NUL / invalid UTF-8 policy as content_file_sniff_binary? ([REQ-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH]).
      def content_blob_sniff_binary?(blob_str)
        sz = blob_str.bytesize
        return false if sz.zero?

        len = [sz, BINARY_SNIFF_PREFIX_BYTES].min
        sample = blob_str.byteslice(0, len)
        return true if sample.include?("\0")

        sample.force_encoding(Encoding::UTF_8)
        !sample.valid_encoding?
      end

      # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH]
      # [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
      # How: Body of matches_in_file after active-query check; Errno::EACCES / EPERM propagate to outer rescue when permission_behavior is warn_and_continue.
      def matches_in_file_body(path_str, q, case_sensitive:, smart_case:, max_content_file_bytes:, regex:, regexp:, include_binary:, whole_word:, invert_match:)
        results = []
        if regex
          # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_REGEX_TEXT_MATCH] [REQ-TREEGREP_CONTENT_REGEX_TEXT_MATCH]
          # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_INVALID_REGEX_TEXT_MATCH] [REQ-TREEGREP_CONTENT_INVALID_REGEX_TEXT_MATCH]
          # How: (regexp || content_regexp!(q)) before byte-cap skip and foreach — InvalidContentRegexError names invalid content regex; no lines read on compile failure.
          re = regexp || content_regexp!(q)
          # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH]
          # How: Byte cap only after successful compile so invalid pattern still fails the run (not silenced by oversize skip).
          if skip_content_line_reads_for_byte_cap?(path_str, max_content_file_bytes)
            return nil if invert_match

            return []
          end
          # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH] [REQ-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH]
          # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH] [REQ-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH]
          # How: Default policy skips binary before foreach — no partial matches from skipped files; invert_match true → nil (not treated as non-matching text).
          if !include_binary && content_file_sniff_binary?(path_str)
            return nil if invert_match

            return []
          end
          File.foreach(path_str, chomp: true, encoding: "UTF-8").each_with_index do |line, idx|
            results << { line_number: idx + 1, line: line } if re.match?(line)
          end
          return results
        end

        # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH]
        # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH] [REQ-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH]
        # How: Literal branch — byte-cap skip before line reads; invert_match true → nil when suppressed.
        if skip_content_line_reads_for_byte_cap?(path_str, max_content_file_bytes)
          return nil if invert_match

          return []
        end
        # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH] [REQ-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH]
        # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH] [REQ-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH]
        if !include_binary && content_file_sniff_binary?(path_str)
          return nil if invert_match

          return []
        end

        # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_CASE_SENSITIVE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_CASE_SENSITIVE_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_CASE_INSENSITIVE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_CASE_INSENSITIVE_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_SMART_CASE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_SMART_CASE_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_WHOLE_WORD_TEXT_MATCH] [REQ-TREEGREP_CONTENT_WHOLE_WORD_TEXT_MATCH]
        # How: UTF-8 foreach — per-line smart_case / case_sensitive; whole_word true → \b-escaped literal regexp with case flag; else substring match (max gate already applied above).
        File.foreach(path_str, chomp: true, encoding: "UTF-8").each_with_index do |line, idx|
          effective_sensitive = if smart_case
                                  # DEBUG: POSIX upper class; case_sensitive ignored ([REQ-TREEGREP_CONTENT_SMART_CASE_TEXT_MATCH]).
                                  q.match?(/[[:upper:]]/)
                                else
                                  case_sensitive
                                end
          match = if whole_word
                    # DEBUG: Word boundaries; same case policy as substring branch ([REQ-TREEGREP_CONTENT_WHOLE_WORD_TEXT_MATCH]).
                    flags = effective_sensitive ? 0 : Regexp::IGNORECASE
                    Regexp.new("\\b#{Regexp.escape(q)}\\b", flags).match?(line)
                  elsif effective_sensitive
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

      # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH]
      # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH]
      # How: Same line-matching rules as matches_in_file_body but over an in-memory blob (git cat-file output — [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH]).
      def matches_in_string_body(blob_str, q, case_sensitive:, smart_case:, max_content_file_bytes:, regex:, regexp:, include_binary:, whole_word:, invert_match:)
        byte_size = blob_str.bytesize
        results = []
        if regex
          re = regexp || content_regexp!(q)
          if skip_content_scan_for_byte_cap_on_size?(byte_size, max_content_file_bytes)
            return nil if invert_match

            return []
          end
          if !include_binary && content_blob_sniff_binary?(blob_str)
            return nil if invert_match

            return []
          end
          utf8_each_line_chomp(blob_str).each_with_index do |line, idx|
            results << { line_number: idx + 1, line: line } if re.match?(line)
          end
          return results
        end

        if skip_content_scan_for_byte_cap_on_size?(byte_size, max_content_file_bytes)
          return nil if invert_match

          return []
        end
        if !include_binary && content_blob_sniff_binary?(blob_str)
          return nil if invert_match

          return []
        end

        utf8_each_line_chomp(blob_str).each_with_index do |line, idx|
          effective_sensitive = if smart_case
                                  q.match?(/[[:upper:]]/)
                                else
                                  case_sensitive
                                end
          match = if whole_word
                    flags = effective_sensitive ? 0 : Regexp::IGNORECASE
                    Regexp.new("\\b#{Regexp.escape(q)}\\b", flags).match?(line)
                  elsif effective_sensitive
                    line.include?(q)
                  else
                    line.downcase.include?(q.downcase)
                  end
          results << { line_number: idx + 1, line: line } if match
        end
        results
      end

      # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH]
      # How: UTF-8 line iterator with replacement for invalid bytes (blob may be ASCII-8BIT from git).
      def utf8_each_line_chomp(blob_str)
        s = blob_str.dup.force_encoding(Encoding::UTF_8)
        s = blob_str.encode(Encoding::UTF_8, invalid: :replace, undef: :replace) unless s.valid_encoding?
        s.each_line(chomp: true)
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
    # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_WHOLE_WORD_TEXT_MATCH] [REQ-TREEGREP_CONTENT_WHOLE_WORD_TEXT_MATCH]
    # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH]
    # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_REGEX_TEXT_MATCH] [REQ-TREEGREP_CONTENT_REGEX_TEXT_MATCH]
    # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH] [REQ-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH]
    # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH] [REQ-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH]
    # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_INVALID_REGEX_TEXT_MATCH] [REQ-TREEGREP_CONTENT_INVALID_REGEX_TEXT_MATCH]
    # [IMPL-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH]
    # [IMPL-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]
    # [IMPL-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] [ARCH-TREEGREP_PERMISSION_FAIL_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_FAIL_TEXT_MATCH]
    # How: After active-query check, regex mode compiles via content_regexp!(q) when regexp omitted — before max-bytes skip, binary sniff (unless include_binary), and line iteration (whole_word ignored in regex mode [REQ-TREEGREP_CONTENT_WHOLE_WORD_TEXT_MATCH]). Optional positive Integer max_content_file_bytes → skip line reads when at/above cap. include_binary false (default) → prefix sniff marks binary → [] with no line hits (nil when invert_match [REQ-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH] — suppressed scans are not inverted into eligibility). Else UTF-8 lines; 1-based line_number; regex → Regexp#match? per line; else literal substring or whole-word Regexp (\b + Regexp.escape(q) + \b) when whole_word true. When invert_match is false, return value is always an Array (possibly empty); when true, nil means scan suppressed. permission_behavior :warn_and_continue or :silent_skip — Errno::EACCES / EPERM during reads → :unreadable ([REQ-TREEGREP_PERMISSION_WARN_CONTINUE_TEXT_MATCH] [REQ-TREEGREP_PERMISSION_SILENT_SKIP_TEXT_MATCH]); caller records paths only when warn_and_continue.
    # DEBUG: Caller must use content_filter_active? before scan or pass non-empty query; avoids conflating "no filter" with "zero hits".
    # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH]
    # How: No working-tree file → empty hits (not :unreadable); no git history reads ([REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_WORKING_TREE_CONTENT_TEXT_MATCH]).
    def matches_in_file(path, content_query, case_sensitive: true, smart_case: false, max_content_file_bytes: nil, regex: false,
                        regexp: nil, include_binary: false, whole_word: false, invert_match: false, permission_behavior: :fail_fast)
      unless content_filter_active?(content_query)
        raise ArgumentError,
              "ContentTextMatch.matches_in_file requires a non-empty content query after strip"
      end

      q = content_query.to_s
      path_str = path.to_s
      return [] unless File.file?(path_str)

      begin
        matches_in_file_body(path_str, q, case_sensitive: case_sensitive, smart_case: smart_case,
                             max_content_file_bytes: max_content_file_bytes, regex: regex, regexp: regexp,
                             include_binary: include_binary, whole_word: whole_word, invert_match: invert_match)
      rescue Errno::ENOENT
        []
      rescue Errno::EACCES, Errno::EPERM
        raise unless Treegrep::SearchRun.read_permission_failure_soft?(permission_behavior)

        :unreadable
      end
    end

    # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH]
    # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH]
    # How: In-memory blob scan — same regex/literal/binary/max-bytes/invert rules as matches_in_file ([REQ-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SNAPSHOT_CONTENT_TEXT_MATCH]); no filesystem reads.
    def matches_in_blob(blob_string, content_query, case_sensitive: true, smart_case: false, max_content_file_bytes: nil, regex: false,
                        regexp: nil, include_binary: false, whole_word: false, invert_match: false, permission_behavior: :fail_fast)
      unless content_filter_active?(content_query)
        raise ArgumentError,
              "ContentTextMatch.matches_in_blob requires a non-empty content query after strip"
      end

      q = content_query.to_s
      blob = blob_string.to_s
      begin
        matches_in_string_body(blob, q, case_sensitive: case_sensitive, smart_case: smart_case,
                               max_content_file_bytes: max_content_file_bytes, regex: regex, regexp: regexp,
                               include_binary: include_binary, whole_word: whole_word, invert_match: invert_match)
      rescue Errno::EACCES, Errno::EPERM
        raise unless Treegrep::SearchRun.read_permission_failure_soft?(permission_behavior)

        :unreadable
      end
    end
  end
end
