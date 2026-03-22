# frozen_string_literal: true

require "json"
require "minitest/autorun"
require_relative "../../lib/treegrep/search_root"
require_relative "../../lib/treegrep/search_run"

# [IMPL-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH]
# [IMPL-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH]
# [IMPL-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH] [ARCH-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH]
class SortResultsModifiedTimeSearchTest < Minitest::Test
  # [IMPL-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH]
  # How: Example 1 — a older than b; sort_results :modified → a before b in JSON matches.
  def test_json_filename_matches_sorted_by_mtime_ascending_REQ_TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      a = File.join(tmpdir, "a.txt")
      b = File.join(tmpdir, "b.txt")
      File.write(a, "1\n")
      File.write(b, "2\n")
      older = Time.utc(2020, 1, 2, 12, 0, 0)
      newer = Time.utc(2020, 1, 3, 12, 0, 0)
      File.utime(older, older, a)
      File.utime(newer, newer, b)
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      raw = Treegrep::SearchRun.format_json_search_output(
        effective, "txt", "",
        filename_match_options: { regex: false, smart_case: false },
        sort_results: :modified
      )
      doc = JSON.parse(raw)
      paths = doc["matches"].map { |m| m["path"] }
      assert_equal [File.realpath(a), File.realpath(b)], paths
    end
  end

  # [IMPL-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH]
  # [IMPL-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH] [ARCH-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH]
  def test_text_filename_listing_sorted_by_mtime_ascending_REQ_TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      a = File.join(tmpdir, "a.txt")
      b = File.join(tmpdir, "b.txt")
      File.write(a, "1\n")
      File.write(b, "2\n")
      older = Time.utc(2020, 1, 2, 12, 0, 0)
      newer = Time.utc(2020, 1, 3, 12, 0, 0)
      File.utime(older, older, a)
      File.utime(newer, newer, b)
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      lines = Treegrep::SearchRun.collect_filename_only_text_listing_lines(
        effective, "txt", "",
        filename_match_options: { regex: false, smart_case: false },
        sort_results: :modified
      )
      assert_equal [File.realpath(a), File.realpath(b)], lines
    end
  end

  # [IMPL-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH]
  # How: Same mtime — tie-break by path ascending ([REQ-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH]).
  def test_modified_sort_tiebreaks_by_path_REQ_TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      z = File.join(tmpdir, "z.txt")
      a = File.join(tmpdir, "a.txt")
      File.write(z, "1\n")
      File.write(a, "2\n")
      t = Time.utc(2021, 5, 5, 0, 0, 0)
      File.utime(t, t, z)
      File.utime(t, t, a)
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      raw = Treegrep::SearchRun.format_json_search_output(
        effective, "txt", "",
        filename_match_options: { regex: false, smart_case: false },
        sort_results: :modified
      )
      paths = JSON.parse(raw)["matches"].map { |m| m["path"] }
      assert_equal [File.realpath(a), File.realpath(z)], paths
    end
  end

  # [IMPL-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH]
  # [IMPL-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [ARCH-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH]
  def test_json_content_matches_sorted_by_file_mtime_REQ_TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      a = File.join(tmpdir, "a.rb")
      b = File.join(tmpdir, "b.rb")
      File.write(a, "token_a\n")
      File.write(b, "token_b\n")
      older = Time.utc(2019, 1, 1, 0, 0, 0)
      newer = Time.utc(2019, 6, 1, 0, 0, 0)
      File.utime(older, older, a)
      File.utime(newer, newer, b)
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      raw = Treegrep::SearchRun.format_json_search_output(
        effective, "", "token",
        content_match_options: { regex: false, smart_case: false },
        sort_results: :modified
      )
      paths = JSON.parse(raw)["matches"].map { |m| m["path"] }
      assert_equal [File.realpath(a), File.realpath(b)], paths
    end
  end

  # [IMPL-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH]
  # [IMPL-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH]
  def test_validate_sort_results_accepts_modified_REQ_TREEGREP_SORT_RESULTS_MODIFIED_TIME_TEXT_MATCH
    assert_equal :modified, Treegrep::SearchRun.validate_sort_results!(:modified)
  end
end
