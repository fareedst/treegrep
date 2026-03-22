# frozen_string_literal: true

require "minitest/autorun"
require_relative "../../lib/treegrep/search_root"
require_relative "../../lib/treegrep/search_match"

# REQ-TREEGREP_MAX_RESULTS_TEXT_MATCH
class MaxResultsSearchTest < Minitest::Test
  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_MAX_RESULTS_TEXT_MATCH] [REQ-TREEGREP_MAX_RESULTS_TEXT_MATCH]
  # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
  # How: REQ example 1 — ten matching files, max_results 3 yields exactly three paths.
  def test_max_results_three_stops_after_three_paths_REQ_TREEGREP_MAX_RESULTS_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      10.times do |i|
        File.write(File.join(tmpdir, format("f%02d.txt", i)), "needle\n")
      end
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.each_matching_path_after_validating_queries(
        effective, ".txt", "", max_results: 3
      ) do |p|
        paths << p
      end
      assert_equal 3, paths.size
      assert paths.all? { |p| p.end_with?(".txt") }
    end
  end

  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_MAX_RESULTS_TEXT_MATCH] [REQ-TREEGREP_MAX_RESULTS_TEXT_MATCH]
  # How: unset max_results — full enumeration (all ten).
  def test_max_results_nil_collects_all_matches_REQ_TREEGREP_MAX_RESULTS_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      10.times do |i|
        File.write(File.join(tmpdir, format("f%02d.txt", i)), "x\n")
      end
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      n = 0
      Treegrep::SearchRoot.each_matching_path_after_validating_queries(
        effective, ".txt", "", max_results: nil
      ) { n += 1 }
      assert_equal 10, n
    end
  end

  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_MAX_RESULTS_TEXT_MATCH] [REQ-TREEGREP_MAX_RESULTS_TEXT_MATCH]
  # How: boundary — max_results 0 is invalid before traverse.
  def test_max_results_zero_raises_invalid_REQ_TREEGREP_MAX_RESULTS_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      err = assert_raises(Treegrep::SearchRun::InvalidMaxResultsError) do
        Treegrep::SearchRoot.each_matching_path_after_validating_queries(
          effective, "a", "", max_results: 0
        ) { |_p| flunk "should not yield" }
      end
      assert_match(/max_results/i, err.message)
    end
  end

  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_MAX_RESULTS_TEXT_MATCH] [REQ-TREEGREP_MAX_RESULTS_TEXT_MATCH]
  def test_max_results_negative_raises_invalid_REQ_TREEGREP_MAX_RESULTS_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      effective = Treegrep::SearchRoot.effective_search_root("", File.realpath(tmpdir))
      assert_raises(Treegrep::SearchRun::InvalidMaxResultsError) do
        Treegrep::SearchRoot.each_matching_path_after_validating_queries(
          effective, "a", "", max_results: -1
        ) { |_p| }
      end
    end
  end

  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_MAX_RESULTS_TEXT_MATCH] [REQ-TREEGREP_MAX_RESULTS_TEXT_MATCH]
  def test_max_results_non_integer_raises_invalid_REQ_TREEGREP_MAX_RESULTS_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      effective = Treegrep::SearchRoot.effective_search_root("", File.realpath(tmpdir))
      assert_raises(Treegrep::SearchRun::InvalidMaxResultsError) do
        Treegrep::SearchRoot.each_matching_path_after_validating_queries(
          effective, "a", "", max_results: "3"
        ) { |_p| }
      end
    end
  end

  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_MAX_RESULTS_TEXT_MATCH] [REQ-TREEGREP_MAX_RESULTS_TEXT_MATCH]
  def test_validate_max_results_unit_REQ_TREEGREP_MAX_RESULTS_TEXT_MATCH
    Treegrep::SearchRun.validate_max_results!(nil)
    Treegrep::SearchRun.validate_max_results!(1)
    Treegrep::SearchRun.validate_max_results!(99)
  end
end
