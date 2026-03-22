# frozen_string_literal: true

require "fileutils"
require "minitest/autorun"
require_relative "../../lib/treegrep/filename_text_match"
require_relative "../../lib/treegrep/search_root"

# REQ-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT — dot-segment paths skipped unless include_hidden
class SearchRootHiddenFilesTest < Minitest::Test
  # [IMPL-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [ARCH-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [REQ-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT]
  def test_default_skips_dotfile_and_file_under_dot_dir_REQ_TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, ".env"), "s")
      FileUtils.mkdir_p(File.join(tmpdir, "src", ".cache"))
      File.write(File.join(tmpdir, "src", ".cache", "a.txt"), "a")
      File.write(File.join(tmpdir, "src", "app.rb"), "r")
      File.write(File.join(tmpdir, "readme.txt"), "v")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(effective) do |p|
        paths << File.basename(p)
      end
      assert_includes paths, "app.rb"
      assert_includes paths, "readme.txt"
      refute_includes paths, ".env"
      refute_includes paths, "a.txt"
    end
  end

  # [IMPL-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [ARCH-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [REQ-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT]
  def test_include_hidden_true_yields_dot_paths_REQ_TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, ".env"), "s")
      FileUtils.mkdir_p(File.join(tmpdir, "src", ".cache"))
      File.write(File.join(tmpdir, "src", ".cache", "a.txt"), "a")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(effective, include_hidden: true) do |p|
        paths << File.basename(p)
      end
      assert_includes paths, ".env"
      assert_includes paths, "a.txt"
    end
  end

  # [IMPL-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [ARCH-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [REQ-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT]
  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  def test_traverse_after_validate_forwards_include_hidden_REQ_TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, ".secret.rb"), "x")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search_after_validating_queries(
        effective, ".rb", "", include_hidden: true
      ) do |p|
        paths << File.basename(p)
      end
      assert_includes paths, ".secret.rb"
    end
  end

  # [IMPL-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [ARCH-TREEGREP_INCLUDE_HIDDEN_FILES] [REQ-TREEGREP_INCLUDE_HIDDEN_FILES]
  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH]
  def test_filename_search_dotenv_with_include_hidden_returns_dotenv_REQ_TREEGREP_INCLUDE_HIDDEN_FILES
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, ".env"), "k=v")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      matches = []
      Treegrep::SearchRoot.traverse_for_search_after_validating_queries(
        effective, ".env", "", include_hidden: true
      ) do |p|
        matches << p if Treegrep::FilenameTextMatch.keep_path?(p, ".env", regex: false, smart_case: false)
      end
      assert_equal [File.realpath(File.join(tmpdir, ".env"))], matches
    end
  end

  # [IMPL-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [ARCH-TREEGREP_INCLUDE_HIDDEN_FILES] [REQ-TREEGREP_INCLUDE_HIDDEN_FILES]
  # [IMPL-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_EXCLUDE_FILE_EXTENSIONS]
  def test_include_hidden_true_other_filters_still_exclude_REQ_TREEGREP_INCLUDE_HIDDEN_FILES
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, ".env"), "k=v")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search_after_validating_queries(
        effective, ".env", "", include_hidden: true, exclude_extensions: [".env"]
      ) do |p|
        paths << p if Treegrep::FilenameTextMatch.keep_path?(p, ".env", regex: false, smart_case: false)
      end
      assert_empty paths
    end
  end
end
