# frozen_string_literal: true

require "minitest/autorun"
require_relative "../../lib/treegrep/filename_text_match"

# test group: smart-case file-name text — REQ-TREEGREP_FILENAME_SMART_CASE_TEXT_MATCH
class FilenameTextMatchSmartCaseTest < Minitest::Test
  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_SMART_CASE_TEXT_MATCH] [REQ-TREEGREP_FILENAME_SMART_CASE_TEXT_MATCH]
  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH]
  # How: All-lowercase query → case-insensitive basename match (Example 1).
  def test_report_smart_matches_Report_txt_REQ_TREEGREP_FILENAME_SMART_CASE_TEXT_MATCH
    path = "/tmp/Report.txt"
    assert Treegrep::FilenameTextMatch.keep_path?(path, "report", smart_case: true)
  end

  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_SMART_CASE_TEXT_MATCH] [REQ-TREEGREP_FILENAME_SMART_CASE_TEXT_MATCH]
  # How: Mixed-case query triggers sensitive match → substring must match exactly (Example 2).
  def test_RePort_smart_does_not_match_Report_txt_REQ_TREEGREP_FILENAME_SMART_CASE_TEXT_MATCH
    path = "/tmp/Report.txt"
    refute Treegrep::FilenameTextMatch.keep_path?(path, "RePort", smart_case: true)
  end

  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_SMART_CASE_TEXT_MATCH] [REQ-TREEGREP_FILENAME_SMART_CASE_TEXT_MATCH]
  # How: Digits without uppercase letters → still insensitive (boundary: punctuation/digits follow uppercase rule only).
  def test_report1_smart_matches_Report1_txt_when_no_upper_in_query_REQ_TREEGREP_FILENAME_SMART_CASE_TEXT_MATCH
    path = "/x/Report1.txt"
    assert Treegrep::FilenameTextMatch.keep_path?(path, "report1", smart_case: true)
  end

  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_SMART_CASE_TEXT_MATCH] [REQ-TREEGREP_FILENAME_SMART_CASE_TEXT_MATCH]
  # How: Single uppercase in query forces sensitive literal include? on basename.
  def test_Report1_smart_requires_matching_case_REQ_TREEGREP_FILENAME_SMART_CASE_TEXT_MATCH
    path = "/x/report1.txt"
    refute Treegrep::FilenameTextMatch.keep_path?(path, "Report1", smart_case: true)
  end
end
