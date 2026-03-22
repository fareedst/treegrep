# frozen_string_literal: true

require "open3"
require "minitest/autorun"
require_relative "../../lib/treegrep/search_root"

# REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH — git_scope :tracked limits candidates to git ls-files; non-repo raises
class GitTrackedScopeTest < Minitest::Test
  def setup
    skip "git not available" unless git_available?
  end

  def git_available?
    _o, _e, st = Open3.capture3("git", "--version")
    st.success?
  end

  def init_repo!(root)
    assert system({ "GIT_TERMINAL_PROMPT" => "0" }, "git", "-C", root, "init", "-q"), "git init failed"
    assert system("git", "-C", root, "config", "user.email", "test@example.com"), "git config email"
    assert system("git", "-C", root, "config", "user.name", "test"), "git config name"
  end

  # [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]
  def test_tracked_scope_skips_untracked_files_REQ_TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      init_repo!(tmpdir)
      File.write(File.join(tmpdir, "tracked.rb"), "x")
      File.write(File.join(tmpdir, "scratch.txt"), "y")
      assert system("git", "-C", tmpdir, "add", "tracked.rb"), "git add tracked.rb"
      assert system("git", "-C", tmpdir, "commit", "-m", "init", "--no-verify", "-q"), "git commit"

      effective = File.realpath(tmpdir)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(effective, git_scope: :tracked) do |p|
        paths << File.basename(p)
      end
      assert_equal ["tracked.rb"], paths.sort
    end
  end

  # [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]
  def test_tracked_scope_non_git_root_raises_REQ_TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      effective = File.realpath(tmpdir)
      err = assert_raises(Treegrep::SearchRoot::NotAGitRepositoryError) do
        Treegrep::SearchRoot.traverse_for_search(effective, git_scope: :tracked) { |_p| flunk "should not yield" }
      end
      assert_match(/not a git repository/i, err.message)
    end
  end

  # [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]
  # [IMPL-TREEGREP_INCLUDE_FILE_EXTENSIONS] [ARCH-TREEGREP_INCLUDE_FILE_EXTENSIONS] [REQ-TREEGREP_INCLUDE_FILE_EXTENSIONS]
  def test_tracked_scope_composes_with_include_extensions_REQ_TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      init_repo!(tmpdir)
      File.write(File.join(tmpdir, "tracked.rb"), "x")
      File.write(File.join(tmpdir, "tracked.txt"), "y")
      assert system("git", "-C", tmpdir, "add", "tracked.rb", "tracked.txt"), "git add"
      assert system("git", "-C", tmpdir, "commit", "-m", "init", "--no-verify", "-q"), "git commit"

      effective = File.realpath(tmpdir)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(
        effective,
        git_scope: :tracked,
        include_extensions: [".rb"]
      ) do |p|
        paths << File.basename(p)
      end
      assert_equal ["tracked.rb"], paths.sort
    end
  end
end
