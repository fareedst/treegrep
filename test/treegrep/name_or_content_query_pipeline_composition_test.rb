# frozen_string_literal: true

require "minitest/autorun"
require_relative "../../lib/treegrep/search_root"
require_relative "../../lib/treegrep/search_match"

# Full ORDER slice: validated traverse → SearchMatch.path_matches_search_run? (default match_logic :and).
# [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
# [IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH]
# [IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH]
# [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH]
# [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH]
module NameOrContentQueryPipelineTestHelper
  module_function

  # How: Per-file pipeline — delegates to SearchMatch (AND when both queries active; name-only / content-only unchanged).
  def collect_paths(effective_root, filename_query, content_query, match_logic: :and, filename_match_options: {}, content_match_options: {})
    paths = []
    Treegrep::SearchRoot.traverse_for_search_after_validating_queries(
      effective_root, filename_query, content_query
    ) do |path|
      next unless Treegrep::SearchMatch.path_matches_search_run?(
        path, filename_query, content_query,
        match_logic: match_logic,
        filename_match_options: filename_match_options,
        content_match_options: content_match_options
      )

      paths << path
    end
    paths
  end
end

class NameOrContentQueryPipelineCompositionTest < Minitest::Test
  include NameOrContentQueryPipelineTestHelper

  # How: Prompt Example 1 — alpha.txt has no body match requirement; name-only 'alpha' still returns the file.
  def test_name_only_returns_file_even_when_body_has_no_matching_content_REQ_TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "alpha.txt"), "body without the name substring in content")
      File.write(File.join(tmpdir, "beta.txt"), "alpha word appears here but wrong basename")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = collect_paths(effective, "alpha", "")
      assert_equal 1, paths.size
      assert paths.first.end_with?("alpha.txt"), "expected name-only match on basename, not content"
    end
  end

  # How: Prompt Example 2 — content-only; basename would fail a hypothetical name filter but empty name query does not exclude.
  def test_content_only_returns_file_when_basename_would_not_match_name_pattern_REQ_TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "beta.txt"), "matching phrase inside file")
      File.write(File.join(tmpdir, "alpha.txt"), "no hit here")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = collect_paths(effective, "", "matching phrase")
      assert_equal 1, paths.size
      assert paths.first.end_with?("beta.txt")
    end
  end

  # How: Boundary — neither query active raises before any path collection (whitespace-only counts as inactive).
  def test_neither_query_active_raises_empty_search_queries_error_REQ_TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "x.txt"), "y")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      assert_raises(Treegrep::SearchRun::EmptySearchQueriesError) do
        collect_paths(effective, "  \t", "   ")
      end
    end
  end

  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  # [IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH]
  # [IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH]
  # How: Composition binding — traverse_for_search_after_validating_queries (SearchRoot+SearchRun) invokes callback;
  #      each match_logic in Treegrep::SearchMatch.supported_match_logics (DATA SUPPORTED_MATCH_LOGICS / FUNCTION SUPPORTED_MATCH_LOGIC_VALUES)
  #      drives PATH_MATCHES_SEARCH_RUN with distinct AND vs OR path counts (no UI).
  def test_pipeline_each_supported_match_logic_dual_query_REQ_TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "app.rb"), "token")
      File.write(File.join(tmpdir, "notes.txt"), "token")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)

      Treegrep::SearchMatch.supported_match_logics.each do |logic|
        paths = collect_paths(effective, ".rb", "token", match_logic: logic)
        case logic
        when :and
          assert_equal 1, paths.size, "expected :and intersection (basename .rb + content token)"
          assert paths.first.end_with?("app.rb")
        when :or
          assert_equal 2, paths.size, "expected :or union"
          assert_equal %w[app.rb notes.txt], paths.map { |p| File.basename(p) }.sort
        else
          flunk "supported_match_logics included unexpected #{logic.inspect}"
        end
      end
    end
  end
end
