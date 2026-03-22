# frozen_string_literal: true

require "minitest/autorun"
require_relative "../../lib/treegrep/search_root"

# REQ-TREEGREP_MODIFIED_TIME_UPPER_BOUND — optional modified mtime upper bound during traversal
class SearchRootModifiedTimeUpperBoundTest < Minitest::Test
  def setup
    @__tz_was = ENV.fetch("TZ", nil)
    ENV["TZ"] = "UTC"
  end

  def teardown
    if @__tz_was
      ENV["TZ"] = @__tz_was
    else
      ENV.delete("TZ")
    end
  end

  # [IMPL-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_UPPER_BOUND]
  # How: REQ example — old before 2026-01-01, new after; before_time 2026-01-01 + time_field :modified → only old.txt.
  def test_before_time_modified_keeps_old_excludes_new_REQ_TREEGREP_MODIFIED_TIME_UPPER_BOUND
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      old_path = File.join(tmpdir, "old.txt")
      new_path = File.join(tmpdir, "new.txt")
      File.write(old_path, "o")
      File.write(new_path, "n")
      t_before = Time.utc(2025, 6, 15, 0, 0, 0)
      t_after = Time.utc(2026, 6, 1, 0, 0, 0)
      File.utime(t_before, t_before, old_path)
      File.utime(t_after, t_after, new_path)
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      bound = Date.new(2026, 1, 1)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(
        effective,
        before_time: bound,
        time_field: :modified
      ) do |p|
        paths << p if p.end_with?(".txt")
      end
      assert_equal 1, paths.size
      assert paths.first.end_with?("old.txt")
    end
  end

  # [IMPL-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_UPPER_BOUND]
  # How: REQ boundary — mtime exactly equal to upper bound is still yielded.
  def test_file_modified_exactly_at_upper_bound_is_included_REQ_TREEGREP_MODIFIED_TIME_UPPER_BOUND
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      path = File.join(tmpdir, "edge.txt")
      File.write(path, "x")
      bound = Time.utc(2026, 3, 1, 8, 30, 0)
      File.utime(bound, bound, path)
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(
        effective,
        before_time: bound,
        time_field: :modified
      ) do |p|
        paths << p
      end
      assert_equal 1, paths.size
      assert paths.first.end_with?("edge.txt")
    end
  end

  # [IMPL-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_UPPER_BOUND]
  # How: before_time without time_field :modified does not filter.
  def test_before_time_without_modified_time_field_does_not_filter_REQ_TREEGREP_MODIFIED_TIME_UPPER_BOUND
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      new_path = File.join(tmpdir, "new.txt")
      File.write(new_path, "n")
      File.utime(Time.utc(2030, 1, 1), Time.utc(2030, 1, 1), new_path)
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(
        effective,
        before_time: Time.utc(2025, 1, 1),
        time_field: :access
      ) do |p|
        paths << p
      end
      assert_equal 1, paths.size
    end
  end

  # [IMPL-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_UPPER_BOUND]
  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  # How: Validated traverse forwards before_time and time_field.
  def test_traverse_after_validate_honors_modified_upper_bound_REQ_TREEGREP_MODIFIED_TIME_UPPER_BOUND
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      keep_path = File.join(tmpdir, "keep.txt")
      skip_path = File.join(tmpdir, "skip.txt")
      File.write(keep_path, "k")
      File.write(skip_path, "s")
      File.utime(Time.utc(2024, 1, 1), Time.utc(2024, 1, 1), keep_path)
      File.utime(Time.utc(2027, 1, 1), Time.utc(2027, 1, 1), skip_path)
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search_after_validating_queries(
        effective, ".txt", "",
        before_time: Time.utc(2026, 1, 1),
        time_field: :modified
      ) do |p|
        paths << p if p.end_with?(".txt")
      end
      assert_equal 1, paths.size
      assert paths.first.end_with?("keep.txt")
    end
  end

  # [IMPL-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_LOWER_BOUND]
  # [IMPL-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_UPPER_BOUND]
  # How: Both bounds with time_field :modified — file must satisfy mtime window.
  def test_after_and_before_modified_window_REQ_TREEGREP_MODIFIED_TIME_UPPER_BOUND
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      low_path = File.join(tmpdir, "low.txt")
      mid_path = File.join(tmpdir, "mid.txt")
      high_path = File.join(tmpdir, "high.txt")
      [low_path, mid_path, high_path].each { |p| File.write(p, "x") }
      File.utime(Time.utc(2025, 1, 1), Time.utc(2025, 1, 1), low_path)
      File.utime(Time.utc(2026, 6, 1), Time.utc(2026, 6, 1), mid_path)
      File.utime(Time.utc(2028, 1, 1), Time.utc(2028, 1, 1), high_path)
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(
        effective,
        after_time: Time.utc(2026, 1, 1),
        before_time: Time.utc(2027, 1, 1),
        time_field: :modified
      ) do |p|
        paths << p if p.end_with?(".txt")
      end
      assert_equal 1, paths.size
      assert paths.first.end_with?("mid.txt")
    end
  end
end
