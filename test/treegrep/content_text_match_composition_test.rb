# frozen_string_literal: true

require "minitest/autorun"
require_relative "../../lib/treegrep/search_root"
require_relative "../../lib/treegrep/content_text_match"

# Composition: traversal + content literal match — REQ-TREEGREP_CONTENT_TEXT_MATCH
class ContentTextMatchCompositionTraverseTest < Minitest::Test
  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH]
  # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
  # How: Traverse files; active content query emits path + line_number + line per hit; files without hit omitted.
  def test_traverse_user_id_query_returns_hit_with_path_line_REQ_TREEGREP_CONTENT_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "cfg.txt"), "other\nuser_id=42\n")
      File.write(File.join(tmpdir, "empty.txt"), "nope\n")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      hits = []
      Treegrep::SearchRoot.traverse_for_search(effective) do |p|
        next unless Treegrep::ContentTextMatch.content_filter_active?("user_id")

        Treegrep::ContentTextMatch.matches_in_file(p, "user_id", case_sensitive: true).each do |h|
          hits << { path: p, line_number: h[:line_number], line: h[:line] }
        end
      end
      assert_equal 1, hits.size
      assert hits.first[:path].end_with?("cfg.txt")
      assert_equal 2, hits.first[:line_number]
      assert_equal "user_id=42", hits.first[:line]
    end
  end

  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH]
  # How: Empty content query — no content filtering; every traversed file path collected (no line scan for exclusion).
  def test_traverse_empty_content_query_collects_all_paths_REQ_TREEGREP_CONTENT_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "a.txt"), "user_id=1")
      File.write(File.join(tmpdir, "b.txt"), "none")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      paths = []
      Treegrep::SearchRoot.traverse_for_search(effective) do |p|
        paths << p unless Treegrep::ContentTextMatch.content_filter_active?("")
      end
      assert_equal 2, paths.size
    end
  end

  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_CASE_SENSITIVE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_CASE_SENSITIVE_TEXT_MATCH]
  # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
  # How: Traverse + case_sensitive content — token vs Token on line Token.
  def test_traverse_Token_line_token_query_no_hit_Token_query_hit_REQ_TREEGREP_CONTENT_CASE_SENSITIVE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "a.txt"), "Token\n")
      File.write(File.join(tmpdir, "b.txt"), "other\n")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      lower = []
      exact = []
      Treegrep::SearchRoot.traverse_for_search(effective) do |p|
        Treegrep::ContentTextMatch.matches_in_file(p, "token", case_sensitive: true).each do |h|
          lower << { path: p, **h }
        end
        Treegrep::ContentTextMatch.matches_in_file(p, "Token", case_sensitive: true).each do |h|
          exact << { path: p, **h }
        end
      end
      assert_empty lower
      assert_equal 1, exact.size
      assert exact.first[:path].end_with?("a.txt")
      assert_equal "Token", exact.first[:line]
    end
  end

  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_CASE_INSENSITIVE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_CASE_INSENSITIVE_TEXT_MATCH]
  # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
  # How: Traverse + case_insensitive — query token matches file line Token; emitted line preserves Token.
  def test_traverse_Token_line_insensitive_token_query_finds_original_line_REQ_TREEGREP_CONTENT_CASE_INSENSITIVE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "a.txt"), "Token\n")
      File.write(File.join(tmpdir, "b.txt"), "other\n")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      hits = []
      Treegrep::SearchRoot.traverse_for_search(effective) do |p|
        Treegrep::ContentTextMatch.matches_in_file(p, "token", case_sensitive: false).each do |h|
          hits << { path: p, **h }
        end
      end
      assert_equal 1, hits.size
      assert hits.first[:path].end_with?("a.txt")
      assert_equal "Token", hits.first[:line]
    end
  end

  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_SMART_CASE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_SMART_CASE_TEXT_MATCH]
  # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
  # How: Traverse + smart_case — token matches Token line; TOken does not.
  def test_traverse_Token_line_smart_token_vs_TOken_REQ_TREEGREP_CONTENT_SMART_CASE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "a.txt"), "Token\n")
      File.write(File.join(tmpdir, "b.txt"), "other\n")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      lower = []
      mixed = []
      Treegrep::SearchRoot.traverse_for_search(effective) do |p|
        Treegrep::ContentTextMatch.matches_in_file(p, "token", smart_case: true).each do |h|
          lower << { path: p, **h }
        end
        Treegrep::ContentTextMatch.matches_in_file(p, "TOken", smart_case: true).each do |h|
          mixed << { path: p, **h }
        end
      end
      assert_equal 1, lower.size
      assert lower.first[:path].end_with?("a.txt")
      assert_equal "Token", lower.first[:line]
      assert_empty mixed
    end
  end

  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH] [REQ-TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH]
  # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
  # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
  # How: TRAVERSE_FOR_SEARCH → callback passes max_content_file_bytes into MATCHES_IN_FILE; oversize file yields no hits; small file still scanned (REQ size >= limit skip).
  def test_traverse_skips_oversize_file_for_content_REQ_TREEGREP_CONTENT_MAX_FILE_SIZE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "small.txt"), "needle\n")
      File.write(File.join(tmpdir, "large.txt"), "#{'x' * 80}\nneedle\n")
      small_path = File.join(tmpdir, "small.txt")
      large_path = File.join(tmpdir, "large.txt")
      small_sz = File.size(small_path)
      large_sz = File.size(large_path)
      limit = 50
      assert_operator small_sz, :<, limit, "DEBUG: small fixture below cap"
      assert_operator large_sz, :>=, limit, "DEBUG: large fixture at/above cap"

      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      hits = []
      Treegrep::SearchRoot.traverse_for_search(effective) do |p|
        next unless Treegrep::ContentTextMatch.content_filter_active?("needle")

        Treegrep::ContentTextMatch.matches_in_file(
          p,
          "needle",
          case_sensitive: true,
          max_content_file_bytes: limit
        ).each do |h|
          hits << { path: p, line_number: h[:line_number], line: h[:line] }
        end
      end
      assert_equal 1, hits.size, "DEBUG: only small.txt should produce a hit when large is gated"
      assert hits.first[:path].end_with?("small.txt")
      assert_equal "needle", hits.first[:line].chomp
    end
  end
end
