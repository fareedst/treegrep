# frozen_string_literal: true

require "minitest/autorun"
require_relative "../../lib/treegrep/search_root"
require_relative "../../lib/treegrep/search_match"

# REQ-TREEGREP_COUNT_ONLY_TEXT_MATCH
class CountOnlySearchTest < Minitest::Test
  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_COUNT_ONLY_TEXT_MATCH] [REQ-TREEGREP_COUNT_ONLY_TEXT_MATCH]
  # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
  # How: Example 1 — three matching files; count_only text has digit 3 and no path segments from those files.
  def test_count_only_output_three_no_paths_REQ_TREEGREP_COUNT_ONLY_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      %w[a.txt b.txt c.txt].each do |name|
        File.write(File.join(tmpdir, name), "x\n")
      end
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      count = Treegrep::SearchRoot.count_matching_paths_after_validating_queries(
        effective, ".txt", ""
      )
      assert_equal 3, count
      out = Treegrep::SearchRun.format_text_search_output(
        count_only: true,
        match_count: count,
        listing_lines: ["/fake/path/a.txt", "should not appear"]
      )
      assert_match(/\b3\b/, out)
      assert_match(/match/i, out)
      refute_includes out, "a.txt"
      refute_includes out, "b.txt"
      refute_includes out, "c.txt"
      refute_includes out, "/fake/path"
      refute_includes out, "should not appear"
    end
  end

  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_COUNT_ONLY_TEXT_MATCH] [REQ-TREEGREP_COUNT_ONLY_TEXT_MATCH]
  # How: Boundary — zero matches → count 0 in output.
  def test_count_only_zero_matches_REQ_TREEGREP_COUNT_ONLY_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "readme.md"), "x\n")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      count = Treegrep::SearchRoot.count_matching_paths_after_validating_queries(
        effective, ".txt", ""
      )
      assert_equal 0, count
      out = Treegrep::SearchRun.format_text_search_output(count_only: true, match_count: count)
      assert_match(/\b0\b/, out)
      assert_match(/match/i, out)
    end
  end

  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_COUNT_ONLY_TEXT_MATCH] [REQ-TREEGREP_COUNT_ONLY_TEXT_MATCH]
  # How: count_matching_paths agrees with each_matching_path enumeration.
  def test_count_matches_each_matching_enumeration_REQ_TREEGREP_COUNT_ONLY_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      5.times { |i| File.write(File.join(tmpdir, "f#{i}.txt"), "n\n") }
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      listed = []
      Treegrep::SearchRoot.each_matching_path_after_validating_queries(
        effective, ".txt", ""
      ) { |p| listed << p }
      counted = Treegrep::SearchRoot.count_matching_paths_after_validating_queries(
        effective, ".txt", ""
      )
      assert_equal listed.size, counted
    end
  end

  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_COUNT_ONLY_TEXT_MATCH] [REQ-TREEGREP_COUNT_ONLY_TEXT_MATCH]
  # How: Singular grammar for one match.
  def test_format_count_only_one_match_grammar_REQ_TREEGREP_COUNT_ONLY_TEXT_MATCH
    out = Treegrep::SearchRun.format_text_search_output(count_only: true, match_count: 1)
    assert_includes out, "1"
    assert_includes out, "match"
    refute_includes out, "matches"
  end
end
