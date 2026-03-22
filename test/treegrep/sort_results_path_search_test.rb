# frozen_string_literal: true

require "json"
require "yaml"
require "minitest/autorun"
require_relative "../../lib/treegrep/search_root"
require_relative "../../lib/treegrep/search_run"

# [IMPL-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH]
# [IMPL-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH]
# [IMPL-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH] [ARCH-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH]
# [IMPL-TREEGREP_YAML_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_YAML_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_YAML_OUTPUT_TEXT_MATCH]
class SortResultsPathSearchTest < Minitest::Test
  # [IMPL-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH]
  # How: Example 1 — b.txt and a.txt match; sort_results :path → a.txt before b.txt in JSON matches.
  def test_json_filename_matches_sorted_by_path_ascending_REQ_TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "b.txt"), "1\n")
      File.write(File.join(tmpdir, "a.txt"), "2\n")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      raw = Treegrep::SearchRun.format_json_search_output(
        effective, "txt", "",
        filename_match_options: { regex: false, smart_case: false },
        sort_results: :path
      )
      doc = JSON.parse(raw)
      paths = doc["matches"].map { |m| m["path"] }
      a_path = File.realpath(File.join(tmpdir, "a.txt"))
      b_path = File.realpath(File.join(tmpdir, "b.txt"))
      assert_equal [a_path, b_path], paths
    end
  end

  # [IMPL-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH]
  # [IMPL-TREEGREP_YAML_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_YAML_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_YAML_OUTPUT_TEXT_MATCH]
  def test_yaml_filename_matches_sorted_by_path_ascending_REQ_TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "b.txt"), "1\n")
      File.write(File.join(tmpdir, "a.txt"), "2\n")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      raw = Treegrep::SearchRun.format_yaml_search_output(
        effective, "txt", "",
        filename_match_options: { regex: false, smart_case: false },
        sort_results: :path
      )
      doc = YAML.safe_load(raw, permitted_classes: [Symbol])
      paths = doc["matches"].map { |m| m["path"] }
      a_path = File.realpath(File.join(tmpdir, "a.txt"))
      b_path = File.realpath(File.join(tmpdir, "b.txt"))
      assert_equal [a_path, b_path], paths
    end
  end

  # [IMPL-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH]
  # [IMPL-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH] [ARCH-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH]
  def test_text_filename_listing_sorted_by_path_ascending_REQ_TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "b.txt"), "1\n")
      File.write(File.join(tmpdir, "a.txt"), "2\n")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      lines = Treegrep::SearchRun.collect_filename_only_text_listing_lines(
        effective, "txt", "",
        filename_match_options: { regex: false, smart_case: false },
        sort_results: :path
      )
      a_path = File.realpath(File.join(tmpdir, "a.txt"))
      b_path = File.realpath(File.join(tmpdir, "b.txt"))
      assert_equal [a_path, b_path], lines
    end
  end

  # [IMPL-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH]
  def test_validate_sort_results_nil_and_path_REQ_TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH
    assert_nil Treegrep::SearchRun.validate_sort_results!(nil)
    assert_equal :path, Treegrep::SearchRun.validate_sort_results!(:path)
  end

  # [IMPL-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH]
  def test_validate_sort_results_invalid_raises_REQ_TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH
    err = assert_raises(Treegrep::SearchRun::InvalidSortResultsError) do
      Treegrep::SearchRun.validate_sort_results!(:natural)
    end
    assert_match(/sort_results/i, err.message)
  end

  # [IMPL-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH]
  # How: SearchRun strips sort_results before calling SearchRoot — single-match listing still works.
  def test_collect_filename_only_with_sort_results_does_not_raise_REQ_TREEGREP_SORT_RESULTS_PATH_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "a.txt"), "x\n")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      lines = Treegrep::SearchRun.collect_filename_only_text_listing_lines(
        effective, "txt", "",
        filename_match_options: { regex: false, smart_case: false },
        sort_results: :path
      )
      assert_equal 1, lines.size
    end
  end
end
