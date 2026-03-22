# frozen_string_literal: true

require "minitest/autorun"
require_relative "../../lib/treegrep/search_root"
require_relative "../../lib/treegrep/search_run"

# [IMPL-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [ARCH-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH]
# [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
# [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH]
class TextOutputContentMatchTest < Minitest::Test
  # [IMPL-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [ARCH-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH]
  # How: Example 1 — token on line 8; output includes path, 8, and line text.
  def test_content_text_output_shows_path_line_and_text_REQ_TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      app = File.join(tmpdir, "app.rb")
      lines_body = (1..7).map { |i| "padding #{i}\n" }.join + "the token line\n"
      File.write(app, lines_body)
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      listing = Treegrep::SearchRun.collect_content_match_text_listing_lines(
        effective, "", "token",
        content_match_options: { regex: false, smart_case: false }
      )
      assert_equal 1, listing.size
      row = listing.first
      assert_match(/token/, row)
      assert_match(/:8:/, row)
      assert_match(/app\.rb/, row)

      out = Treegrep::SearchRun.format_text_search_output(
        count_only: false,
        match_count: listing.size,
        listing_lines: listing
      )
      assert_equal row, out.lines(chomp: true).first
    end
  end

  # [IMPL-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [ARCH-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH]
  # How: Boundary — two matching lines in one file produce two listing rows.
  def test_multiple_content_hits_in_one_file_each_shown_REQ_TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      f = File.join(tmpdir, "x.txt")
      File.write(f, "aaa\nbbb\naaa again\n")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      listing = Treegrep::SearchRun.collect_content_match_text_listing_lines(
        effective, "", "aaa",
        content_match_options: { regex: false, smart_case: false }
      )
      assert_equal 2, listing.size
      assert_match(/:1:/, listing[0])
      assert_match(/:3:/, listing[1])
    end
  end

  # [IMPL-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [ARCH-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH]
  def test_collect_content_raises_when_content_query_inactive_REQ_TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "a.rb"), "x\n")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      err = assert_raises(ArgumentError) do
        Treegrep::SearchRun.collect_content_match_text_listing_lines(
          effective, "a.rb", "",
          filename_match_options: { regex: false, smart_case: false }
        )
      end
      assert_match(/content query/i, err.message)
    end
  end

  # [IMPL-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [ARCH-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH]
  def test_format_content_match_text_line_REQ_TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH
    assert_equal "/tmp/f:42:hello",
                 Treegrep::SearchRun.format_content_match_text_line("/tmp/f", 42, "hello")
  end
end
