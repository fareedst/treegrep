# frozen_string_literal: true

require "json"
require "tempfile"
require "minitest/autorun"
require_relative "../../lib/treegrep/search_root"
require_relative "../../lib/treegrep/search_run"

# [IMPL-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH]
# [IMPL-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH]
# [IMPL-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH] [ARCH-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH]
class SortResultsCreationTimeSearchTest < Minitest::Test
  def filesystem_birthtime_readable?
    f = Tempfile.new(["treegrep-birthtime", ".txt"])
    f.write("x")
    f.flush
    File.stat(f.path).birthtime
    true
  rescue NotImplementedError, NoMethodError
    false
  ensure
    f&.close!
  end

  # [IMPL-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH]
  # How: Example 1 — a created before b; sort_results :created → a before b (requires platform birthtime).
  def test_json_filename_matches_sorted_by_creation_time_ascending_REQ_TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH
    skip "filesystem does not expose birthtime" unless filesystem_birthtime_readable?

    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      a = File.join(tmpdir, "a.txt")
      b = File.join(tmpdir, "b.txt")
      File.write(a, "1\n")
      sleep 0.05
      File.write(b, "2\n")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      raw = Treegrep::SearchRun.format_json_search_output(
        effective, "txt", "",
        filename_match_options: { regex: false, smart_case: false },
        sort_results: :created
      )
      paths = JSON.parse(raw)["matches"].map { |m| m["path"] }
      assert_operator File.stat(File.realpath(a)).birthtime, :<=, File.stat(File.realpath(b)).birthtime
      assert_equal [File.realpath(a), File.realpath(b)], paths
    end
  end

  # [IMPL-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH]
  # [IMPL-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH] [ARCH-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH]
  def test_text_filename_listing_sorted_by_creation_time_ascending_REQ_TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH
    skip "filesystem does not expose birthtime" unless filesystem_birthtime_readable?

    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      a = File.join(tmpdir, "a.txt")
      b = File.join(tmpdir, "b.txt")
      File.write(a, "1\n")
      sleep 0.05
      File.write(b, "2\n")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      lines = Treegrep::SearchRun.collect_filename_only_text_listing_lines(
        effective, "txt", "",
        filename_match_options: { regex: false, smart_case: false },
        sort_results: :created
      )
      assert_equal [File.realpath(a), File.realpath(b)], lines
    end
  end

  # [IMPL-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH]
  # How: Equal birthtime — tie-break by path ([REQ-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH]).
  def test_created_sort_tiebreaks_by_path_REQ_TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH
    skip "filesystem does not expose birthtime" unless filesystem_birthtime_readable?

    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      z = File.join(tmpdir, "z.txt")
      a = File.join(tmpdir, "a.txt")
      File.write(z, "1\n")
      File.write(a, "2\n")
      ba = File.stat(File.realpath(z)).birthtime
      bb = File.stat(File.realpath(a)).birthtime
      skip "birthtimes differ; path tie-break not observable here" unless ba == bb

      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      raw = Treegrep::SearchRun.format_json_search_output(
        effective, "txt", "",
        filename_match_options: { regex: false, smart_case: false },
        sort_results: :created
      )
      paths = JSON.parse(raw)["matches"].map { |m| m["path"] }
      assert_equal [File.realpath(a), File.realpath(z)], paths
    end
  end

  # [IMPL-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH]
  # [IMPL-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [ARCH-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH]
  def test_json_content_matches_sorted_by_file_birthtime_REQ_TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH
    skip "filesystem does not expose birthtime" unless filesystem_birthtime_readable?

    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      a = File.join(tmpdir, "a.rb")
      b = File.join(tmpdir, "b.rb")
      File.write(a, "token_a\n")
      sleep 0.05
      File.write(b, "token_b\n")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      raw = Treegrep::SearchRun.format_json_search_output(
        effective, "", "token",
        content_match_options: { regex: false, smart_case: false },
        sort_results: :created
      )
      paths = JSON.parse(raw)["matches"].map { |m| m["path"] }
      assert_equal [File.realpath(a), File.realpath(b)], paths
    end
  end

  # [IMPL-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH]
  def test_validate_sort_results_accepts_created_REQ_TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH
    assert_equal :created, Treegrep::SearchRun.validate_sort_results!(:created)
  end

  # [IMPL-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH]
  # How: NotImplementedError on birthtime → clear typed failure ([REQ-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH]).
  def test_created_sort_raises_when_birthtime_not_implemented_REQ_TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH
    fake_stat = Object.new
    fake_stat.define_singleton_method(:birthtime) { raise NotImplementedError, "birthtime not available" }

    err = assert_raises(Treegrep::SearchRun::SortResultsCreationTimeUnavailableError) do
      File.stub(:stat, proc { fake_stat }) do
        Treegrep::SearchRun.file_creation_time_for_sort!("/tmp/treegrep_created_sort_probe.txt")
      end
    end
    assert_match(/creation time|birthtime/i, err.message)
  end

  # [IMPL-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH] [ARCH-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH] [REQ-TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH]
  def test_file_creation_time_for_sort_raises_on_missing_path_REQ_TREEGREP_SORT_RESULTS_CREATED_TIME_TEXT_MATCH
    err = assert_raises(Treegrep::SearchRun::SortResultsCreationTimeUnavailableError) do
      Treegrep::SearchRun.file_creation_time_for_sort!("/no/such/path/treegrep_sort_created_xyz")
    end
    assert_match(%r{creation time|birthtime|no/such}i, err.message)
  end
end
