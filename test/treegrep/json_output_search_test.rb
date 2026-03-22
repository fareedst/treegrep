# frozen_string_literal: true

require "json"
require "minitest/autorun"
require_relative "../../lib/treegrep/search_root"
require_relative "../../lib/treegrep/search_run"

# [IMPL-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH]
# [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
# [IMPL-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH] [ARCH-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH]
class JsonOutputSearchTest < Minitest::Test
  # [IMPL-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH]
  # How: Example 1 — one file-name match; JSON has effective root and one match entry.
  def test_json_filename_match_includes_root_and_one_match_REQ_TREEGREP_JSON_OUTPUT_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "app.rb"), "x\n")
      File.write(File.join(tmpdir, "other.txt"), "y\n")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      raw = Treegrep::SearchRun.format_json_search_output(
        effective, "app.rb", "",
        filename_match_options: { regex: false, smart_case: false }
      )
      doc = JSON.parse(raw)
      assert_equal effective.to_s, doc["search_summary"]["effective_search_root"]
      assert_equal 1, doc["matches"].size
      m = doc["matches"].first
      assert_equal "filename", m["kind"]
      assert_equal File.realpath(File.join(tmpdir, "app.rb")), m["path"]
    end
  end

  # [IMPL-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH]
  # How: Boundary — no paths match; matches array empty; JSON still parses.
  def test_json_zero_matches_valid_document_REQ_TREEGREP_JSON_OUTPUT_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "only.txt"), "nope\n")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      raw = Treegrep::SearchRun.format_json_search_output(
        effective, "missing_name_xyz", "",
        filename_match_options: { regex: false, smart_case: false }
      )
      doc = JSON.parse(raw)
      assert_equal [], doc["matches"]
      assert_equal effective.to_s, doc["search_summary"]["effective_search_root"]
    end
  end

  # [IMPL-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH]
  # [IMPL-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [ARCH-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH]
  def test_json_content_match_includes_line_fields_REQ_TREEGREP_JSON_OUTPUT_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      f = File.join(tmpdir, "f.rb")
      File.write(f, "a\nb\ntoken here\n")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      raw = Treegrep::SearchRun.format_json_search_output(
        effective, "", "token",
        content_match_options: { regex: false, smart_case: false }
      )
      doc = JSON.parse(raw)
      assert_equal 1, doc["matches"].size
      m = doc["matches"].first
      assert_equal "content", m["kind"]
      assert_equal 3, m["line_number"]
      assert_equal "token here", m["line"]
      assert_equal File.realpath(f), m["path"]
    end
  end

  # [IMPL-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH]
  def test_validate_output_mode_json_and_text_REQ_TREEGREP_JSON_OUTPUT_TEXT_MATCH
    assert_equal :text, Treegrep::SearchRun.validate_output_mode!(nil)
    assert_equal :text, Treegrep::SearchRun.validate_output_mode!(:text)
    assert_equal :json, Treegrep::SearchRun.validate_output_mode!(:json)
    assert_equal :yaml, Treegrep::SearchRun.validate_output_mode!(:yaml)
  end

  # [IMPL-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH]
  def test_validate_output_mode_invalid_raises_REQ_TREEGREP_JSON_OUTPUT_TEXT_MATCH
    err = assert_raises(Treegrep::SearchRun::InvalidOutputModeError) do
      Treegrep::SearchRun.validate_output_mode!(:xml)
    end
    assert_match(/output_mode/i, err.message)
  end
end
