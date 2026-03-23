# frozen_string_literal: true

require "fileutils"
require "open3"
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

  # procedure each_commit_scope_path_missing_from_worktree — OUTPUT: default include_hidden omits paths under dot-segments (same token set as IMPL essence_pseudocode; this test exercises include_deleted + hidden gate).
  # [IMPL-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [ARCH-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [REQ-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT]
  # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH]
  # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH]
  def test_each_commit_supplemental_skips_deleted_under_hidden_dir_default_include_hidden_REQ_TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT
    skip "git not available" unless git_available_for_hidden_git_test?

    Dir.mktmpdir do |tmpdir|
      init_repo_for_hidden_git_test!(tmpdir)
      File.write(File.join(tmpdir, "visible.txt"), "v\n")
      assert system("git", "-C", tmpdir, "add", "visible.txt"), "git add visible"
      assert system("git", "-C", tmpdir, "commit", "-m", "c1", "--no-verify", "-q"), "git c1"

      FileUtils.mkdir_p(File.join(tmpdir, "src", ".cache"))
      File.write(File.join(tmpdir, "src", ".cache", "gone.txt"), "g\n")
      assert system("git", "-C", tmpdir, "add", "src/.cache/gone.txt"), "git add gone"
      assert system("git", "-C", tmpdir, "commit", "-m", "c2", "--no-verify", "-q"), "git c2"
      assert system("git", "-C", tmpdir, "rm", "-q", "src/.cache/gone.txt"), "git rm"
      assert system("git", "-C", tmpdir, "commit", "-m", "del", "--no-verify", "-q"), "git del"
      del_oid = `git -C #{tmpdir} rev-parse HEAD`.strip

      effective = File.realpath(tmpdir)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(
        effective,
        git_scope: :specific_commit,
        commit_ref: del_oid,
        include_deleted: true,
        include_hidden: false
      ) { |p| paths << p }

      gone_abs = File.join(effective, "src", ".cache", "gone.txt")
      refute_includes paths, gone_abs,
                      "each_commit_scope_path_missing_from_worktree must not yield deleted path under hidden segment when include_hidden is false"
    end
  end

  # function relative_path_has_hidden_segment? — OUTPUT boolean per dot-segment rule (not '.' or '..' segments).
  # [IMPL-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [ARCH-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT] [REQ-TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT]
  def test_relative_path_has_hidden_segment_predicate_REQ_TREEGREP_HIDDEN_FILES_EXCLUDED_BY_DEFAULT
    m = Treegrep::SearchRoot
    refute m.send(:relative_path_has_hidden_segment?, nil)
    refute m.send(:relative_path_has_hidden_segment?, "")
    refute m.send(:relative_path_has_hidden_segment?, ".")
    refute m.send(:relative_path_has_hidden_segment?, "a/b/c")
    assert m.send(:relative_path_has_hidden_segment?, ".env")
    assert m.send(:relative_path_has_hidden_segment?, "src/.cache/x.txt")
  end

  private

  def git_available_for_hidden_git_test?
    _o, _e, st = Open3.capture3("git", "--version")
    st.success?
  end

  def init_repo_for_hidden_git_test!(root)
    assert system({ "GIT_TERMINAL_PROMPT" => "0" }, "git", "-C", root, "init", "-q"), "git init failed"
    assert system("git", "-C", root, "config", "user.email", "test@example.com"), "git config email"
    assert system("git", "-C", root, "config", "user.name", "test"), "git config name"
  end
end
