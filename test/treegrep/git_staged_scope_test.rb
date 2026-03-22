# frozen_string_literal: true

require "open3"
require "minitest/autorun"
require_relative "../../lib/treegrep/search_root"

# REQ-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH — git_scope :staged limits to index vs HEAD changes
class GitStagedScopeTest < Minitest::Test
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

  # [IMPL-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH]
  def test_staged_scope_only_staged_files_REQ_TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      init_repo!(tmpdir)
      File.write(File.join(tmpdir, "a.rb"), "v1\n")
      File.write(File.join(tmpdir, "b.rb"), "v1\n")
      assert system("git", "-C", tmpdir, "add", "a.rb", "b.rb"), "git add"
      assert system("git", "-C", tmpdir, "commit", "-m", "init", "--no-verify", "-q"), "git commit"

      File.write(File.join(tmpdir, "a.rb"), "v1\nstaged-a\n")
      File.write(File.join(tmpdir, "b.rb"), "v1\nonly-wt-b\n")
      assert system("git", "-C", tmpdir, "add", "a.rb"), "git add a.rb only"

      effective = File.realpath(tmpdir)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(effective, git_scope: :staged) do |p|
        paths << File.basename(p)
      end
      assert_equal ["a.rb"], paths.sort
    end
  end

  # [IMPL-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH]
  # How: Boundary — staged plus additional unstaged edits still listed by git diff --cached --name-only.
  def test_staged_scope_eligible_when_also_has_unstaged_changes_REQ_TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      init_repo!(tmpdir)
      File.write(File.join(tmpdir, "a.rb"), "v1\n")
      assert system("git", "-C", tmpdir, "add", "a.rb"), "git add"
      assert system("git", "-C", tmpdir, "commit", "-m", "init", "--no-verify", "-q"), "git commit"

      File.write(File.join(tmpdir, "a.rb"), "v1\nv2\n")
      assert system("git", "-C", tmpdir, "add", "a.rb"), "stage v2"
      File.write(File.join(tmpdir, "a.rb"), "v1\nv2\nv3\n")

      effective = File.realpath(tmpdir)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(effective, git_scope: :staged) do |p|
        paths << File.basename(p)
      end
      assert_equal ["a.rb"], paths.sort
    end
  end

  # [IMPL-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH]
  def test_staged_scope_non_git_root_raises_REQ_TREEGREP_GIT_STAGED_SCOPE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      effective = File.realpath(tmpdir)
      err = assert_raises(Treegrep::SearchRoot::NotAGitRepositoryError) do
        Treegrep::SearchRoot.traverse_for_search(effective, git_scope: :staged) { |_p| flunk "should not yield" }
      end
      assert_match(/not a git repository/i, err.message)
    end
  end
end
