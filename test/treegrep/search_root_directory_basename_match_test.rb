# frozen_string_literal: true

require "fileutils"
require "minitest/autorun"
require_relative "../../lib/treegrep/search_root"

class SearchRootDirectoryBasenameMatchTest < Minitest::Test
  # [IMPL-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH] [ARCH-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH] [REQ-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH]
  def test_yields_matching_dirs_not_files_REQ_TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      cwd = File.realpath(tmpdir)
      Dir.mkdir(File.join(tmpdir, "FooBar"))
      Dir.mkdir(File.join(tmpdir, "food"))
      File.write(File.join(tmpdir, "foo.txt"), "x")
      root = Treegrep::SearchRoot.effective_search_root("", cwd)
      paths = []
      Treegrep::SearchRoot.each_matching_directory_path_after_validating_queries(root, "foo") do |p|
        paths << p
      end
      assert_equal 2, paths.size
      basenames = paths.map { |p| File.basename(p) }.sort
      assert_equal %w[FooBar food], basenames
      refute paths.any? { |p| File.file?(p) }
    end
  end

  # [IMPL-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH] [ARCH-TREEGREP_EXCLUDE_DIRECTORY_EXACT_NAME] [REQ-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH]
  def test_exclude_dir_tmp_not_listed_when_query_matches_tmp_REQ_TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      cwd = File.realpath(tmpdir)
      Dir.mkdir(File.join(tmpdir, "tmp"))
      Dir.mkdir(File.join(tmpdir, "tmp2"))
      root = Treegrep::SearchRoot.effective_search_root("", cwd)
      paths = []
      Treegrep::SearchRoot.each_matching_directory_path_after_validating_queries(
        root, "tmp", exclude_dir_names: ["tmp"]
      ) do |p|
        paths << p
      end
      assert_equal 1, paths.size
      assert_equal "tmp2", File.basename(paths.first)
    end
  end

  # [IMPL-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH] [ARCH-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH] [REQ-TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH]
  def test_count_matches_enumeration_REQ_TREEGREP_DIRECTORY_BASENAME_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      cwd = File.realpath(tmpdir)
      Dir.mkdir(File.join(tmpdir, "alpha"))
      root = Treegrep::SearchRoot.effective_search_root("", cwd)
      n = 0
      Treegrep::SearchRoot.each_matching_directory_path_after_validating_queries(root, "alp") { n += 1 }
      c = Treegrep::SearchRoot.count_matching_directories_after_validating_queries(root, "alp")
      assert_equal n, c
    end
  end
end