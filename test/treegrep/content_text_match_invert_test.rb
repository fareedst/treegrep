# frozen_string_literal: true

require "minitest/autorun"
require_relative "../../lib/treegrep/content_text_match"

# REQ-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH
class ContentTextMatchInvertTest < Minitest::Test
  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH] [REQ-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH]
  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH]
  # How: Scanned files still return hit rows; SearchMatch applies invert to empty vs non-empty (essence gate).
  def test_invert_scan_still_returns_hit_rows_when_literal_matches_REQ_TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH
    Dir.mktmpdir do |dir|
      a = File.join(dir, "a.txt")
      b = File.join(dir, "b.txt")
      File.write(a, "token\n")
      File.write(b, "other\n")
      refute_empty Treegrep::ContentTextMatch.matches_in_file(a, "token", regex: false, smart_case: false, invert_match: true)
      assert_empty Treegrep::ContentTextMatch.matches_in_file(b, "token", regex: false, smart_case: false, invert_match: true)
    end
  end

  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH] [REQ-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH]
  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH] [REQ-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH]
  def test_binary_skipped_returns_nil_not_empty_array_when_invert_REQ_TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH
    Dir.mktmpdir do |dir|
      path = File.join(dir, "image.png")
      File.binwrite(path, "prefix\0junk\nneedle\n")
      assert_nil Treegrep::ContentTextMatch.matches_in_file(
        path, "needle", regex: false, smart_case: false, include_binary: false, invert_match: true
      )
    end
  end

  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH] [REQ-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH]
  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH]
  def test_byte_cap_skipped_returns_nil_when_invert_REQ_TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH
    Dir.mktmpdir do |dir|
      path = File.join(dir, "capped.txt")
      File.write(path, "token\n")
      sz = File.size(path)
      assert_nil Treegrep::ContentTextMatch.matches_in_file(
        path, "token", regex: false, smart_case: false, max_content_file_bytes: sz, invert_match: true
      )
    end
  end

  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH] [REQ-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH]
  def test_without_invert_binary_still_empty_array_REQ_TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH
    Dir.mktmpdir do |dir|
      path = File.join(dir, "image.png")
      File.binwrite(path, "prefix\0junk\nneedle\n")
      hits = Treegrep::ContentTextMatch.matches_in_file(path, "needle", regex: false, smart_case: false, include_binary: false)
      assert_equal [], hits
    end
  end
end
