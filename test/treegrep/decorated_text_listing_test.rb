# frozen_string_literal: true

require "minitest/autorun"
require_relative "../../lib/treegrep/search_root"
require_relative "../../lib/treegrep/search_run"

# [IMPL-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH] [ARCH-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH] [REQ-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH]
class DecoratedTextListingTest < Minitest::Test
  # [IMPL-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH] [ARCH-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH] [REQ-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH]
  # How: Grouped lists path once then hit lines with tab-separated escaped body ([REQ-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH]).
  def test_grouped_content_multiple_hits_one_file_REQ_TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      f = File.join(tmpdir, "x.txt")
      File.write(f, "aaa\nbbb\naaa again\n")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      listing = Treegrep::SearchRun.collect_content_match_text_listing_lines(
        effective, "", "aaa",
        content_match_options: { regex: false, smart_case: false },
        text_style: :grouped
      )
      path_line = listing.find { |l| l.include?("x.txt") }
      refute_nil path_line
      hit_lines = listing.select { |l| l.start_with?("  ") && l.include?("\t") }
      assert_equal 2, hit_lines.size
      assert_includes hit_lines[0], "\t"
      assert_match(/^\s+1\t/, hit_lines[0])
      assert_match(/^\s+3\t/, hit_lines[1])
    end
  end

  # [IMPL-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH] [ARCH-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH] [REQ-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH]
  def test_grouped_content_two_files_blank_separator_REQ_TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "a.txt"), "z\n")
      File.write(File.join(tmpdir, "b.txt"), "z\n")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      listing = Treegrep::SearchRun.collect_content_match_text_listing_lines(
        effective, "", "z",
        content_match_options: { regex: false, smart_case: false },
        text_style: :grouped,
        sort_results: :path
      )
      assert_includes listing, ""
    end
  end

  # [IMPL-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH] [ARCH-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH] [REQ-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH]
  def test_escape_text_listing_body_for_grouped_REQ_TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH
    assert_equal "a\\\\b", Treegrep::SearchRun.escape_text_listing_body_for_grouped("a\\b")
    assert_equal "a\\tb", Treegrep::SearchRun.escape_text_listing_body_for_grouped("a\tb")
    assert_equal "a\\nb", Treegrep::SearchRun.escape_text_listing_body_for_grouped("a\nb")
    assert_equal "a\\rb", Treegrep::SearchRun.escape_text_listing_body_for_grouped("a\rb")
  end

  # [IMPL-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH] [ARCH-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH] [REQ-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH]
  def test_validate_text_style_REQ_TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH
    assert_equal :plain, Treegrep::SearchRun.validate_text_style!(nil)
    assert_equal :plain, Treegrep::SearchRun.validate_text_style!(:plain)
    assert_equal :grouped, Treegrep::SearchRun.validate_text_style!(:grouped)
    err = assert_raises(Treegrep::SearchRun::InvalidTextStyleError) do
      Treegrep::SearchRun.validate_text_style!(:fancy)
    end
    assert_match(/plain.*grouped/i, err.message)
  end

  # [IMPL-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH] [ARCH-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH] [REQ-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH]
  def test_filename_only_grouped_inserts_blank_lines_REQ_TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "a.rb"), "x")
      File.write(File.join(tmpdir, "b.rb"), "x")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      lines = Treegrep::SearchRun.collect_filename_only_text_listing_lines(
        effective, ".rb", "",
        filename_match_options: { regex: false, smart_case: false },
        text_style: :grouped,
        sort_results: :path
      )
      assert_equal 3, lines.size
      assert_equal "", lines[1]
    end
  end

  # [IMPL-TREEGREP_SCRIPTING_CONTRACT_TEXT_MATCH] [ARCH-TREEGREP_SCRIPTING_CONTRACT_TEXT_MATCH] [REQ-TREEGREP_SCRIPTING_CONTRACT_TEXT_MATCH]
  # [IMPL-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH] [ARCH-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH] [REQ-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH]
  def test_grouped_content_no_ansi_when_text_color_false_REQ_TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH
    recs = [
      { "path" => "/tmp/f", "line_number" => 1, "line" => "hi", "kind" => "content" }
    ]
    lines = Treegrep::SearchRun.build_grouped_content_listing_lines(recs, text_color: false)
    joined = lines.join("\n")
    refute_match(/\e/, joined)
  end

  # [IMPL-TREEGREP_SCRIPTING_CONTRACT_TEXT_MATCH] [ARCH-TREEGREP_SCRIPTING_CONTRACT_TEXT_MATCH] [REQ-TREEGREP_SCRIPTING_CONTRACT_TEXT_MATCH]
  # [IMPL-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH] [ARCH-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH] [REQ-TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH]
  def test_grouped_content_includes_ansi_when_text_color_true_REQ_TREEGREP_DECORATED_TEXT_LISTING_TEXT_MATCH
    recs = [
      { "path" => "/tmp/f", "line_number" => 2, "line" => "x", "kind" => "content" }
    ]
    lines = Treegrep::SearchRun.build_grouped_content_listing_lines(recs, text_color: true)
    assert_match(/\e\[36m/, lines.join("\n"))
  end
end
