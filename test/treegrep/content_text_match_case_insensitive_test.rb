# frozen_string_literal: true

require "minitest/autorun"
require_relative "../../lib/treegrep/content_text_match"

# test group: case-insensitive content text — REQ-TREEGREP_CONTENT_CASE_INSENSITIVE_TEXT_MATCH
class ContentTextMatchCaseInsensitiveTest < Minitest::Test
  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_CASE_INSENSITIVE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_CASE_INSENSITIVE_TEXT_MATCH]
  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH]
  # How: REQ example 1 — text mode, case_sensitive false (insensitive); line Token; query token → hit.
  def test_token_query_matches_Token_line_when_insensitive_REQ_TREEGREP_CONTENT_CASE_INSENSITIVE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      path = File.join(tmpdir, "f.txt")
      File.write(path, "Token\n")
      hits = Treegrep::ContentTextMatch.matches_in_file(
        path, "token", case_sensitive: false, regex: false, smart_case: false
      )
      assert_equal 1, hits.size
      assert_equal 1, hits.first[:line_number]
    end
  end

  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_CASE_INSENSITIVE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_CASE_INSENSITIVE_TEXT_MATCH]
  # How: REQ boundary — :line is original file text (substring highlighting out of scope).
  def test_insensitive_hit_line_preserves_original_case_REQ_TREEGREP_CONTENT_CASE_INSENSITIVE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      path = File.join(tmpdir, "f.txt")
      File.write(path, "Token\n")
      hits = Treegrep::ContentTextMatch.matches_in_file(
        path, "token", case_sensitive: false, regex: false, smart_case: false
      )
      assert_equal "Token", hits.first[:line]
    end
  end
end
