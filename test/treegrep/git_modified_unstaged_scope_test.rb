# frozen_string_literal: true

require "open3"
require "minitest/autorun"
require_relative "../../lib/treegrep/search_root"

# REQ-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH — git_scope :modified_unstaged limits to WT vs index
class GitModifiedUnstagedScopeTest < Minitest::Test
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

  # [IMPL-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH]
  def test_modified_unstaged_scope_only_unstaged_tracked_changes_REQ_TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      init_repo!(tmpdir)
      File.write(File.join(tmpdir, "a.rb"), "v1\n")
      File.write(File.join(tmpdir, "b.rb"), "v1\n")
      File.write(File.join(tmpdir, "c.rb"), "v1\n")
      assert system("git", "-C", tmpdir, "add", "a.rb", "b.rb", "c.rb"), "git add tracked"
      assert system("git", "-C", tmpdir, "commit", "-m", "init", "--no-verify", "-q"), "git commit"

      File.write(File.join(tmpdir, "a.rb"), "v1\nunstaged-a\n")
      File.write(File.join(tmpdir, "b.rb"), "v1\nstaged-b\n")
      assert system("git", "-C", tmpdir, "add", "b.rb"), "git add b.rb only"

      File.write(File.join(tmpdir, "u.rb"), "untracked\n")

      effective = File.realpath(tmpdir)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(effective, git_scope: :modified_unstaged) do |p|
        paths << File.basename(p)
      end
      assert_equal ["a.rb"], paths.sort
    end
  end

  # [IMPL-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH]
  def test_modified_unstaged_scope_untracked_not_eligible_REQ_TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      init_repo!(tmpdir)
      File.write(File.join(tmpdir, "t.rb"), "v1\n")
      assert system("git", "-C", tmpdir, "add", "t.rb"), "git add"
      assert system("git", "-C", tmpdir, "commit", "-m", "init", "--no-verify", "-q"), "git commit"

      File.write(File.join(tmpdir, "only_untracked.rb"), "x\n")

      effective = File.realpath(tmpdir)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(effective, git_scope: :modified_unstaged) do |p|
        paths << File.basename(p)
      end
      assert_empty paths
    end
  end

  # [IMPL-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH]
  def test_modified_unstaged_scope_non_git_root_raises_REQ_TREEGREP_GIT_MODIFIED_UNSTAGED_SCOPE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      effective = File.realpath(tmpdir)
      err = assert_raises(Treegrep::SearchRoot::NotAGitRepositoryError) do
        Treegrep::SearchRoot.traverse_for_search(effective, git_scope: :modified_unstaged) { |_p| flunk "should not yield" }
      end
      assert_match(/not a git repository/i, err.message)
    end
  end
end
