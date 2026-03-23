# frozen_string_literal: true

require "minitest/autorun"
require_relative "../../lib/treegrep/search_root"

# REQ-TREEGREP_CREATED_TIME_BOUNDS — filter by File.birthtime when time_field is :created
class SearchRootCreatedTimeBoundsTest < Minitest::Test
  # [IMPL-TREEGREP_CREATED_TIME_BOUNDS] [ARCH-TREEGREP_CREATED_TIME_BOUNDS] [REQ-TREEGREP_CREATED_TIME_BOUNDS]
  # How: REQ example 1 — with birthtime available, after_time filters by created time (here: old bound keeps new file).
  def test_created_after_time_keeps_recent_file_REQ_TREEGREP_CREATED_TIME_BOUNDS
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      path = File.join(tmpdir, "n.txt")
      File.write(path, "n")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(
        effective,
        after_time: Time.utc(2000, 1, 1),
        time_field: :created
      ) do |p|
        paths << p if p.end_with?(".txt")
      end
      assert_equal 1, paths.size
      assert paths.first.end_with?("n.txt")
    end
  end

  # [IMPL-TREEGREP_CREATED_TIME_BOUNDS] [ARCH-TREEGREP_CREATED_TIME_BOUNDS] [REQ-TREEGREP_CREATED_TIME_BOUNDS]
  # How: after_time after file birth → file excluded.
  def test_created_after_time_excludes_older_birth_REQ_TREEGREP_CREATED_TIME_BOUNDS
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      path = File.join(tmpdir, "n.txt")
      File.write(path, "n")
      birth = File.birthtime(path)
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(
        effective,
        after_time: birth + 3600,
        time_field: :created
      ) do |p|
        paths << p if p.end_with?(".txt")
      end
      assert_empty paths
    end
  end

  # [IMPL-TREEGREP_CREATED_TIME_BOUNDS] [ARCH-TREEGREP_CREATED_TIME_BOUNDS] [REQ-TREEGREP_CREATED_TIME_BOUNDS]
  # How: REQ boundary — birth exactly at lower bound is included.
  def test_created_exactly_at_after_time_included_REQ_TREEGREP_CREATED_TIME_BOUNDS
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      path = File.join(tmpdir, "edge.txt")
      File.write(path, "x")
      birth = File.birthtime(path)
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(
        effective,
        after_time: birth,
        time_field: :created
      ) do |p|
        paths << p
      end
      assert_equal 1, paths.size
    end
  end

  # [IMPL-TREEGREP_CREATED_TIME_BOUNDS] [ARCH-TREEGREP_CREATED_TIME_BOUNDS] [REQ-TREEGREP_CREATED_TIME_BOUNDS]
  # How: before_time at birth includes file (closed upper bound).
  def test_created_exactly_at_before_time_included_REQ_TREEGREP_CREATED_TIME_BOUNDS
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      path = File.join(tmpdir, "edge.txt")
      File.write(path, "x")
      birth = File.birthtime(path)
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(
        effective,
        before_time: birth,
        time_field: :created
      ) do |p|
        paths << p
      end
      assert_equal 1, paths.size
    end
  end

  # Test group: ensure_created_time_supported_if_needed! — probe File.write I/O
  # [IMPL-TREEGREP_CREATED_TIME_BOUNDS] [ARCH-TREEGREP_CREATED_TIME_BOUNDS] [REQ-TREEGREP_CREATED_TIME_BOUNDS]
  # How: ensure_created_time_supported_if_needed! — ON probe File.write failure PROPAGATE (not CreatedTimeUnavailableError).
  #      OUTPUT/effect: traverse aborts with the same system error; file callback must not run.
  def test_ensure_created_time_supported_if_needed_probe_file_write_enospc_propagates_REQ_TREEGREP_CREATED_TIME_BOUNDS
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      orig_write = File.method(:write)
      File.stub(:write, lambda { |path, *rest|
        raise Errno::ENOSPC, "No space left on device" if path.to_s.include?(".treegrep_created_probe.")

        orig_write.call(path, *rest)
      }) do
        err = assert_raises(Errno::ENOSPC) do
          Treegrep::SearchRoot.traverse_for_search(
            effective,
            after_time: Time.utc(2020, 1, 1),
            time_field: :created
          ) { |_p| flunk "traverse file callback must not run when probe write fails" }
        end
        assert_match(/No space left on device/i, err.message)
      end
    end
  end

  # Test group: ensure_created_time_supported_if_needed! — probe cleanup vs primary semantic error
  # [IMPL-TREEGREP_CREATED_TIME_BOUNDS] [ARCH-TREEGREP_CREATED_TIME_BOUNDS] [REQ-TREEGREP_CREATED_TIME_BOUNDS]
  # How: ensure_created_time_supported_if_needed! — after write/read raises (here CreatedTimeUnavailableError),
  #      probe cleanup unlink is best-effort (cleanup SystemCallError swallowed per IMPL); primary error must
  #      remain visible (REQ unavailable wording). OUTPUT/effect: CreatedTimeUnavailableError, not outer
  #      Errno::EACCES from cleanup; traverse file callback must not run.
  def test_ensure_created_time_supported_if_needed_probe_unlink_eacces_does_not_mask_created_unavailable_REQ_TREEGREP_CREATED_TIME_BOUNDS
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "x.txt"), "x")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      File.stub(:birthtime, ->(*) { raise NotImplementedError, "no birthtime" }) do
        File.stub(:unlink, ->(*) { raise Errno::EACCES, "unlink denied" }) do
          err = assert_raises(Treegrep::SearchRoot::CreatedTimeUnavailableError) do
            Treegrep::SearchRoot.traverse_for_search(
              effective,
              after_time: Time.utc(2020, 1, 1),
              time_field: :created
            ) { |_p| flunk "traverse file callback must not run when probe birthtime unsupported" }
          end
          assert_match(/created time is unavailable/i, err.message)
        end
      end
    end
  end

  # [IMPL-TREEGREP_CREATED_TIME_BOUNDS] [ARCH-TREEGREP_CREATED_TIME_BOUNDS] [REQ-TREEGREP_CREATED_TIME_BOUNDS]
  # How: REQ example 2 — birthtime unsupported → clear error before traverse.
  def test_created_time_unavailable_raises_REQ_TREEGREP_CREATED_TIME_BOUNDS
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "x.txt"), "x")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      File.stub :birthtime, ->(*) { raise NotImplementedError, "no birthtime" } do
        err = assert_raises(Treegrep::SearchRoot::CreatedTimeUnavailableError) do
          Treegrep::SearchRoot.traverse_for_search(
            effective,
            after_time: Time.utc(2020, 1, 1),
            time_field: :created
          ) { |_p| flunk "traverse should not run" }
        end
        assert_match(/created time is unavailable/i, err.message)
      end
    end
  end

  # [IMPL-TREEGREP_CREATED_TIME_BOUNDS] [ARCH-TREEGREP_CREATED_TIME_BOUNDS] [REQ-TREEGREP_CREATED_TIME_BOUNDS]
  # [IMPL-TREEGREP_MODIFIED_TIME_RANGE] [ARCH-TREEGREP_MODIFIED_TIME_RANGE] [REQ-TREEGREP_MODIFIED_TIME_RANGE]
  # How: Closed range with :created — invalid after > before.
  def test_created_invalid_range_raises_REQ_TREEGREP_CREATED_TIME_BOUNDS
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      assert_raises(Treegrep::SearchRoot::InvalidModifiedTimeRangeError) do
        Treegrep::SearchRoot.traverse_for_search(
          effective,
          after_time: Time.utc(2027, 1, 1),
          before_time: Time.utc(2026, 1, 1),
          time_field: :created
        ) { |_p| flunk "traverse should not run" }
      end
    end
  end

  # [IMPL-TREEGREP_CREATED_TIME_BOUNDS] [ARCH-TREEGREP_CREATED_TIME_BOUNDS] [REQ-TREEGREP_CREATED_TIME_BOUNDS]
  # [IMPL-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [ARCH-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH] [REQ-TREEGREP_NAME_OR_CONTENT_QUERY_TEXT_MATCH]
  def test_traverse_after_validate_created_after_time_REQ_TREEGREP_CREATED_TIME_BOUNDS
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      old_path = File.join(tmpdir, "old.txt")
      new_path = File.join(tmpdir, "new.txt")
      File.write(old_path, "o")
      sleep 0.05
      File.write(new_path, "n")
      b_old = File.birthtime(old_path)
      b_new = File.birthtime(new_path)
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search_after_validating_queries(
        effective, ".txt", "",
        after_time: b_old + (b_new - b_old) / 2,
        time_field: :created
      ) do |p|
        paths << p if p.end_with?(".txt")
      end
      assert_equal 1, paths.size
      assert paths.first.end_with?("new.txt")
    end
  end
end
