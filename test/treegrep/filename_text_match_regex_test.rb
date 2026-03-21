# frozen_string_literal: true

require "minitest/autorun"
require_relative "../../lib/treegrep/filename_text_match"

# test group: file-name regex on basename — REQ-TREEGREP_FILENAME_REGEX_TEXT_MATCH
class FilenameTextMatchRegexTest < Minitest::Test
  PATTERN = "^app.*\\.rb$"

  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_REGEX_TEXT_MATCH] [REQ-TREEGREP_FILENAME_REGEX_TEXT_MATCH]
  # How: Example 1 — app.rb and app_test.rb match ^app.*\.rb$; notes.txt does not.
  def test_app_rb_regex_matches_app_rb_and_app_test_rb_not_notes_REQ_TREEGREP_FILENAME_REGEX_TEXT_MATCH
    assert Treegrep::FilenameTextMatch.keep_path?("/tmp/app.rb", PATTERN, regex: true)
    assert Treegrep::FilenameTextMatch.keep_path?("/tmp/app_test.rb", PATTERN, regex: true)
    refute Treegrep::FilenameTextMatch.keep_path?("/tmp/notes.txt", PATTERN, regex: true)
  end

  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_REGEX_TEXT_MATCH] [REQ-TREEGREP_FILENAME_REGEX_TEXT_MATCH]
  # How: Regex applies to basename only — parent directory name must not affect match.
  def test_regex_does_not_use_parent_directory_segment_REQ_TREEGREP_FILENAME_REGEX_TEXT_MATCH
    refute Treegrep::FilenameTextMatch.keep_path?("/tmp/app_folder/notes.txt", "^app", regex: true)
    assert Treegrep::FilenameTextMatch.keep_path?("/tmp/app_folder/app.rb", "^app", regex: true)
  end

  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_REGEX_TEXT_MATCH] [REQ-TREEGREP_FILENAME_REGEX_TEXT_MATCH]
  # How: Valid regex that matches no basename → false for that path (no error).
  def test_regex_matching_nothing_returns_no_match_without_error_REQ_TREEGREP_FILENAME_REGEX_TEXT_MATCH
    refute Treegrep::FilenameTextMatch.keep_path?("/x/foo.txt", "^nomatch$", regex: true)
  end
end
