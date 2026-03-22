# frozen_string_literal: true

require "minitest/autorun"
require_relative "../../lib/treegrep/filename_text_match"

# test group: FUNCTION FILE_NAME_TEXT_KEEP — REQ-TREEGREP_FILENAME_TEXT_MATCH
class FilenameTextMatchLiteralBasenameTest < Minitest::Test
  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH]
  # How: REQ example 1 — text mode (regex: false); literal substring on basename; report.txt yes, notes.md no.
  def test_query_report_matches_report_txt_not_notes_md_REQ_TREEGREP_FILENAME_TEXT_MATCH
    report = "/tmp/report.txt"
    notes = "/tmp/notes.md"
    assert Treegrep::FilenameTextMatch.keep_path?(report, "report", regex: false)
    refute Treegrep::FilenameTextMatch.keep_path?(notes, "report", regex: false)
  end

  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH]
  # How: REQ example 2 — text mode; literal ".report." in basename my.report.txt.
  def test_query_dot_report_dot_matches_my_report_txt_REQ_TREEGREP_FILENAME_TEXT_MATCH
    path = "/x/y/my.report.txt"
    assert Treegrep::FilenameTextMatch.keep_path?(path, ".report.", regex: false)
  end

  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH]
  # How: Matching is basename-only; parent dir segments are ignored (full path match out of scope).
  def test_query_does_not_match_directory_segment_in_path_REQ_TREEGREP_FILENAME_TEXT_MATCH
    path = "/tmp/report_dir/notes.md"
    refute Treegrep::FilenameTextMatch.keep_path?(path, "report", regex: false)
  end
end

# test group: empty file-name query — REQ-TREEGREP_FILENAME_TEXT_MATCH
class FilenameTextMatchEmptyQueryTest < Minitest::Test
  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH]
  # How: Empty query is a no-op filter (all paths kept).
  def test_empty_string_query_keeps_any_path_REQ_TREEGREP_FILENAME_TEXT_MATCH
    assert Treegrep::FilenameTextMatch.keep_path?("/a/b/c.txt", "")
    assert Treegrep::FilenameTextMatch.keep_path?("/x/y.md", "")
  end

  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH]
  # How: Whitespace-only treated as no query (aligned with empty user_root strip semantics).
  def test_whitespace_only_query_keeps_any_path_REQ_TREEGREP_FILENAME_TEXT_MATCH
    assert Treegrep::FilenameTextMatch.keep_path?("/a/b.txt", "   \t  ")
  end
end
