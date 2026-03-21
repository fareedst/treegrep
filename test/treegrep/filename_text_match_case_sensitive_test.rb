# frozen_string_literal: true

require "minitest/autorun"
require_relative "../../lib/treegrep/filename_text_match"

# test group: case-sensitive file-name text — REQ-TREEGREP_FILENAME_CASE_SENSITIVE_TEXT_MATCH
class FilenameTextMatchCaseSensitiveTest < Minitest::Test
  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_CASE_SENSITIVE_TEXT_MATCH] [REQ-TREEGREP_FILENAME_CASE_SENSITIVE_TEXT_MATCH]
  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH]
  # How: Lowercase query does not match capitalized basename when case_sensitive.
  def test_report_lowercase_query_does_not_match_Report_txt_REQ_TREEGREP_FILENAME_CASE_SENSITIVE_TEXT_MATCH
    path = "/tmp/Report.txt"
    refute Treegrep::FilenameTextMatch.keep_path?(path, "report", case_sensitive: true)
  end

  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_CASE_SENSITIVE_TEXT_MATCH] [REQ-TREEGREP_FILENAME_CASE_SENSITIVE_TEXT_MATCH]
  def test_Report_query_matches_Report_txt_REQ_TREEGREP_FILENAME_CASE_SENSITIVE_TEXT_MATCH
    path = "/tmp/Report.txt"
    assert Treegrep::FilenameTextMatch.keep_path?(path, "Report", case_sensitive: true)
  end

  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_CASE_SENSITIVE_TEXT_MATCH] [REQ-TREEGREP_FILENAME_CASE_SENSITIVE_TEXT_MATCH]
  # How: Non-letter characters are matched literally (underscore substring).
  def test_non_letter_query_matched_literally_REQ_TREEGREP_FILENAME_CASE_SENSITIVE_TEXT_MATCH
    path = "/x/foo_bar.txt"
    assert Treegrep::FilenameTextMatch.keep_path?(path, "_", case_sensitive: true)
  end

  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_CASE_SENSITIVE_TEXT_MATCH] [REQ-TREEGREP_FILENAME_CASE_SENSITIVE_TEXT_MATCH]
  def test_default_case_sensitive_true_matches_explicit_REQ_TREEGREP_FILENAME_CASE_SENSITIVE_TEXT_MATCH
    path = "/tmp/Report.txt"
    refute Treegrep::FilenameTextMatch.keep_path?(path, "report")
    assert Treegrep::FilenameTextMatch.keep_path?(path, "Report")
  end

end
