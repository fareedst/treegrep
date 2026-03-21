# frozen_string_literal: true

require "minitest/autorun"
require_relative "../../lib/treegrep/search_root"

# Composition: COMPOSITION block + ORDER — IMPL-TREEGREP_DEFAULT_SEARCH_ROOT (with explicit IMPL in pipeline order)
class SearchRootCompositionPipelineTest < Minitest::Test
  # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
  # How: Binding — caller runs EFFECTIVE_SEARCH_ROOT then ATTACH_SUMMARY_SEARCH_ROOT with the same effective_root;
  # verifies trigger → units invoked → summary effect (no UI).
  def test_pipeline_effective_search_root_then_attach_summary_REQ_TREEGREP_DEFAULT_SEARCH_ROOT
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      run_summary = {}
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      Treegrep::SearchRoot.attach_summary_search_root(run_summary, effective)
      assert_equal process_cwd.to_s, run_summary["effective_search_root"]
    end
  end

  # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
  # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
  # How: COMPOSITION ORDER through TRAVERSE_FOR_SEARCH — same effective_root for summary and traversal; callback sees file under root only.
  def test_pipeline_effective_attach_traverse_collects_file_under_root_REQ_TREEGREP_EXPLICIT_SEARCH_ROOT
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "under.txt"), "x")
      run_summary = {}
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      Treegrep::SearchRoot.attach_summary_search_root(run_summary, effective)
      collected = []
      Treegrep::SearchRoot.traverse_for_search(effective) { |p| collected << p }
      assert_equal process_cwd.to_s, run_summary["effective_search_root"]
      assert collected.any? { |p| p.end_with?("under.txt") }
      collected.each do |p|
        assert p.start_with?(effective), "path must stay under root: #{p}"
      end
    end
  end
end
