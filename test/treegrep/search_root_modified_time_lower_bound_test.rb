# frozen_string_literal: true

require "minitest/autorun"
require_relative "../../lib/treegrep/search_root"

# REQ-TREEGREP_MODIFIED_TIME_LOWER_BOUND — optional modified mtime lower bound during traversal
class SearchRootModifiedTimeLowerBoundTest < Minitest::Test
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

  # [IMPL-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_LOWER_BOUND]
  # How: REQ example — old before 2026-01-01, new after; bound 2026-01-01 + time_field :modified → only new.txt.
  def test_after_time_modified_keeps_new_excludes_old_REQ_TREEGREP_MODIFIED_TIME_LOWER_BOUND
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
        after_time: bound,
        time_field: :modified
      ) do |p|
        paths << p if p.end_with?(".txt")
      end
      assert_equal 1, paths.size
      assert paths.first.end_with?("new.txt")
    end
  end

  # [IMPL-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_LOWER_BOUND]
  # How: REQ boundary — mtime exactly equal to lower bound is still yielded.
  def test_file_modified_exactly_at_lower_bound_is_included_REQ_TREEGREP_MODIFIED_TIME_LOWER_BOUND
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
        after_time: bound,
        time_field: :modified
      ) do |p|
        paths << p
      end
      assert_equal 1, paths.size
      assert paths.first.end_with?("edge.txt")
    end
  end

  # [IMPL-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_LOWER_BOUND]
  # How: after_time without time_field :modified does not filter (time_field not active for mtime).
  def test_after_time_without_modified_time_field_does_not_filter_REQ_TREEGREP_MODIFIED_TIME_LOWER_BOUND
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      old_path = File.join(tmpdir, "old.txt")
      File.write(old_path, "o")
      File.utime(Time.utc(2020, 1, 1), Time.utc(2020, 1, 1), old_path)
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(
        effective,
        after_time: Time.utc(2025, 1, 1),
        time_field: :access
      ) do |p|
        paths << p
      end
      assert_equal 1, paths.size
    end
  end

  # [IMPL-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_LOWER_BOUND]
  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  # How: Validated traverse forwards after_time and time_field.
  def test_traverse_after_validate_honors_modified_lower_bound_REQ_TREEGREP_MODIFIED_TIME_LOWER_BOUND
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      skip_path = File.join(tmpdir, "skip.txt")
      keep_path = File.join(tmpdir, "keep.txt")
      File.write(skip_path, "s")
      File.write(keep_path, "k")
      File.utime(Time.utc(2024, 1, 1), Time.utc(2024, 1, 1), skip_path)
      File.utime(Time.utc(2027, 1, 1), Time.utc(2027, 1, 1), keep_path)
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search_after_validating_queries(
        effective, ".txt", "",
        after_time: Time.utc(2026, 1, 1),
        time_field: :modified
      ) do |p|
        paths << p if p.end_with?(".txt")
      end
      assert_equal 1, paths.size
      assert paths.first.end_with?("keep.txt")
    end
  end
end
