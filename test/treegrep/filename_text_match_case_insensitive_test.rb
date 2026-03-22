# frozen_string_literal: true

require "minitest/autorun"
require_relative "../../lib/treegrep/filename_text_match"

# test group: case-insensitive file-name text — REQ-TREEGREP_FILENAME_CASE_INSENSITIVE_TEXT_MATCH
class FilenameTextMatchCaseInsensitiveTest < Minitest::Test
  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_CASE_INSENSITIVE_TEXT_MATCH] [REQ-TREEGREP_FILENAME_CASE_INSENSITIVE_TEXT_MATCH]
  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH]
  # How: REQ example 1 — text mode, case_sensitive false (insensitive); query report matches basename Report.txt.
  def test_report_query_matches_Report_txt_when_insensitive_REQ_TREEGREP_FILENAME_CASE_INSENSITIVE_TEXT_MATCH
    path = "/tmp/Report.txt"
    assert Treegrep::FilenameTextMatch.keep_path?(path, "report", case_sensitive: false, regex: false, smart_case: false)
  end

  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_CASE_INSENSITIVE_TEXT_MATCH] [REQ-TREEGREP_FILENAME_CASE_INSENSITIVE_TEXT_MATCH]
  # How: REQ boundary — keep_path? does not rewrite paths; emitted paths use traversal/on-disk spelling (see composition test).
  def test_insensitive_still_reports_actual_basename_string_REQ_TREEGREP_FILENAME_CASE_INSENSITIVE_TEXT_MATCH
    path = "/x/y/Report.txt"
    assert Treegrep::FilenameTextMatch.keep_path?(path, "report", case_sensitive: false, regex: false, smart_case: false)
    assert path.end_with?("Report.txt")
  end
end
