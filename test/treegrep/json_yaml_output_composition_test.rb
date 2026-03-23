# frozen_string_literal: true

require "json"
require "yaml"
require "minitest/autorun"
require_relative "../../lib/treegrep/search_root"
require_relative "../../lib/treegrep/search_run"

# Phase G [PROC-IMPL_CODE_TEST_SYNC]: bindings between SearchRun output-mode validation, session summary
# output_options, and JSON vs YAML structured formatters (shared search_matches). No UI.
class JsonYamlOutputCompositionTest < Minitest::Test
  MATCH_OPTS = { regex: false, smart_case: false }.freeze

  # [IMPL-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [IMPL-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH] [REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH]
  # How: COMPOSITION_VALIDATE_OUTPUT_MODE_TO_SESSION_SUMMARY — validate_output_mode!(sym) accepts :json/:yaml/:text; build_session_summary_content(output_mode: sym) emits output_options.output_mode string matching sym (Phase G).
  def test_composition_validate_output_mode_aligns_session_summary_output_mode_string_REQ_TREEGREP_SESSION_SUMMARY_CONTENT_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      effective = Treegrep::SearchRoot.effective_search_root("", File.realpath(tmpdir))
      %i[json yaml text].each do |mode|
        assert_equal mode, Treegrep::SearchRun.validate_output_mode!(mode)
        sum = Treegrep::SearchRun.build_session_summary_content(
          effective, "a", "",
          match_count: 0,
          output_mode: mode,
          filename_match_options: MATCH_OPTS
        )
        assert_equal mode.to_s, sum["output_options"]["output_mode"],
                     "session summary output_options must echo validated mode #{mode.inspect}"
      end
    end
  end

  # [IMPL-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH]
  # How: COMPOSITION — nil output_mode validates to :text; explicit :text in session summary yields string \"text\" (aligns with VALIDATE_OUTPUT_MODE plain-text alias).
  def test_composition_validate_output_mode_nil_and_text_align_session_summary_REQ_TREEGREP_JSON_OUTPUT_TEXT_MATCH
    assert_equal :text, Treegrep::SearchRun.validate_output_mode!(nil)
    assert_equal :text, Treegrep::SearchRun.validate_output_mode!(:text)
    Dir.mktmpdir do |tmpdir|
      effective = Treegrep::SearchRoot.effective_search_root("", File.realpath(tmpdir))
      sum = Treegrep::SearchRun.build_session_summary_content(
        effective, "a", "",
        match_count: 0,
        output_mode: :text,
        filename_match_options: MATCH_OPTS
      )
      assert_equal "text", sum["output_options"]["output_mode"]
    end
  end

  # [IMPL-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [IMPL-TREEGREP_YAML_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_YAML_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_YAML_OUTPUT_TEXT_MATCH]
  # How: COMPOSITION_JSON_YAML_SHARED_MATCHES — FORMAT_JSON_SEARCH_OUTPUT and FORMAT_YAML_SEARCH_OUTPUT call SEARCH_MATCHES_FOR_STRUCTURED_OUTPUT; same inputs yield identical matches arrays (Phase G; YAML adds applied_filters only in search_summary).
  def test_composition_json_and_yaml_share_match_records_for_same_inputs_REQ_TREEGREP_JSON_OUTPUT_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "a.rb"), "x\n")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      raw_j = Treegrep::SearchRun.format_json_search_output(
        effective, "a.rb", "",
        filename_match_options: MATCH_OPTS
      )
      raw_y = Treegrep::SearchRun.format_yaml_search_output(
        effective, "a.rb", "",
        filename_match_options: MATCH_OPTS,
        match_logic: :and
      )
      doc_j = JSON.parse(raw_j)
      doc_y = YAML.safe_load(raw_y)
      assert_equal doc_j["matches"], doc_y["matches"]
      assert_equal doc_j["search_summary"]["effective_search_root"],
                   doc_y["search_summary"]["effective_search_root"]
    end
  end
end
