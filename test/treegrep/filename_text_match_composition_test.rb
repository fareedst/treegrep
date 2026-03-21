# frozen_string_literal: true

require "minitest/autorun"
require_relative "../../lib/treegrep/search_root"
require_relative "../../lib/treegrep/filename_text_match"

# Composition: traversal + file-name filter — REQ-TREEGREP_FILENAME_TEXT_MATCH with search root
class FilenameTextMatchCompositionTraverseTest < Minitest::Test
  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH]
  # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
  # How: Traverse under effective root; keep paths where basename matches literal query.
  def test_traverse_with_report_query_returns_report_not_notes_REQ_TREEGREP_FILENAME_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "report.txt"), "x")
      File.write(File.join(tmpdir, "notes.md"), "y")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      collected = []
      Treegrep::SearchRoot.traverse_for_search(effective) do |p|
        collected << p if Treegrep::FilenameTextMatch.keep_path?(p, "report")
      end
      assert_equal 1, collected.size
      assert collected.first.end_with?("report.txt")
    end
  end

  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH]
  def test_traverse_dot_report_dot_matches_my_report_txt_REQ_TREEGREP_FILENAME_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "my.report.txt"), "x")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      collected = []
      Treegrep::SearchRoot.traverse_for_search(effective) do |p|
        collected << p if Treegrep::FilenameTextMatch.keep_path?(p, ".report.")
      end
      assert_equal 1, collected.size
      assert collected.first.end_with?("my.report.txt")
    end
  end

  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_CASE_INSENSITIVE_TEXT_MATCH] [REQ-TREEGREP_FILENAME_CASE_INSENSITIVE_TEXT_MATCH]
  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH]
  # How: Insensitive query matches on-disk casing; collected path preserves actual file name (Report.txt).
  def test_traverse_Report_txt_insensitive_query_report_returns_actual_path_REQ_TREEGREP_FILENAME_CASE_INSENSITIVE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "Report.txt"), "x")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      collected = []
      Treegrep::SearchRoot.traverse_for_search(effective) do |p|
        collected << p if Treegrep::FilenameTextMatch.keep_path?(p, "report", case_sensitive: false)
      end
      assert_equal 1, collected.size
      assert_equal "Report.txt", File.basename(collected.first)
    end
  end

  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_CASE_SENSITIVE_TEXT_MATCH] [REQ-TREEGREP_FILENAME_CASE_SENSITIVE_TEXT_MATCH]
  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH]
  # How: Traversal + basename filter with explicit case_sensitive true — Report.txt vs queries report vs Report.
  def test_traverse_Report_txt_case_sensitive_report_vs_Report_REQ_TREEGREP_FILENAME_CASE_SENSITIVE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "Report.txt"), "x")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      lower = []
      upper = []
      Treegrep::SearchRoot.traverse_for_search(effective) do |p|
        lower << p if Treegrep::FilenameTextMatch.keep_path?(p, "report", case_sensitive: true)
        upper << p if Treegrep::FilenameTextMatch.keep_path?(p, "Report", case_sensitive: true)
      end
      assert_empty lower
      assert_equal 1, upper.size
      assert upper.first.end_with?("Report.txt")
    end
  end

  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH]
  def test_traverse_empty_filename_query_collects_all_files_REQ_TREEGREP_FILENAME_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "a.txt"), "1")
      File.write(File.join(tmpdir, "b.md"), "2")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      collected = []
      Treegrep::SearchRoot.traverse_for_search(effective) do |p|
        collected << p if Treegrep::FilenameTextMatch.keep_path?(p, "")
      end
      assert_equal 2, collected.size
    end
  end
end
