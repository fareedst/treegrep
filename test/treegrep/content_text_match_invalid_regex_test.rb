# frozen_string_literal: true

require "minitest/autorun"
require_relative "../../lib/treegrep/content_text_match"

# test group: invalid content regex — REQ-TREEGREP_CONTENT_INVALID_REGEX_TEXT_MATCH
class ContentTextMatchInvalidRegexTest < Minitest::Test
  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_INVALID_REGEX_TEXT_MATCH] [REQ-TREEGREP_CONTENT_INVALID_REGEX_TEXT_MATCH]
  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_REGEX_TEXT_MATCH] [REQ-TREEGREP_CONTENT_REGEX_TEXT_MATCH]
  # How: Example 1 — '(' invalid; message names content regex.
  def test_open_paren_content_regexp_bang_raises_invalid_REQ_TREEGREP_CONTENT_INVALID_REGEX_TEXT_MATCH
    err = assert_raises(Treegrep::ContentTextMatch::InvalidContentRegexError) do
      Treegrep::ContentTextMatch.content_regexp!("(")
    end
    assert_match(/invalid content regex/i, err.message)
  end

  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_INVALID_REGEX_TEXT_MATCH] [REQ-TREEGREP_CONTENT_INVALID_REGEX_TEXT_MATCH]
  def test_matches_in_file_regex_mode_invalid_pattern_raises_REQ_TREEGREP_CONTENT_INVALID_REGEX_TEXT_MATCH
    Dir.mktmpdir do |dir|
      path = File.join(dir, "a.txt")
      File.write(path, "hello\n")
      assert_raises(Treegrep::ContentTextMatch::InvalidContentRegexError) do
        Treegrep::ContentTextMatch.matches_in_file(path, "(", regex: true)
      end
    end
  end

  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_INVALID_REGEX_TEXT_MATCH] [REQ-TREEGREP_CONTENT_INVALID_REGEX_TEXT_MATCH]
  # How: Compile before scan — invalid pattern raises even when file would otherwise yield hits.
  def test_invalid_regex_raises_before_any_line_read_REQ_TREEGREP_CONTENT_INVALID_REGEX_TEXT_MATCH
    Dir.mktmpdir do |dir|
      path = File.join(dir, "a.txt")
      File.write(path, "matchable\n")
      assert_raises(Treegrep::ContentTextMatch::InvalidContentRegexError) do
        Treegrep::ContentTextMatch.matches_in_file(path, "[", regex: true)
      end
    end
  end

  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_INVALID_REGEX_TEXT_MATCH] [REQ-TREEGREP_CONTENT_INVALID_REGEX_TEXT_MATCH]
  def test_content_regexp_bang_valid_returns_regexp_REQ_TREEGREP_CONTENT_INVALID_REGEX_TEXT_MATCH
    re = Treegrep::ContentTextMatch.content_regexp!("^a$")
    assert_instance_of Regexp, re
    assert re.match?("a")
  end

  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_INVALID_REGEX_TEXT_MATCH] [REQ-TREEGREP_CONTENT_INVALID_REGEX_TEXT_MATCH]
  def test_content_regexp_bang_empty_raises_argument_error_REQ_TREEGREP_CONTENT_INVALID_REGEX_TEXT_MATCH
    assert_raises(ArgumentError) do
      Treegrep::ContentTextMatch.content_regexp!("")
    end
  end

  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_INVALID_REGEX_TEXT_MATCH] [REQ-TREEGREP_CONTENT_INVALID_REGEX_TEXT_MATCH]
  # How: Compile precedes max-bytes gate in regex mode — invalid pattern fails even when file is over cap.
  def test_invalid_regex_raises_even_when_file_over_max_bytes_REQ_TREEGREP_CONTENT_INVALID_REGEX_TEXT_MATCH
    Dir.mktmpdir do |dir|
      path = File.join(dir, "big.txt")
      File.write(path, "#{'x' * 80}\n")
      limit = 50
      assert_operator File.size(path), :>=, limit
      assert_raises(Treegrep::ContentTextMatch::InvalidContentRegexError) do
        Treegrep::ContentTextMatch.matches_in_file(path, "(", regex: true, max_content_file_bytes: limit)
      end
    end
  end
end
