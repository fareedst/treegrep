# frozen_string_literal: true

require "fileutils"
require "minitest/autorun"
require_relative "../../lib/treegrep/search_root"
require_relative "../../lib/treegrep/filename_text_match"

# REQ-TREEGREP_MINIMUM_SEARCH_DEPTH — skip files shallower than min_depth from search root
class SearchRootMinDepthTest < Minitest::Test
  # [IMPL-TREEGREP_MINIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MINIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MINIMUM_SEARCH_DEPTH]
  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH]
  # How: REQ example — root.txt depth 0, src/app.rb depth 1; min_depth 1 → only app.rb.
  def test_min_depth_one_excludes_root_file_REQ_TREEGREP_MINIMUM_SEARCH_DEPTH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "root.txt"), "r")
      FileUtils.mkdir_p(File.join(tmpdir, "src"))
      File.write(File.join(tmpdir, "src", "app.rb"), "a")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(effective, min_depth: 1) do |p|
        paths << p if Treegrep::FilenameTextMatch.keep_path?(p, "app", regex: false, smart_case: false)
      end
      assert_equal 1, paths.size
      assert paths.first.end_with?("#{File::SEPARATOR}app.rb")
    end
  end

  # [IMPL-TREEGREP_MINIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MINIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MINIMUM_SEARCH_DEPTH]
  # How: min_depth 0 includes root-level files.
  def test_min_depth_zero_includes_root_file_REQ_TREEGREP_MINIMUM_SEARCH_DEPTH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "root.txt"), "r")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(effective, min_depth: 0) do |p|
        paths << p if p.end_with?("root.txt")
      end
      assert_equal 1, paths.size
    end
  end

  # [IMPL-TREEGREP_MINIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MINIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MINIMUM_SEARCH_DEPTH]
  # How: Negative min_depth → InvalidMinDepthError before Find.
  def test_negative_min_depth_raises_invalid_value_REQ_TREEGREP_MINIMUM_SEARCH_DEPTH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "x.txt"), "x")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      err = assert_raises(Treegrep::SearchRoot::InvalidMinDepthError) do
        Treegrep::SearchRoot.traverse_for_search(effective, min_depth: -1) { |_p| flunk "traverse should not run" }
      end
      assert_match(/invalid min_depth|non-negative/i, err.message)
    end
  end

  # [IMPL-TREEGREP_MINIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MINIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MINIMUM_SEARCH_DEPTH]
  # How: Non-Integer min_depth → InvalidMinDepthError.
  def test_non_integer_min_depth_raises_REQ_TREEGREP_MINIMUM_SEARCH_DEPTH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      assert_raises(Treegrep::SearchRoot::InvalidMinDepthError) do
        Treegrep::SearchRoot.traverse_for_search(effective, min_depth: "1") { |_p| flunk "traverse should not run" }
      end
    end
  end

  # [IMPL-TREEGREP_MINIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MINIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MINIMUM_SEARCH_DEPTH]
  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  def test_traverse_after_validate_forwards_min_depth_REQ_TREEGREP_MINIMUM_SEARCH_DEPTH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "top.rb"), "t")
      FileUtils.mkdir_p(File.join(tmpdir, "lib"))
      File.write(File.join(tmpdir, "lib", "x.rb"), "x")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search_after_validating_queries(
        effective, ".rb", "", min_depth: 1
      ) do |p|
        paths << p if p.end_with?(".rb")
      end
      assert_equal 1, paths.size
      assert paths.first.include?("#{File::SEPARATOR}lib#{File::SEPARATOR}")
    end
  end
end
