# frozen_string_literal: true

require "minitest/autorun"
require_relative "../../lib/treegrep/search_root"
require_relative "../../lib/treegrep/filename_text_match"

# Composition: traversal + file-name filter — REQ-TREEGREP_FILENAME_TEXT_MATCH with search root
class FilenameTextMatchCompositionTraverseTest < Minitest::Test
  # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH]
  # How: REQ example_acceptance — cwd contains app.rb; name query app; no user root → traverse cwd; summary shows effective root.
  def test_default_root_filename_search_app_rb_summary_shows_cwd_REQ_TREEGREP_DEFAULT_SEARCH_ROOT
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "app.rb"), "# app")
      run_summary = {}
      effective = Treegrep::SearchRoot.effective_search_root(nil, process_cwd)
      Treegrep::SearchRoot.attach_summary_search_root(run_summary, effective)
      collected = []
      Treegrep::SearchRoot.traverse_for_search(effective) do |p|
        collected << p if Treegrep::FilenameTextMatch.keep_path?(p, "app")
      end
      assert_equal 1, collected.size
      assert collected.first.end_with?("app.rb")
      assert_equal process_cwd.to_s, run_summary["effective_search_root"]
    end
  end

  # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH]
  # How: REQ example_acceptance — dir_a/a.txt and dir_b/b.txt; root dir_b; name .txt → only b.txt; summary = canonical dir_b.
  def test_explicit_root_dir_b_only_b_txt_example_REQ_TREEGREP_EXPLICIT_SEARCH_ROOT
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      dir_a = File.join(tmpdir, "dir_a")
      dir_b = File.join(tmpdir, "dir_b")
      Dir.mkdir(dir_a)
      Dir.mkdir(dir_b)
      File.write(File.join(dir_a, "a.txt"), "a")
      File.write(File.join(dir_b, "b.txt"), "b")
      dir_b_real = File.realpath(dir_b)
      run_summary = {}
      effective = Treegrep::SearchRoot.effective_search_root("dir_b", process_cwd)
      Treegrep::SearchRoot.attach_summary_search_root(run_summary, effective)
      assert_equal dir_b_real.to_s, run_summary["effective_search_root"]
      assert_equal dir_b_real, effective
      collected = []
      Treegrep::SearchRoot.traverse_for_search(effective) do |p|
        collected << p if Treegrep::FilenameTextMatch.keep_path?(p, ".txt")
      end
      assert_equal 1, collected.size
      assert collected.first.end_with?("b.txt")
      refute collected.any? { |p| File.basename(p) == "a.txt" }
    end
  end

  # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH]
  # How: REQ boundary — relative "sub" vs absolute path to same directory → same effective root and same name-filtered matches.
  def test_explicit_root_relative_and_absolute_same_matches_REQ_TREEGREP_EXPLICIT_SEARCH_ROOT
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      sub = File.join(tmpdir, "sub")
      Dir.mkdir(sub)
      File.write(File.join(sub, "x.txt"), "x")
      rel_eff = Treegrep::SearchRoot.effective_search_root("sub", process_cwd)
      abs_eff = Treegrep::SearchRoot.effective_search_root(sub, process_cwd)
      assert_equal rel_eff, abs_eff
      collect_txt = lambda do |eff|
        out = []
        Treegrep::SearchRoot.traverse_for_search(eff) do |p|
          out << p if Treegrep::FilenameTextMatch.keep_path?(p, ".txt")
        end
        out.sort
      end
      assert_equal collect_txt.call(rel_eff), collect_txt.call(abs_eff)
    end
  end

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
  # How: REQ example 1 + boundary — text mode, insensitive; query report; collected path keeps on-disk basename Report.txt.
  def test_traverse_Report_txt_insensitive_query_report_returns_actual_path_REQ_TREEGREP_FILENAME_CASE_INSENSITIVE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "Report.txt"), "x")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      collected = []
      Treegrep::SearchRoot.traverse_for_search(effective) do |p|
        collected << p if Treegrep::FilenameTextMatch.keep_path?(p, "report", case_sensitive: false, regex: false, smart_case: false)
      end
      assert_equal 1, collected.size
      assert_equal "Report.txt", File.basename(collected.first)
    end
  end

  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_CASE_SENSITIVE_TEXT_MATCH] [REQ-TREEGREP_FILENAME_CASE_SENSITIVE_TEXT_MATCH]
  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH]
  # How: REQ examples 1–2 under traversal — text mode (regex: false), case_sensitive; report → no paths; Report → path to Report.txt.
  def test_traverse_Report_txt_case_sensitive_report_vs_Report_REQ_TREEGREP_FILENAME_CASE_SENSITIVE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "Report.txt"), "x")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      lower = []
      upper = []
      Treegrep::SearchRoot.traverse_for_search(effective) do |p|
        lower << p if Treegrep::FilenameTextMatch.keep_path?(p, "report", case_sensitive: true, regex: false, smart_case: false)
        upper << p if Treegrep::FilenameTextMatch.keep_path?(p, "Report", case_sensitive: true, regex: false, smart_case: false)
      end
      assert_empty lower
      assert_equal 1, upper.size
      assert upper.first.end_with?("Report.txt")
    end
  end

  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_SMART_CASE_TEXT_MATCH] [REQ-TREEGREP_FILENAME_SMART_CASE_TEXT_MATCH]
  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH]
  # How: REQ examples 1–2 under traversal — text mode (regex: false), smart_case; report → path with basename Report.txt; RePort → no paths.
  def test_traverse_Report_txt_smart_report_vs_RePort_REQ_TREEGREP_FILENAME_SMART_CASE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "Report.txt"), "x")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      lower = []
      mixed = []
      Treegrep::SearchRoot.traverse_for_search(effective) do |p|
        lower << p if Treegrep::FilenameTextMatch.keep_path?(p, "report", smart_case: true, regex: false)
        mixed << p if Treegrep::FilenameTextMatch.keep_path?(p, "RePort", smart_case: true, regex: false)
      end
      assert_equal 1, lower.size
      assert_equal "Report.txt", File.basename(lower.first)
      assert_empty mixed
    end
  end

  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_REGEX_TEXT_MATCH] [REQ-TREEGREP_FILENAME_REGEX_TEXT_MATCH]
  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH]
  # How: REQ example 1 under traversal — regex mode; ^app.*\.rb$; two paths; notes.txt excluded.
  def test_traverse_app_rb_regex_collects_two_rb_not_notes_REQ_TREEGREP_FILENAME_REGEX_TEXT_MATCH
    pattern = "^app.*\\.rb$"
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "app.rb"), "1")
      File.write(File.join(tmpdir, "app_test.rb"), "2")
      File.write(File.join(tmpdir, "notes.txt"), "3")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      re = Treegrep::FilenameTextMatch.filename_regexp!(pattern)
      collected = []
      Treegrep::SearchRoot.traverse_for_search(effective) do |p|
        collected << p if Treegrep::FilenameTextMatch.keep_path?(p, pattern, regex: true, regexp: re)
      end
      assert_equal 2, collected.size
      basenames = collected.map { |p| File.basename(p) }.sort
      assert_equal %w[app.rb app_test.rb], basenames
    end
  end

  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_REGEX_TEXT_MATCH] [REQ-TREEGREP_FILENAME_REGEX_TEXT_MATCH]
  # How: REQ boundary — valid regex matching no basenames under root → empty collection, traverse completes without error.
  def test_traverse_regex_matching_nothing_collects_empty_REQ_TREEGREP_FILENAME_REGEX_TEXT_MATCH
    pattern = "^nomatch$"
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "app.rb"), "1")
      File.write(File.join(tmpdir, "notes.txt"), "2")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      re = Treegrep::FilenameTextMatch.filename_regexp!(pattern)
      collected = []
      Treegrep::SearchRoot.traverse_for_search(effective) do |p|
        collected << p if Treegrep::FilenameTextMatch.keep_path?(p, pattern, regex: true, regexp: re)
      end
      assert_empty collected
    end
  end

  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_INVALID_REGEX_TEXT_MATCH] [REQ-TREEGREP_FILENAME_INVALID_REGEX_TEXT_MATCH]
  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_REGEX_TEXT_MATCH] [REQ-TREEGREP_FILENAME_REGEX_TEXT_MATCH]
  # How: REQ example 1 + boundary — query '[' in regex mode; first keep_path? raises before collected; message states invalid regex.
  def test_traverse_invalid_filename_regex_raises_empty_collected_REQ_TREEGREP_FILENAME_INVALID_REGEX_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "a.txt"), "1")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      collected = []
      err = assert_raises(Treegrep::FilenameTextMatch::InvalidFilenameRegexError) do
        Treegrep::SearchRoot.traverse_for_search(effective) do |p|
          collected << p if Treegrep::FilenameTextMatch.keep_path?(p, "[", regex: true)
        end
      end
      assert_match(/invalid file-name regex/i, err.message)
      assert_empty collected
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
