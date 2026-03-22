# frozen_string_literal: true

require "minitest/autorun"
require_relative "../../lib/treegrep/content_text_match"

# test group: default binary skip for content — REQ-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH
class ContentTextMatchBinarySkipTest < Minitest::Test
  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH] [REQ-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH]
  # How: REQ example 1 — image.png binary (NUL in prefix); bytes resemble query on a later line; default include_binary false → no content hits.
  def test_nul_byte_file_skipped_default_policy_even_when_query_matches_later_line_REQ_TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH
    Dir.mktmpdir do |dir|
      path = File.join(dir, "image.png")
      File.binwrite(path, "prefix\0junk\nneedle\n")
      assert_empty Treegrep::ContentTextMatch.matches_in_file(path, "needle", regex: false, smart_case: false, include_binary: false)
    end
  end

  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH] [REQ-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH]
  def test_include_binary_searches_file_with_nul_REQ_TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH
    Dir.mktmpdir do |dir|
      path = File.join(dir, "blob.bin")
      File.binwrite(path, "x\0y\nneedle\n")
      hits = Treegrep::ContentTextMatch.matches_in_file(path, "needle", regex: false, smart_case: false, include_binary: true)
      assert_equal 1, hits.size
      assert_equal 2, hits.first[:line_number]
      assert_equal "needle", hits.first[:line]
    end
  end

  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH] [REQ-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH]
  def test_invalid_utf8_prefix_skipped_by_default_REQ_TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH
    Dir.mktmpdir do |dir|
      path = File.join(dir, "bad.txt")
      # Lone high bit starter — invalid UTF-8; no NUL required.
      File.binwrite(path, "\xC3\x28needle")
      assert_empty Treegrep::ContentTextMatch.matches_in_file(path, "needle", regex: false, smart_case: false, include_binary: false)
    end
  end

  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH] [REQ-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH]
  def test_plain_utf8_text_not_skipped_REQ_TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH
    Dir.mktmpdir do |dir|
      path = File.join(dir, "a.txt")
      File.write(path, "needle here\n")
      hits = Treegrep::ContentTextMatch.matches_in_file(path, "needle", regex: false, smart_case: false, include_binary: false)
      refute_empty hits
    end
  end

  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH] [REQ-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH]
  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_REGEX_TEXT_MATCH] [REQ-TREEGREP_CONTENT_REGEX_TEXT_MATCH]
  def test_regex_mode_respects_binary_skip_REQ_TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH
    Dir.mktmpdir do |dir|
      path = File.join(dir, "b.bin")
      File.binwrite(path, "\0\nfoo123\n")
      assert_empty Treegrep::ContentTextMatch.matches_in_file(path, "foo\\d+", regex: true, include_binary: false)
    end
  end
end
