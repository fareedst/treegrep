# frozen_string_literal: true

require "yaml"
require "minitest/autorun"
require_relative "../../lib/treegrep/search_root"
require_relative "../../lib/treegrep/search_run"

# [IMPL-TREEGREP_YAML_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_YAML_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_YAML_OUTPUT_TEXT_MATCH]
# [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
# [IMPL-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [ARCH-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH]
class YamlOutputSearchTest < Minitest::Test
  # [IMPL-TREEGREP_YAML_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_YAML_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_YAML_OUTPUT_TEXT_MATCH]
  # How: Boundary — multiple content hits in one file yield multiple match rows under matches.
  def test_yaml_multiple_content_hits_same_file_REQ_TREEGREP_YAML_OUTPUT_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      f = File.join(tmpdir, "x.txt")
      File.write(f, "hit\nno\nhit\n")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      raw = Treegrep::SearchRun.format_yaml_search_output(
        effective, "", "hit",
        content_match_options: { regex: false, smart_case: false },
        match_logic: :and
      )
      doc = YAML.safe_load(raw)
      assert_equal 2, doc["matches"].size
      assert_equal [1, 3], doc["matches"].map { |m| m["line_number"] }
    end
  end

  # [IMPL-TREEGREP_YAML_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_YAML_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_YAML_OUTPUT_TEXT_MATCH]
  # How: Example 1 — one content match; YAML includes match and applied_filters (queries + match_logic).
  def test_yaml_content_match_includes_filters_and_hit_REQ_TREEGREP_YAML_OUTPUT_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      f = File.join(tmpdir, "app.rb")
      File.write(f, "x\ntoken\n")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      raw = Treegrep::SearchRun.format_yaml_search_output(
        effective, "", "token",
        content_match_options: { regex: false, smart_case: false },
        match_logic: :and
      )
      doc = YAML.safe_load(raw)
      sum = doc["search_summary"]
      assert_equal effective.to_s, sum["effective_search_root"]
      filters = sum["applied_filters"]
      assert_equal "", filters["filename_query"]
      assert_equal "token", filters["content_query"]
      assert_equal "and", filters["match_logic"]

      assert_equal 1, doc["matches"].size
      m = doc["matches"].first
      assert_equal "content", m["kind"]
      assert_equal 2, m["line_number"]
      assert_equal "token", m["line"]
      assert_equal File.realpath(f), m["path"]
    end
  end

  # [IMPL-TREEGREP_YAML_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_YAML_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_YAML_OUTPUT_TEXT_MATCH]
  def test_yaml_zero_matches_valid_document_REQ_TREEGREP_YAML_OUTPUT_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "only.txt"), "nope\n")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      raw = Treegrep::SearchRun.format_yaml_search_output(
        effective, "zzz_missing", "",
        filename_match_options: { regex: false, smart_case: false }
      )
      doc = YAML.safe_load(raw)
      assert_equal [], doc["matches"]
      assert_equal effective.to_s, doc["search_summary"]["effective_search_root"]
      assert_equal "zzz_missing", doc["search_summary"]["applied_filters"]["filename_query"]
    end
  end

  # [IMPL-TREEGREP_YAML_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_YAML_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_YAML_OUTPUT_TEXT_MATCH]
  def test_validate_output_mode_yaml_REQ_TREEGREP_YAML_OUTPUT_TEXT_MATCH
    assert_equal :yaml, Treegrep::SearchRun.validate_output_mode!(:yaml)
  end
end
