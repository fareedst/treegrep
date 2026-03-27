# frozen_string_literal: true

require "minitest/autorun"
require_relative "../../lib/treegrep/byte_size_parse"

# [IMPL-TREEGREP_BYTE_SIZE_PARSE] [ARCH-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX] [REQ-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX]
class ByteSizeParseTest < Minitest::Test
  # [IMPL-TREEGREP_BYTE_SIZE_PARSE] [ARCH-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX] [REQ-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX]
  # How: PARSE_CAP — binary IEC suffixes 1G / 1GiB / 1GB → 1 GiB.
  def test_1g_equals_one_gib_REQ_TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX
    assert_equal 1_073_741_824, Treegrep::ByteSizeParse.parse_cap("1G")
    assert_equal 1_073_741_824, Treegrep::ByteSizeParse.parse_cap("1g")
    assert_equal 1_073_741_824, Treegrep::ByteSizeParse.parse_cap("1GiB")
    assert_equal 1_073_741_824, Treegrep::ByteSizeParse.parse_cap("1GB")
  end

  # [IMPL-TREEGREP_BYTE_SIZE_PARSE] [ARCH-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX] [REQ-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX]
  # How: PARSE_CAP — M and K suffix multipliers.
  def test_512m_and_100k_REQ_TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX
    assert_equal 512 * 1024**2, Treegrep::ByteSizeParse.parse_cap("512M")
    assert_equal 100 * 1024, Treegrep::ByteSizeParse.parse_cap("100K")
  end

  # [IMPL-TREEGREP_BYTE_SIZE_PARSE] [ARCH-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX] [REQ-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX]
  # How: PARSE_CAP — bare decimal byte count.
  def test_raw_integer_REQ_TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX
    assert_equal 42, Treegrep::ByteSizeParse.parse_cap("42")
    assert_equal 1_073_741_824, Treegrep::ByteSizeParse.parse_cap("1073741824")
  end

  # [IMPL-TREEGREP_BYTE_SIZE_PARSE] [ARCH-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX] [REQ-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX]
  # How: PARSE_CAP — 0 and unlimited/none → omit cap (0).
  def test_zero_and_unlimited_mean_no_cap_REQ_TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX
    assert_equal 0, Treegrep::ByteSizeParse.parse_cap("0")
    assert_equal 0, Treegrep::ByteSizeParse.parse_cap("unlimited")
    assert_equal 0, Treegrep::ByteSizeParse.parse_cap("NONE")
  end

  # [IMPL-TREEGREP_BYTE_SIZE_PARSE] [ARCH-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX] [REQ-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX]
  # How: PARSE_CAP — invalid suffix and empty strip → ArgumentError.
  def test_invalid_suffix_raises_REQ_TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX
    e = assert_raises(ArgumentError) { Treegrep::ByteSizeParse.parse_cap("12x") }
    assert_match(/invalid max content size/i, e.message)
    assert_raises(ArgumentError) { Treegrep::ByteSizeParse.parse_cap("") }
  end

  # [IMPL-TREEGREP_BYTE_SIZE_PARSE] [ARCH-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX] [REQ-TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX]
  # How: PARSE_CAP — negative bare decimal → ArgumentError with "negative" in message (CLI usage diagnostics).
  def test_PARSE_CAP_negative_bare_integer_rejects_with_negative_hint_REQ_TREEGREP_CONTENT_SCAN_SIZE_LIMIT_UX
    err = assert_raises(ArgumentError) { Treegrep::ByteSizeParse.parse_cap("-5") }
    assert_match(/\bnegative\b/i, err.message)
  end
end
