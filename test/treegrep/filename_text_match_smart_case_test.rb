# frozen_string_literal: true

require "minitest/autorun"
require_relative "../../lib/treegrep/filename_text_match"

# test group: smart-case file-name text — REQ-TREEGREP_FILENAME_SMART_CASE_TEXT_MATCH
class FilenameTextMatchSmartCaseTest < Minitest::Test
  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_SMART_CASE_TEXT_MATCH] [REQ-TREEGREP_FILENAME_SMART_CASE_TEXT_MATCH]
  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH]
  # How: REQ example 1 — text mode (regex: false), smart_case; no upper in query → insensitive; report matches Report.txt.
  def test_report_smart_matches_Report_txt_REQ_TREEGREP_FILENAME_SMART_CASE_TEXT_MATCH
    path = "/tmp/Report.txt"
    assert Treegrep::FilenameTextMatch.keep_path?(path, "report", smart_case: true, regex: false)
  end

  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_SMART_CASE_TEXT_MATCH] [REQ-TREEGREP_FILENAME_SMART_CASE_TEXT_MATCH]
  # How: REQ example 2 — any upper in query → sensitive; RePort is not a substring of Report.txt.
  def test_RePort_smart_does_not_match_Report_txt_REQ_TREEGREP_FILENAME_SMART_CASE_TEXT_MATCH
    path = "/tmp/Report.txt"
    refute Treegrep::FilenameTextMatch.keep_path?(path, "RePort", smart_case: true, regex: false)
  end

  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_SMART_CASE_TEXT_MATCH] [REQ-TREEGREP_FILENAME_SMART_CASE_TEXT_MATCH]
  # How: REQ boundary — digits without uppercase letters do not force sensitive mode.
  def test_report1_smart_matches_Report1_txt_when_no_upper_in_query_REQ_TREEGREP_FILENAME_SMART_CASE_TEXT_MATCH
    path = "/x/Report1.txt"
    assert Treegrep::FilenameTextMatch.keep_path?(path, "report1", smart_case: true, regex: false)
  end

  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_SMART_CASE_TEXT_MATCH] [REQ-TREEGREP_FILENAME_SMART_CASE_TEXT_MATCH]
  # How: REQ boundary — one uppercase in query forces case-sensitive include?.
  def test_Report1_smart_requires_matching_case_REQ_TREEGREP_FILENAME_SMART_CASE_TEXT_MATCH
    path = "/x/report1.txt"
    refute Treegrep::FilenameTextMatch.keep_path?(path, "Report1", smart_case: true, regex: false)
  end

  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_SMART_CASE_TEXT_MATCH] [REQ-TREEGREP_FILENAME_SMART_CASE_TEXT_MATCH]
  # How: REQ boundary — punctuation in query without uppercase still uses insensitive branch.
  def test_foo_bar_smart_matches_Foo_Bar_txt_when_no_upper_in_query_REQ_TREEGREP_FILENAME_SMART_CASE_TEXT_MATCH
    path = "/tmp/Foo-Bar.txt"
    assert Treegrep::FilenameTextMatch.keep_path?(path, "foo-bar", smart_case: true, regex: false)
  end
end
