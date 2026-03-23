# frozen_string_literal: true

require "fileutils"
require "open3"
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

  # [IMPL-TREEGREP_MAXIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MAXIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MAXIMUM_SEARCH_DEPTH]
  # [IMPL-TREEGREP_MINIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MINIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MINIMUM_SEARCH_DEPTH]
  # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH]
  # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_RENAMED_DEFAULT_TEXT_MATCH]
  # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_EXCLUDE_DELETED_DEFAULT_TEXT_MATCH]
  # How: procedure each_commit_scope_path_missing_from_worktree — OUTPUT must not yield nested deleted path when depth > max_depth (max_depth 0 excludes depth-1 path).
  def test_each_commit_scope_missing_worktree_max_depth_zero_excludes_nested_deleted_path_REQ_TREEGREP_MAXIMUM_SEARCH_DEPTH
    skip "git not available" unless git_available_for_max_depth_git_test?

    Dir.mktmpdir do |tmpdir|
      init_repo_for_max_depth_git_test!(tmpdir)
      File.write(File.join(tmpdir, "keep.rb"), "k\n")
      assert system("git", "-C", tmpdir, "add", "keep.rb"), "git add keep"
      assert system("git", "-C", tmpdir, "commit", "-m", "c1", "--no-verify", "-q"), "git c1"
      FileUtils.mkdir_p(File.join(tmpdir, "nested"))
      File.write(File.join(tmpdir, "nested", "gone.rb"), "g\n")
      assert system("git", "-C", tmpdir, "add", "nested/gone.rb"), "git add gone"
      assert system("git", "-C", tmpdir, "commit", "-m", "c2", "--no-verify", "-q"), "git c2"
      assert system("git", "-C", tmpdir, "rm", "-q", "nested/gone.rb"), "git rm"
      assert system("git", "-C", tmpdir, "commit", "-m", "del", "--no-verify", "-q"), "git del"
      del_oid = `git -C #{tmpdir} rev-parse HEAD`.strip

      effective = File.realpath(tmpdir)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(
        effective,
        git_scope: :specific_commit,
        commit_ref: del_oid,
        include_deleted: true,
        max_depth: 0
      ) { |p| paths << p }

      nested_gone_abs = File.join(effective, "nested", "gone.rb")
      refute_includes paths, nested_gone_abs,
                     "nested deleted path at depth 1 must not be yielded when max_depth is 0"
    end
  end

  private

  def git_available_for_max_depth_git_test?
    _o, _e, st = Open3.capture3("git", "--version")
    st.success?
  end

  def init_repo_for_max_depth_git_test!(root)
    assert system({ "GIT_TERMINAL_PROMPT" => "0" }, "git", "-C", root, "init", "-q"), "git init failed"
    assert system("git", "-C", root, "config", "user.email", "test@example.com"), "git config email"
    assert system("git", "-C", root, "config", "user.name", "test"), "git config name"
  end
end
