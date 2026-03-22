# frozen_string_literal: true

require "minitest/autorun"
require_relative "../../lib/treegrep/search_root"
require_relative "../../lib/treegrep/search_run"

# [IMPL-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH] [ARCH-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH]
# [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
# [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH]
class TextOutputFilenameMatchTest < Minitest::Test
  # [IMPL-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH] [ARCH-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH]
  # How: Example 1 — name-only query; text output lists matching path (app.rb).
  def test_filename_only_text_output_lists_matching_path_REQ_TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      app = File.join(tmpdir, "app.rb")
      File.write(app, "no filename token in body\n")
      File.write(File.join(tmpdir, "other.txt"), "x\n")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      lines = Treegrep::SearchRun.collect_filename_only_text_listing_lines(
        effective, "app.rb", "",
        filename_match_options: { regex: false, smart_case: false }
      )
      assert_equal 1, lines.size
      assert_equal File.realpath(app), lines.first

      out = Treegrep::SearchRun.format_text_search_output(
        count_only: false,
        match_count: lines.size,
        listing_lines: lines
      )
      assert_includes out, "app.rb"
      assert_equal File.realpath(app), out.lines(chomp: true).first
    end
  end

  # [IMPL-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH] [ARCH-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH]
  # How: Boundary — duplicate path strings in listing collapse to one line (stable order).
  def test_uniq_text_listing_lines_drops_duplicate_strings_REQ_TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH
    assert_equal %w[/a /b], Treegrep::SearchRun.uniq_text_listing_lines(%w[/a /a /b /a])
  end

  # [IMPL-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH] [ARCH-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH]
  # How: Active content query → ArgumentError (callers use content text formatter per [60]).
  def test_collect_filename_only_raises_when_content_query_active_REQ_TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "app.rb"), "x\n")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      err = assert_raises(ArgumentError) do
        Treegrep::SearchRun.collect_filename_only_text_listing_lines(
          effective, "app", "x",
          filename_match_options: { regex: false, smart_case: false },
          content_match_options: { regex: false, smart_case: false }
        )
      end
      assert_match(/filename-only|content query/i, err.message)
    end
  end
end
