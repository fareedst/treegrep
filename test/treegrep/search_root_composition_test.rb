# frozen_string_literal: true

require "securerandom"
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
  # [IMPL-TREEGREP_MISSING_SEARCH_ROOT] [ARCH-TREEGREP_MISSING_SEARCH_ROOT] [REQ-TREEGREP_MISSING_SEARCH_ROOT]
  # How: Binding — COMPOSITION ON failure when default branch cannot canonicalize process_cwd; ORDER must stop before ATTACH / TRAVERSE (no UI).
  def test_pipeline_unresolvable_process_cwd_aborts_before_attach_and_traverse_REQ_TREEGREP_DEFAULT_SEARCH_ROOT
    bogus_cwd = "/tmp/treegrep_bogus_pipeline_cwd_#{Process.pid}_#{SecureRandom.hex(6)}"
    refute File.exist?(bogus_cwd), "precondition: process_cwd must not exist"
    run_summary = {}
    collected = []
    err = assert_raises(Treegrep::SearchRoot::InvalidSearchRootError) do
      effective = Treegrep::SearchRoot.effective_search_root("", bogus_cwd)
      Treegrep::SearchRoot.attach_summary_search_root(run_summary, effective)
      Treegrep::SearchRoot.traverse_for_search(effective) { |p| collected << p }
    end
    assert_includes err.message, bogus_cwd
    assert_empty collected
    refute run_summary.key?("effective_search_root")
  end

  # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
  # How: Binding — COMPOSITION ON failure when process_cwd is nil; validate_process_cwd! at EFFECTIVE_SEARCH_ROOT entry; ORDER stops before ATTACH / TRAVERSE (Phase G; no UI).
  def test_pipeline_nil_process_cwd_aborts_before_attach_and_traverse_REQ_TREEGREP_DEFAULT_SEARCH_ROOT
    run_summary = {}
    collected = []
    err = assert_raises(Treegrep::SearchRoot::InvalidSearchRootError) do
      effective = Treegrep::SearchRoot.effective_search_root("", nil)
      Treegrep::SearchRoot.attach_summary_search_root(run_summary, effective)
      Treegrep::SearchRoot.traverse_for_search(effective) { |p| collected << p }
    end
    assert_match(/process_cwd/i, err.message)
    assert_empty collected
    refute run_summary.key?("effective_search_root")
  end

  # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
  # How: Binding — COMPOSITION ON failure when process_cwd names an existing non-directory (PROCEDURE validate_process_cwd!, EXISTS && !IS_DIRECTORY);
  # ORDER stops before ATTACH_SUMMARY_SEARCH_ROOT / TRAVERSE_FOR_SEARCH; no summary key, no traversal callbacks (Phase G; no UI).
  def test_pipeline_file_as_process_cwd_aborts_before_attach_and_traverse_REQ_TREEGREP_DEFAULT_SEARCH_ROOT
    Dir.mktmpdir do |tmpdir|
      file_abs = File.join(tmpdir, "cwd_is_file.txt")
      File.write(file_abs, "x")
      file_abs = File.realpath(file_abs)
      assert File.file?(file_abs), "precondition: process_cwd must be a file path"

      run_summary = {}
      collected = []
      err = assert_raises(Treegrep::SearchRoot::InvalidSearchRootError) do
        effective = Treegrep::SearchRoot.effective_search_root("", file_abs)
        Treegrep::SearchRoot.attach_summary_search_root(run_summary, effective)
        Treegrep::SearchRoot.traverse_for_search(effective) { |p| collected << p }
      end
      assert_match(/process_cwd/i, err.message)
      assert_empty collected
      refute run_summary.key?("effective_search_root")
    end
  end

  # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
  # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
  # How: Default-root branch (empty user path); COMPOSITION ORDER — summary and TRAVERSE_FOR_SEARCH share effective_root; paths stay under root (subtree rule applies to explicit roots too; see filename_text_match_composition_test explicit examples).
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

  # [IMPL-TREEGREP_MISSING_SEARCH_ROOT] [ARCH-TREEGREP_MISSING_SEARCH_ROOT] [REQ-TREEGREP_MISSING_SEARCH_ROOT]
  # How: REQ example_acceptance — /tmp/nope missing; error names path; no traverse callbacks; no summary.
  def test_pipeline_missing_root_tmp_nope_example_REQ_TREEGREP_MISSING_SEARCH_ROOT
    skip "/tmp/nope exists on this host" if File.exist?("/tmp/nope")

    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      nope = "/tmp/nope"
      run_summary = {}
      collected = []
      err = assert_raises(Treegrep::SearchRoot::InvalidSearchRootError) do
        effective = Treegrep::SearchRoot.effective_search_root(nope, process_cwd)
        Treegrep::SearchRoot.attach_summary_search_root(run_summary, effective)
        Treegrep::SearchRoot.traverse_for_search(effective) { |p| collected << p }
      end
      assert_includes err.message, nope
      assert_empty collected
      refute run_summary.key?("effective_search_root")
    end
  end

  # [IMPL-TREEGREP_MISSING_SEARCH_ROOT] [ARCH-TREEGREP_MISSING_SEARCH_ROOT] [REQ-TREEGREP_MISSING_SEARCH_ROOT]
  # How: EFFECTIVE_SEARCH_ROOT fails before ATTACH / TRAVERSE — no summary mutation, no callbacks, no matches.
  def test_pipeline_missing_explicit_root_aborts_before_traverse_REQ_TREEGREP_MISSING_SEARCH_ROOT
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "present.txt"), "x")
      missing = File.join(tmpdir, "absent_#{SecureRandom.hex(4)}")
      refute File.exist?(missing), "precondition"
      run_summary = {}
      collected = []
      err = assert_raises(Treegrep::SearchRoot::InvalidSearchRootError) do
        effective = Treegrep::SearchRoot.effective_search_root(missing, process_cwd)
        Treegrep::SearchRoot.attach_summary_search_root(run_summary, effective)
        Treegrep::SearchRoot.traverse_for_search(effective) { |p| collected << p }
      end
      assert_includes err.message, missing
      assert_empty collected
      refute run_summary.key?("effective_search_root")
    end
  end

  # [IMPL-TREEGREP_SEARCH_ROOT_DIRECTORY] [ARCH-TREEGREP_SEARCH_ROOT_DIRECTORY] [REQ-TREEGREP_SEARCH_ROOT_DIRECTORY]
  # How: REQ example_acceptance — README.md is a file; root README.md → error requires directory + names path; no traverse; no summary.
  def test_pipeline_file_as_explicit_root_aborts_before_traverse_REQ_TREEGREP_SEARCH_ROOT_DIRECTORY
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "README.md"), "# doc")
      run_summary = {}
      collected = []
      err = assert_raises(Treegrep::SearchRoot::InvalidSearchRootError) do
        effective = Treegrep::SearchRoot.effective_search_root("README.md", process_cwd)
        Treegrep::SearchRoot.attach_summary_search_root(run_summary, effective)
        Treegrep::SearchRoot.traverse_for_search(effective) { |p| collected << p }
      end
      assert_includes err.message.downcase, "directory"
      assert_includes err.message, "README.md"
      assert_empty collected
      refute run_summary.key?("effective_search_root")
    end
  end
end
