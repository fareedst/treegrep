# frozen_string_literal: true

require "minitest/autorun"
require_relative "../../lib/treegrep/content_text_match"

# REQ-TREEGREP_CONTENT_WHOLE_WORD_TEXT_MATCH — text mode only; empty query out of band (content_filter_active? false)
class ContentTextMatchWholeWordTest < Minitest::Test
  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_WHOLE_WORD_TEXT_MATCH] [REQ-TREEGREP_CONTENT_WHOLE_WORD_TEXT_MATCH]
  # How: Inactive content filter — same ArgumentError as without whole_word; whole_word is not consulted ([REQ-TREEGREP_CONTENT_WHOLE_WORD_TEXT_MATCH] boundary).
  def test_empty_content_query_raises_even_when_whole_word_true_REQ_TREEGREP_CONTENT_WHOLE_WORD_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      path = File.join(tmpdir, "t.txt")
      File.write(path, "token\n")
      err = assert_raises(ArgumentError) do
        Treegrep::ContentTextMatch.matches_in_file(path, "", regex: false, whole_word: true)
      end
      assert_match(/non-empty content query/i, err.message)
    end
  end

  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_WHOLE_WORD_TEXT_MATCH] [REQ-TREEGREP_CONTENT_WHOLE_WORD_TEXT_MATCH]
  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH]
  def test_token_line_whole_word_matches_standalone_not_substring_inside_tokenizer_REQ_TREEGREP_CONTENT_WHOLE_WORD_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      path = File.join(tmpdir, "t.txt")
      File.write(path, "token tokenizer token\n")
      hits = Treegrep::ContentTextMatch.matches_in_file(
        path, "token", regex: false, smart_case: false, whole_word: true
      )
      assert_equal 1, hits.size
      assert_equal "token tokenizer token", hits.first[:line]
    end
  end

  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_WHOLE_WORD_TEXT_MATCH] [REQ-TREEGREP_CONTENT_WHOLE_WORD_TEXT_MATCH]
  def test_tokenizer_only_no_whole_word_hit_REQ_TREEGREP_CONTENT_WHOLE_WORD_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      path = File.join(tmpdir, "t.txt")
      File.write(path, "tokenizer\n")
      assert_empty Treegrep::ContentTextMatch.matches_in_file(
        path, "token", regex: false, smart_case: false, whole_word: true
      )
    end
  end

  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_WHOLE_WORD_TEXT_MATCH] [REQ-TREEGREP_CONTENT_WHOLE_WORD_TEXT_MATCH]
  def test_substring_without_whole_word_still_matches_inside_tokenizer_REQ_TREEGREP_CONTENT_WHOLE_WORD_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      path = File.join(tmpdir, "t.txt")
      File.write(path, "tokenizer\n")
      refute_empty Treegrep::ContentTextMatch.matches_in_file(
        path, "token", regex: false, smart_case: false, whole_word: false
      )
    end
  end

  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_WHOLE_WORD_TEXT_MATCH] [REQ-TREEGREP_CONTENT_WHOLE_WORD_TEXT_MATCH]
  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_REGEX_TEXT_MATCH] [REQ-TREEGREP_CONTENT_REGEX_TEXT_MATCH]
  def test_regex_mode_whole_word_true_still_uses_plain_regex_REQ_TREEGREP_CONTENT_WHOLE_WORD_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      path = File.join(tmpdir, "t.txt")
      File.write(path, "tokenizer\n")
      hits = Treegrep::ContentTextMatch.matches_in_file(
        path, "token", regex: true, whole_word: true
      )
      refute_empty hits, "regex mode ignores whole_word — substring match remains"
    end
  end

  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_WHOLE_WORD_TEXT_MATCH] [REQ-TREEGREP_CONTENT_WHOLE_WORD_TEXT_MATCH]
  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_CASE_INSENSITIVE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_CASE_INSENSITIVE_TEXT_MATCH]
  def test_whole_word_case_insensitive_REQ_TREEGREP_CONTENT_WHOLE_WORD_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      path = File.join(tmpdir, "t.txt")
      File.write(path, "Token tok\n")
      hits = Treegrep::ContentTextMatch.matches_in_file(
        path, "token", regex: false, smart_case: false, case_sensitive: false, whole_word: true
      )
      assert_equal 1, hits.size
    end
  end
end
