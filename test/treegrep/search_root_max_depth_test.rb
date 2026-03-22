# frozen_string_literal: true

require "fileutils"
require "minitest/autorun"
require_relative "../../lib/treegrep/search_root"

# REQ-TREEGREP_MAXIMUM_SEARCH_DEPTH — skip files deeper than max_depth from search root
class SearchRootMaxDepthTest < Minitest::Test
  # [IMPL-TREEGREP_MAXIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MAXIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MAXIMUM_SEARCH_DEPTH]
  # How: REQ example — depths 0,1,2; max_depth 1 keeps root and one level only.
  def test_max_depth_one_excludes_depth_two_file_REQ_TREEGREP_MAXIMUM_SEARCH_DEPTH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "root.txt"), "r")
      FileUtils.mkdir_p(File.join(tmpdir, "src", "lib"))
      File.write(File.join(tmpdir, "src", "app.rb"), "a")
      File.write(File.join(tmpdir, "src", "lib", "a.rb"), "b")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(effective, max_depth: 1) do |p|
        paths << p if File.file?(p)
      end
      basenames = paths.map { |p| File.basename(p) }.sort
      assert_equal %w[app.rb root.txt].sort, basenames.sort
      refute_includes basenames, "a.rb"
    end
  end

  # [IMPL-TREEGREP_MAXIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MAXIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MAXIMUM_SEARCH_DEPTH]
  def test_negative_max_depth_raises_invalid_value_REQ_TREEGREP_MAXIMUM_SEARCH_DEPTH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "x.txt"), "x")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      err = assert_raises(Treegrep::SearchRoot::InvalidMaxDepthError) do
        Treegrep::SearchRoot.traverse_for_search(effective, max_depth: -1) { |_p| flunk "traverse should not run" }
      end
      assert_match(/invalid max_depth|non-negative/i, err.message)
    end
  end

  # [IMPL-TREEGREP_MAXIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MAXIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MAXIMUM_SEARCH_DEPTH]
  # [IMPL-TREEGREP_MINIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MINIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MINIMUM_SEARCH_DEPTH]
  def test_min_depth_greater_than_max_depth_raises_invalid_range_REQ_TREEGREP_MAXIMUM_SEARCH_DEPTH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "x.txt"), "x")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      err = assert_raises(Treegrep::SearchRoot::InvalidSearchDepthRangeError) do
        Treegrep::SearchRoot.traverse_for_search(effective, min_depth: 2, max_depth: 1) { |_p| flunk "traverse should not run" }
      end
      assert_match(/depth range|min_depth|max_depth/i, err.message)
    end
  end

  # [IMPL-TREEGREP_MAXIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MAXIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MAXIMUM_SEARCH_DEPTH]
  def test_non_integer_max_depth_raises_REQ_TREEGREP_MAXIMUM_SEARCH_DEPTH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      assert_raises(Treegrep::SearchRoot::InvalidMaxDepthError) do
        Treegrep::SearchRoot.traverse_for_search(effective, max_depth: "1") { |_p| flunk "traverse should not run" }
      end
    end
  end

  # [IMPL-TREEGREP_MAXIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MAXIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MAXIMUM_SEARCH_DEPTH]
  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  def test_traverse_after_validate_forwards_max_depth_REQ_TREEGREP_MAXIMUM_SEARCH_DEPTH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "top.rb"), "t")
      FileUtils.mkdir_p(File.join(tmpdir, "lib", "nested"))
      File.write(File.join(tmpdir, "lib", "x.rb"), "x")
      File.write(File.join(tmpdir, "lib", "nested", "y.rb"), "y")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search_after_validating_queries(
        effective, ".rb", "", max_depth: 1
      ) do |p|
        paths << p if p.end_with?(".rb")
      end
      basenames = paths.map { |p| File.basename(p) }.sort
      assert_equal %w[top.rb x.rb].sort, basenames.sort
      refute_includes basenames, "y.rb"
    end
  end

  # [IMPL-TREEGREP_MAXIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MAXIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MAXIMUM_SEARCH_DEPTH]
  def test_max_depth_zero_only_root_files_REQ_TREEGREP_MAXIMUM_SEARCH_DEPTH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "only.txt"), "o")
      FileUtils.mkdir_p(File.join(tmpdir, "sub"))
      File.write(File.join(tmpdir, "sub", "inner.txt"), "i")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(effective, max_depth: 0) do |p|
        paths << p if File.file?(p)
      end
      assert_equal 1, paths.size
      assert paths.first.end_with?("#{File::SEPARATOR}only.txt")
    end
  end

  # [IMPL-TREEGREP_MAXIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MAXIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MAXIMUM_SEARCH_DEPTH]
  # [IMPL-TREEGREP_MINIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MINIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MINIMUM_SEARCH_DEPTH]
  def test_min_and_max_equal_single_depth_slice_REQ_TREEGREP_MAXIMUM_SEARCH_DEPTH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "root.txt"), "r")
      FileUtils.mkdir_p(File.join(tmpdir, "src"))
      File.write(File.join(tmpdir, "src", "app.rb"), "a")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(effective, min_depth: 1, max_depth: 1) do |p|
        paths << p if File.file?(p)
      end
      assert_equal 1, paths.size
      assert paths.first.end_with?("#{File::SEPARATOR}app.rb")
    end
  end
end
