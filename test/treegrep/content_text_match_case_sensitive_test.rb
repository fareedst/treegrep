# frozen_string_literal: true

require "minitest/autorun"
require_relative "../../lib/treegrep/content_text_match"

# test group: case-sensitive content text — REQ-TREEGREP_CONTENT_CASE_SENSITIVE_TEXT_MATCH
class ContentTextMatchCaseSensitiveTest < Minitest::Test
  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_CASE_SENSITIVE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_CASE_SENSITIVE_TEXT_MATCH]
  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH]
  # How: Lowercase query does not match line Token when case_sensitive true.
  def test_token_query_does_not_match_Token_line_REQ_TREEGREP_CONTENT_CASE_SENSITIVE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      path = File.join(tmpdir, "f.txt")
      File.write(path, "Token\n")
      assert_empty Treegrep::ContentTextMatch.matches_in_file(path, "token", case_sensitive: true)
    end
  end

  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_CASE_SENSITIVE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_CASE_SENSITIVE_TEXT_MATCH]
  def test_Token_query_matches_Token_line_REQ_TREEGREP_CONTENT_CASE_SENSITIVE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      path = File.join(tmpdir, "f.txt")
      File.write(path, "Token\n")
      hits = Treegrep::ContentTextMatch.matches_in_file(path, "Token", case_sensitive: true)
      assert_equal 1, hits.size
      assert_equal 1, hits.first[:line_number]
      assert_equal "Token", hits.first[:line]
    end
  end

  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_CASE_SENSITIVE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_CASE_SENSITIVE_TEXT_MATCH]
  # How: Reported line preserves on-disk string (boundary — original file content).
  def test_matching_line_is_original_file_content_REQ_TREEGREP_CONTENT_CASE_SENSITIVE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      path = File.join(tmpdir, "f.txt")
      File.write(path, "prefix Token suffix\n")
      hits = Treegrep::ContentTextMatch.matches_in_file(path, "Token", case_sensitive: true)
      assert_equal "prefix Token suffix", hits.first[:line]
    end
  end

  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_CASE_SENSITIVE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_CASE_SENSITIVE_TEXT_MATCH]
  def test_default_case_sensitive_true_same_as_explicit_REQ_TREEGREP_CONTENT_CASE_SENSITIVE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      path = File.join(tmpdir, "f.txt")
      File.write(path, "Token\n")
      assert_empty Treegrep::ContentTextMatch.matches_in_file(path, "token")
      refute_empty Treegrep::ContentTextMatch.matches_in_file(path, "Token")
    end
  end

  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_CASE_SENSITIVE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_CASE_SENSITIVE_TEXT_MATCH]
  # How: Non-letters match literally in sensitive branch.
  def test_non_letter_query_matched_literally_REQ_TREEGREP_CONTENT_CASE_SENSITIVE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      path = File.join(tmpdir, "f.txt")
      File.write(path, "a_b\n")
      hits = Treegrep::ContentTextMatch.matches_in_file(path, "_", case_sensitive: true)
      assert_equal 1, hits.size
      assert_equal "a_b", hits.first[:line]
    end
  end

end
