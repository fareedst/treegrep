# frozen_string_literal: true

require "fileutils"
require "open3"
require "minitest/autorun"
require_relative "../../lib/treegrep/search_root"

# REQ-TREEGREP_INCLUDE_FILE_EXTENSIONS — basename must end with one listed extension
class SearchRootIncludeExtensionsTest < Minitest::Test
  # [IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_INCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_INCLUDE_FILE_EXTENSIONS]
  def test_include_ruby_only_REQ_TREEGREP_INCLUDE_FILE_EXTENSIONS
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "app.rb"), "r")
      File.write(File.join(tmpdir, "app.py"), "p")
      File.write(File.join(tmpdir, "README"), "d")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      assert_equal ["app.rb"], basenames_from_traverse_for_search(effective, include_extensions: [".rb"])
    end
  end

  # [IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_INCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_INCLUDE_FILE_EXTENSIONS]
  def test_empty_include_extensions_list_does_not_filter_REQ_TREEGREP_INCLUDE_FILE_EXTENSIONS
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "a.rb"), "r")
      File.write(File.join(tmpdir, "b.txt"), "t")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      assert_equal %w[a.rb b.txt].sort, basenames_from_traverse_for_search(effective, include_extensions: [])
    end
  end

  # [IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_INCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_INCLUDE_FILE_EXTENSIONS]
  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  def test_traverse_after_validate_forwards_include_extensions_REQ_TREEGREP_INCLUDE_FILE_EXTENSIONS
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "x.rb"), "x")
      File.write(File.join(tmpdir, "y.py"), "y")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search_after_validating_queries(
        effective, ".rb", "", include_extensions: %w[rb]
      ) do |p|
        paths << File.basename(p)
      end
      assert_equal ["x.rb"], paths.sort
    end
  end

  # [IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_INCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_INCLUDE_FILE_EXTENSIONS]
  def test_multiple_extensions_or_match_REQ_TREEGREP_INCLUDE_FILE_EXTENSIONS
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "a.rb"), "a")
      File.write(File.join(tmpdir, "b.py"), "b")
      File.write(File.join(tmpdir, "c.md"), "c")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      assert_equal %w[a.rb b.py].sort,
                   basenames_from_traverse_for_search(effective, include_extensions: [".rb", ".py"])
    end
  end

  # [IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_INCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_INCLUDE_FILE_EXTENSIONS]
  # How: Degenerate "." entries are dropped; if none left, same as empty list (no filter).
  def test_dot_only_list_does_not_filter_REQ_TREEGREP_INCLUDE_FILE_EXTENSIONS
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "x.txt"), "x")
      File.write(File.join(tmpdir, "y.rb"), "y")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      assert_equal %w[x.txt y.rb].sort, basenames_from_traverse_for_search(effective, include_extensions: ["."])
    end
  end

  # procedure each_commit_scope_path_missing_from_worktree — Git supplemental extension gate
  # [IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_INCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_INCLUDE_FILE_EXTENSIONS]
  # [IMPL-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_EXCLUDE_FILE_EXTENSIONS]
  # [IMPL-TREEGREP_MINIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MINIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MINIMUM_SEARCH_DEPTH]
  # [IMPL-TREEGREP_MAXIMUM_SEARCH_DEPTH] [ARCH-TREEGREP_MAXIMUM_SEARCH_DEPTH] [REQ-TREEGREP_MAXIMUM_SEARCH_DEPTH]
  # [IMPL-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_SPECIFIC_COMMIT_SCOPE_TEXT_MATCH]
  # [IMPL-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [ARCH-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH] [REQ-TREEGREP_GIT_COMMIT_SCOPES_INCLUDE_DELETED_PATH_MATCH_TEXT_MATCH]
  # How: After depth and Git-scope gates, shared include_ext_suffixes/exclude_ext_suffixes filter deleted paths missing from worktree like regular files — OUTPUT only .rb deleted path, not .py.
  def test_specific_commit_include_deleted_include_extensions_filters_supplemental_paths_REQ_TREEGREP_INCLUDE_FILE_EXTENSIONS
    skip "git not available" unless git_available_for_include_extensions_git_test?

    Dir.mktmpdir do |tmpdir|
      init_repo_for_include_extensions_git_test!(tmpdir)
      File.write(File.join(tmpdir, "gone.rb"), "r\n")
      File.write(File.join(tmpdir, "gone.py"), "p\n")
      assert system("git", "-C", tmpdir, "add", "gone.rb", "gone.py"), "git add"
      assert system("git", "-C", tmpdir, "commit", "-m", "add both", "--no-verify", "-q"), "git commit add"
      assert system("git", "-C", tmpdir, "rm", "-q", "gone.rb", "gone.py"), "git rm both"
      assert system("git", "-C", tmpdir, "commit", "-m", "delete both", "--no-verify", "-q"), "git commit del"
      del_oid, _e, st = Open3.capture3("git", "-C", tmpdir, "rev-parse", "HEAD")
      assert_predicate st, :success?, "git rev-parse HEAD"

      effective = File.realpath(tmpdir)
      basenames = basenames_from_traverse_for_search(
        effective,
        git_scope: :specific_commit,
        commit_ref: del_oid.strip,
        include_deleted: true,
        include_extensions: [".rb"]
      )

      assert_equal ["gone.rb"], basenames,
                   "Git supplemental iterator must apply include_extensions so only deleted .rb path is eligible"
    end
  end

  # procedure normalized_extension_suffix_gate — falsy false must not install a gate
  # [IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_INCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_INCLUDE_FILE_EXTENSIONS]
  # [IMPL-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_EXCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_EXCLUDE_FILE_EXTENSIONS]
  # How: Shared gate for include and exclude paths; INPUT nil/false → OUTPUT nil before Array(); false must match nil (no gate). OUTPUT here: all basenames eligible like include_extensions: nil.
  def test_include_extensions_false_means_no_extension_gate_REQ_TREEGREP_INCLUDE_FILE_EXTENSIONS
    Dir.mktmpdir do |tmpdir|
      File.write(File.join(tmpdir, "a.rb"), "x")
      File.write(File.join(tmpdir, "b.txt"), "y")
      effective = File.realpath(tmpdir)
      assert_equal %w[a.rb b.txt].sort,
                   basenames_from_traverse_for_search(effective, include_extensions: false),
                   "include_extensions: false must not normalize to a .false suffix gate"
    end
  end

  private

  def basenames_from_traverse_for_search(effective, **opts)
    acc = []
    Treegrep::SearchRoot.traverse_for_search(effective, **opts) { |p| acc << File.basename(p) }
    acc.sort
  end

  def git_available_for_include_extensions_git_test?
    _o, _e, st = Open3.capture3("git", "--version")
    st.success?
  end

  def init_repo_for_include_extensions_git_test!(root)
    assert system({ "GIT_TERMINAL_PROMPT" => "0" }, "git", "-C", root, "init", "-q"), "git init failed"
    assert system("git", "-C", root, "config", "user.email", "test@example.com"), "git config email"
    assert system("git", "-C", root, "config", "user.name", "test"), "git config name"
  end
end
