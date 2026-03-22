# frozen_string_literal: true

require "minitest/autorun"
require_relative "../../lib/treegrep/filename_text_match"

# test group: case-sensitive file-name text — REQ-TREEGREP_FILENAME_CASE_SENSITIVE_TEXT_MATCH
class FilenameTextMatchCaseSensitiveTest < Minitest::Test
  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_CASE_SENSITIVE_TEXT_MATCH] [REQ-TREEGREP_FILENAME_CASE_SENSITIVE_TEXT_MATCH]
  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH]
  # How: REQ example 1 — text mode, case_sensitive; query report vs basename Report.txt → no match.
  def test_report_lowercase_query_does_not_match_Report_txt_REQ_TREEGREP_FILENAME_CASE_SENSITIVE_TEXT_MATCH
    path = "/tmp/Report.txt"
    refute Treegrep::FilenameTextMatch.keep_path?(path, "report", case_sensitive: true, regex: false, smart_case: false)
  end

  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_CASE_SENSITIVE_TEXT_MATCH] [REQ-TREEGREP_FILENAME_CASE_SENSITIVE_TEXT_MATCH]
  # How: REQ example 2 — text mode, case_sensitive; query Report → match Report.txt.
  def test_Report_query_matches_Report_txt_REQ_TREEGREP_FILENAME_CASE_SENSITIVE_TEXT_MATCH
    path = "/tmp/Report.txt"
    assert Treegrep::FilenameTextMatch.keep_path?(path, "Report", case_sensitive: true, regex: false, smart_case: false)
  end

  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_CASE_SENSITIVE_TEXT_MATCH] [REQ-TREEGREP_FILENAME_CASE_SENSITIVE_TEXT_MATCH]
  # How: REQ boundary — non-letter characters literal (no locale folding; out of scope per REQ).
  def test_non_letter_query_matched_literally_REQ_TREEGREP_FILENAME_CASE_SENSITIVE_TEXT_MATCH
    path = "/x/foo_bar.txt"
    assert Treegrep::FilenameTextMatch.keep_path?(path, "_", case_sensitive: true, regex: false, smart_case: false)
  end

  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_CASE_SENSITIVE_TEXT_MATCH] [REQ-TREEGREP_FILENAME_CASE_SENSITIVE_TEXT_MATCH]
  # How: Default kwargs are text mode + case_sensitive (matches explicit case_sensitive: true, regex: false, smart_case: false).
  def test_default_case_sensitive_true_matches_explicit_REQ_TREEGREP_FILENAME_CASE_SENSITIVE_TEXT_MATCH
    path = "/tmp/Report.txt"
    refute Treegrep::FilenameTextMatch.keep_path?(path, "report")
    assert Treegrep::FilenameTextMatch.keep_path?(path, "Report")
  end

end
