# frozen_string_literal: true

require "minitest/autorun"
require_relative "../../lib/treegrep/search_root"

# REQ-TREEGREP_DATE_ONLY_TIME_BOUND — Date and date-string bounds use local calendar-day semantics
class SearchRootDateOnlyTimeBoundTest < Minitest::Test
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

  # [IMPL-TREEGREP_DATE_ONLY_TIME_BOUND] [ARCH-TREEGREP_DATE_ONLY_TIME_BOUND] [REQ-TREEGREP_DATE_ONLY_TIME_BOUND]
  # [IMPL-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_LOWER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_LOWER_BOUND]
  # How: REQ example 1 — after date 2026-01-01 keeps a.txt Jan 1 08:00, drops b.txt Dec 31 23:00.
  def test_after_date_string_example_one_REQ_TREEGREP_DATE_ONLY_TIME_BOUND
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      a_path = File.join(tmpdir, "a.txt")
      b_path = File.join(tmpdir, "b.txt")
      File.write(a_path, "a")
      File.write(b_path, "b")
      File.utime(Time.utc(2026, 1, 1, 8, 0, 0), Time.utc(2026, 1, 1, 8, 0, 0), a_path)
      File.utime(Time.utc(2025, 12, 31, 23, 0, 0), Time.utc(2025, 12, 31, 23, 0, 0), b_path)
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(
        effective,
        after_time: "2026-01-01",
        time_field: :modified
      ) do |p|
        paths << p if p.end_with?(".txt")
      end
      assert_equal 1, paths.size
      assert paths.first.end_with?("a.txt")
    end
  end

  # [IMPL-TREEGREP_DATE_ONLY_TIME_BOUND] [ARCH-TREEGREP_DATE_ONLY_TIME_BOUND] [REQ-TREEGREP_DATE_ONLY_TIME_BOUND]
  # [IMPL-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [ARCH-TREEGREP_MODIFIED_TIME_UPPER_BOUND] [REQ-TREEGREP_MODIFIED_TIME_UPPER_BOUND]
  # How: REQ example 2 — before date 2026-01-01 keeps a.txt Jan 1 20:00, drops b.txt Jan 2 00:00.
  def test_before_date_string_example_two_REQ_TREEGREP_DATE_ONLY_TIME_BOUND
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      a_path = File.join(tmpdir, "a.txt")
      b_path = File.join(tmpdir, "b.txt")
      File.write(a_path, "a")
      File.write(b_path, "b")
      File.utime(Time.utc(2026, 1, 1, 20, 0, 0), Time.utc(2026, 1, 1, 20, 0, 0), a_path)
      File.utime(Time.utc(2026, 1, 2, 0, 0, 0), Time.utc(2026, 1, 2, 0, 0, 0), b_path)
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(
        effective,
        before_time: "2026-01-01",
        time_field: :modified
      ) do |p|
        paths << p if p.end_with?(".txt")
      end
      assert_equal 1, paths.size
      assert paths.first.end_with?("a.txt")
    end
  end

  # [IMPL-TREEGREP_DATE_ONLY_TIME_BOUND] [ARCH-TREEGREP_DATE_ONLY_TIME_BOUND] [REQ-TREEGREP_DATE_ONLY_TIME_BOUND]
  # How: Date object uses same local start/end as string.
  def test_after_date_object_matches_string_semantics_REQ_TREEGREP_DATE_ONLY_TIME_BOUND
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      path = File.join(tmpdir, "a.txt")
      File.write(path, "a")
      File.utime(Time.utc(2026, 1, 1, 8, 0, 0), Time.utc(2026, 1, 1, 8, 0, 0), path)
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      with_date = []
      Treegrep::SearchRoot.traverse_for_search(
        effective,
        after_time: Date.new(2026, 1, 1),
        time_field: :modified
      ) do |p|
        with_date << p if p.end_with?(".txt")
      end
      with_string = []
      Treegrep::SearchRoot.traverse_for_search(
        effective,
        after_time: "2026-01-01",
        time_field: :modified
      ) do |p|
        with_string << p if p.end_with?(".txt")
      end
      assert_equal with_string.sort, with_date.sort
    end
  end

  # [IMPL-TREEGREP_DATE_ONLY_TIME_BOUND] [ARCH-TREEGREP_DATE_ONLY_TIME_BOUND] [REQ-TREEGREP_DATE_ONLY_TIME_BOUND]
  # How: Invalid date string → InvalidTimeBoundError before Find.
  def test_invalid_date_string_raises_invalid_time_bound_REQ_TREEGREP_DATE_ONLY_TIME_BOUND
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "x.txt"), "x")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      err = assert_raises(Treegrep::SearchRoot::InvalidTimeBoundError) do
        Treegrep::SearchRoot.traverse_for_search(
          effective,
          after_time: "2026-13-40",
          time_field: :modified
        ) { |_p| flunk "traverse should not run" }
      end
      assert_match(/invalid time bound/i, err.message)
    end
  end
end
