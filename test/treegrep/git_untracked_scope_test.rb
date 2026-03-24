# frozen_string_literal: true

require "open3"
require "minitest/autorun"
require_relative "../../lib/treegrep/search_root"

# REQ-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH — git_scope :untracked limits to non-ignored untracked files
class GitUntrackedScopeTest < Minitest::Test
  def setup
    @__warn_verbose = $VERBOSE
    $VERBOSE = nil
    skip "git not available" unless git_available?
  end

  def teardown
    $VERBOSE = @__warn_verbose if instance_variable_defined?(:@__warn_verbose)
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

  # [IMPL-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH]
  def test_untracked_scope_skips_tracked_files_REQ_TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      init_repo!(tmpdir)
      File.write(File.join(tmpdir, "tracked.rb"), "x")
      File.write(File.join(tmpdir, "scratch.txt"), "y")
      assert system("git", "-C", tmpdir, "add", "tracked.rb"), "git add tracked.rb"
      assert system("git", "-C", tmpdir, "commit", "-m", "init", "--no-verify", "-q"), "git commit"

      effective = File.realpath(tmpdir)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(effective, git_scope: :untracked) do |p|
        paths << File.basename(p)
      end
      assert_equal ["scratch.txt"], paths.sort
    end
  end

  # [IMPL-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH]
  def test_untracked_scope_non_git_root_raises_REQ_TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      effective = File.realpath(tmpdir)
      err = assert_raises(Treegrep::SearchRoot::NotAGitRepositoryError) do
        Treegrep::SearchRoot.traverse_for_search(effective, git_scope: :untracked) { |_p| flunk "should not yield" }
      end
      assert_match(/not a git repository/i, err.message)
    end
  end

  # [IMPL-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH]
  # How: GIT_UNTRACKED_RELATIVE_PATHS_SET / GIT_REPOSITORY_TOPLEVEL — every `git` Open3.capture3 during :untracked
  #      traversal uses SearchRoot GIT_OPEN3_ENV (CONTROL: non-interactive subprocess; hub + fragment [IMPL-TREEGREP_GIT_TRACKED_SCOPE_TEXT_MATCH] [IMPL-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH]).
  def test_GIT_UNTRACKED_RELATIVE_PATHS_SET_git_uses_noninteractive_env_REQ_TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      init_repo!(tmpdir)
      File.write(File.join(tmpdir, "tracked.rb"), "x")
      assert system("git", "-C", tmpdir, "add", "tracked.rb"), "git add tracked.rb"
      assert system("git", "-C", tmpdir, "commit", "-m", "init", "--no-verify", "-q"), "git commit"
      File.write(File.join(tmpdir, "scratch.txt"), "y")

      effective = File.realpath(tmpdir)
      git_calls = []
      orig = Open3.method(:capture3)
      Open3.singleton_class.send(:define_method, :capture3) do |*args|
        env, cmd = args.first.is_a?(Hash) ? [args.first, args.drop(1)] : [{}, args]
        git_calls << [env, cmd] if cmd[0] == "git"
        orig.call(*args)
      end
      begin
        paths = []
        Treegrep::SearchRoot.traverse_for_search(effective, git_scope: :untracked) do |p|
          paths << File.basename(p)
        end
        assert_equal ["scratch.txt"], paths.sort
      ensure
        Open3.singleton_class.send(:define_method, :capture3, orig)
      end

      bad = git_calls.reject do |env, _cmd|
        env.key?("GIT_TERMINAL_PROMPT") && env["GIT_TERMINAL_PROMPT"] == "0"
      end
      assert_empty bad,
                   "expected GIT_TERMINAL_PROMPT=>0 on all git Open3.capture3 calls during :untracked traverse; " \
                   "missing on: #{bad.map { |e, c| [e, c[0..6]] }.inspect}"
    end
  end

  # [IMPL-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [ARCH-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH] [REQ-TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH]
  # How: --exclude-standard omits paths ignored by .gitignore (boundary: ignored not eligible).
  def test_untracked_scope_excludes_gitignored_files_REQ_TREEGREP_GIT_UNTRACKED_SCOPE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      init_repo!(tmpdir)
      File.write(File.join(tmpdir, ".gitignore"), "ignored.txt\n")
      File.write(File.join(tmpdir, "visible.txt"), "v")
      File.write(File.join(tmpdir, "ignored.txt"), "i")

      effective = File.realpath(tmpdir)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(effective, git_scope: :untracked) do |p|
        paths << File.basename(p)
      end
      assert_equal ["visible.txt"], paths.sort
    end
  end
end
