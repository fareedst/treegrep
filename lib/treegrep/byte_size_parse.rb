# frozen_string_literal: true

module Treegrep
  # [IMPL-TREEGREP_BYTE_SIZE_PARSE] [ARCH-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX] [REQ-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX]
  # Binary (IEC-style) suffixes: K=1024, M=1024², G=1024³, T=1024⁴. Aliases: KB/KiB, MB/MiB, GB/GiB, TB/TiB.
  module ByteSizeParse
    module_function

    # [IMPL-TREEGREP_BYTE_SIZE_PARSE] [ARCH-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX] [REQ-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX]
    # How: Returns Integer byte cap; 0 means no cap (CLI maps to omitting the gate). Raises ArgumentError on invalid input.
    SUFFIX_MULTIPLIER = {
      "tib" => 1024**4, "gib" => 1024**3, "mib" => 1024**2, "kib" => 1024,
      "tb" => 1024**4, "gb" => 1024**3, "mb" => 1024**2, "kb" => 1024,
      "t" => 1024**4, "g" => 1024**3, "m" => 1024**2, "k" => 1024
    }.freeze

    SORTED_SUFFIXES = SUFFIX_MULTIPLIER.keys.sort_by { |k| -k.length }.freeze

    # Unsigned decimal string (no sign); reused for bare bytes and numeric prefix before suffix.
    DECIMAL_STRING = /\A\d+\z/.freeze
    # Negative bare integer (e.g. "-5") — distinct from invalid suffix forms.
    NEGATIVE_BARE_DECIMAL = /\A-\d+\z/.freeze

    def parse_cap(str)
      s = str.to_s.strip
      raise ArgumentError, "empty max content size" if s.empty?

      low = s.downcase
      return 0 if %w[unlimited none].include?(low)

      # [IMPL-TREEGREP_BYTE_SIZE_PARSE] [ARCH-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX] [REQ-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX]
      # How: negative bare integer — not a valid cap; message names "negative" for CLI usage diagnostics.
      raise ArgumentError, "negative max content size is not allowed: #{str.inspect}" if NEGATIVE_BARE_DECIMAL.match?(s)

      return Integer(s, 10) if DECIMAL_STRING.match?(s)

      SORTED_SUFFIXES.each do |suffix|
        next unless low.end_with?(suffix)

        num = low[0, low.length - suffix.length].strip
        next if num.empty?
        next unless DECIMAL_STRING.match?(num)

        return Integer(num, 10) * SUFFIX_MULTIPLIER[suffix]
      end

      raise ArgumentError, "invalid max content size: #{str.inspect}"
    end
  end
end
