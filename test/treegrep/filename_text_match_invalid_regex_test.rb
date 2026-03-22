# frozen_string_literal: true

require "minitest/autorun"
require_relative "../../lib/treegrep/filename_text_match"

# test group: invalid file-name regex — REQ-TREEGREP_FILENAME_INVALID_REGEX_TEXT_MATCH
class FilenameTextMatchInvalidRegexTest < Minitest::Test
  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_INVALID_REGEX_TEXT_MATCH] [REQ-TREEGREP_FILENAME_INVALID_REGEX_TEXT_MATCH]
  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_REGEX_TEXT_MATCH] [REQ-TREEGREP_FILENAME_REGEX_TEXT_MATCH]
  # How: Example 1 — '[' is invalid; typed error; message states invalid regex.
  def test_open_bracket_filename_regexp_bang_raises_invalid_REQ_TREEGREP_FILENAME_INVALID_REGEX_TEXT_MATCH
    err = assert_raises(Treegrep::FilenameTextMatch::InvalidFilenameRegexError) do
      Treegrep::FilenameTextMatch.filename_regexp!("[")
    end
    assert_match(/invalid file-name regex/i, err.message)
  end

  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_INVALID_REGEX_TEXT_MATCH] [REQ-TREEGREP_FILENAME_INVALID_REGEX_TEXT_MATCH]
  # How: REQ example 1 — keep_path? regex mode with '[' → InvalidFilenameRegexError; message states invalid file-name regex.
  def test_keep_path_regex_mode_invalid_pattern_raises_REQ_TREEGREP_FILENAME_INVALID_REGEX_TEXT_MATCH
    err = assert_raises(Treegrep::FilenameTextMatch::InvalidFilenameRegexError) do
      Treegrep::FilenameTextMatch.keep_path?("/tmp/x.txt", "[", regex: true)
    end
    assert_match(/invalid file-name regex/i, err.message)
  end

  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_INVALID_REGEX_TEXT_MATCH] [REQ-TREEGREP_FILENAME_INVALID_REGEX_TEXT_MATCH]
  def test_filename_regexp_bang_valid_returns_regexp_REQ_TREEGREP_FILENAME_INVALID_REGEX_TEXT_MATCH
    re = Treegrep::FilenameTextMatch.filename_regexp!("^a$")
    assert_instance_of Regexp, re
    assert re.match?("a")
  end

  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_INVALID_REGEX_TEXT_MATCH] [REQ-TREEGREP_FILENAME_INVALID_REGEX_TEXT_MATCH]
  def test_filename_regexp_bang_empty_raises_argument_error_REQ_TREEGREP_FILENAME_INVALID_REGEX_TEXT_MATCH
    assert_raises(ArgumentError) do
      Treegrep::FilenameTextMatch.filename_regexp!("")
    end
  end
end
