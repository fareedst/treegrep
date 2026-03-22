# frozen_string_literal: true

require "minitest/autorun"
require_relative "../../lib/treegrep/search_root"
require_relative "../../lib/treegrep/content_text_match"
require_relative "../../lib/treegrep/filename_text_match"

# Composition: traversal + content literal match — REQ-TREEGREP_CONTENT_TEXT_MATCH
class ContentTextMatchCompositionTraverseTest < Minitest::Test
  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH]
  # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
  # How: REQ example 1 under traversal — text mode (regex: false); path + line_number + line per hit; no-hit files omitted.
  def test_traverse_user_id_query_returns_hit_with_path_line_REQ_TREEGREP_CONTENT_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "cfg.txt"), "other\nuser_id=42\n")
      File.write(File.join(tmpdir, "empty.txt"), "nope\n")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      hits = []
      Treegrep::SearchRoot.traverse_for_search(effective) do |p|
        next unless Treegrep::ContentTextMatch.content_filter_active?("user_id")

        Treegrep::ContentTextMatch.matches_in_file(p, "user_id", case_sensitive: true, regex: false, smart_case: false).each do |h|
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
  # How: REQ examples 1–2 under traversal — text mode (regex: false), smart_case false; token → no hits; Token → path + original line Token.
  def test_traverse_Token_line_token_query_no_hit_Token_query_hit_REQ_TREEGREP_CONTENT_CASE_SENSITIVE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "a.txt"), "Token\n")
      File.write(File.join(tmpdir, "b.txt"), "other\n")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      lower = []
      exact = []
      Treegrep::SearchRoot.traverse_for_search(effective) do |p|
        Treegrep::ContentTextMatch.matches_in_file(p, "token", case_sensitive: true, regex: false, smart_case: false).each do |h|
          lower << { path: p, **h }
        end
        Treegrep::ContentTextMatch.matches_in_file(p, "Token", case_sensitive: true, regex: false, smart_case: false).each do |h|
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
  # How: REQ example 1 + boundary under traversal — text mode (regex: false), insensitive; token hits Token line; :line keeps Token.
  def test_traverse_Token_line_insensitive_token_query_finds_original_line_REQ_TREEGREP_CONTENT_CASE_INSENSITIVE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "a.txt"), "Token\n")
      File.write(File.join(tmpdir, "b.txt"), "other\n")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      hits = []
      Treegrep::SearchRoot.traverse_for_search(effective) do |p|
        Treegrep::ContentTextMatch.matches_in_file(p, "token", case_sensitive: false, regex: false, smart_case: false).each do |h|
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
  # How: REQ examples 1–2 under traversal — text mode (regex: false), smart_case; token → hit with line Token; TOken → no hits.
  def test_traverse_Token_line_smart_token_vs_TOken_REQ_TREEGREP_CONTENT_SMART_CASE_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "a.txt"), "Token\n")
      File.write(File.join(tmpdir, "b.txt"), "other\n")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      lower = []
      mixed = []
      Treegrep::SearchRoot.traverse_for_search(effective) do |p|
        Treegrep::ContentTextMatch.matches_in_file(p, "token", smart_case: true, regex: false).each do |h|
          lower << { path: p, **h }
        end
        Treegrep::ContentTextMatch.matches_in_file(p, "TOken", smart_case: true, regex: false).each do |h|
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

  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_INVALID_REGEX_TEXT_MATCH] [REQ-TREEGREP_CONTENT_INVALID_REGEX_TEXT_MATCH]
  # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
  # How: REQ example 1 + boundary — query '(' in regex mode; first matches_in_file raises before hits; message states invalid regex.
  def test_traverse_invalid_content_regex_raises_empty_hits_REQ_TREEGREP_CONTENT_INVALID_REGEX_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "a.txt"), "hello\n")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      hits = []
      err = assert_raises(Treegrep::ContentTextMatch::InvalidContentRegexError) do
        Treegrep::SearchRoot.traverse_for_search(effective) do |p|
          next unless Treegrep::ContentTextMatch.content_filter_active?("(")

          Treegrep::ContentTextMatch.matches_in_file(p, "(", regex: true).each do |h|
            hits << { path: p, **h }
          end
        end
      end
      assert_match(/invalid content regex/i, err.message)
      assert_empty hits
    end
  end

  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_REGEX_TEXT_MATCH] [REQ-TREEGREP_CONTENT_REGEX_TEXT_MATCH]
  # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
  # How: REQ example 1 under traversal — path + line_number + line; cfg.txt hit; other.txt omitted.
  def test_traverse_content_regex_port_digit_finds_line_REQ_TREEGREP_CONTENT_REGEX_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "cfg.txt"), "host=localhost\nport=3000\n")
      File.write(File.join(tmpdir, "other.txt"), "nothing\n")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      pattern = "port=\\d+"
      re = Treegrep::ContentTextMatch.content_regexp!(pattern)
      hits = []
      Treegrep::SearchRoot.traverse_for_search(effective) do |p|
        next unless Treegrep::ContentTextMatch.content_filter_active?(pattern)

        Treegrep::ContentTextMatch.matches_in_file(p, pattern, regex: true, regexp: re).each do |h|
          hits << { path: p, line_number: h[:line_number], line: h[:line] }
        end
      end
      assert_equal 1, hits.size
      assert hits.first[:path].end_with?("cfg.txt")
      assert_equal 2, hits.first[:line_number]
      assert_equal "port=3000", hits.first[:line]
    end
  end

  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_REGEX_TEXT_MATCH] [REQ-TREEGREP_CONTENT_REGEX_TEXT_MATCH]
  # How: REQ boundary — valid regex matching no lines in any file under root → empty hits, traverse completes without error.
  def test_traverse_content_regex_matching_nothing_collects_empty_REQ_TREEGREP_CONTENT_REGEX_TEXT_MATCH
    pattern = "^nomatch$"
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "a.txt"), "hello\n")
      File.write(File.join(tmpdir, "b.txt"), "world\n")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      re = Treegrep::ContentTextMatch.content_regexp!(pattern)
      hits = []
      Treegrep::SearchRoot.traverse_for_search(effective) do |p|
        next unless Treegrep::ContentTextMatch.content_filter_active?(pattern)

        Treegrep::ContentTextMatch.matches_in_file(p, pattern, regex: true, regexp: re).each do |h|
          hits << { path: p, **h }
        end
      end
      assert_empty hits
    end
  end

  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH] [REQ-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH]
  # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
  # How: REQ example 1 under traversal — image.png binary (NUL) with needle-like text after; default policy → no content hit; readme.txt still hits.
  def test_traverse_skips_binary_body_hits_text_sibling_REQ_TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "readme.txt"), "needle\n")
      File.binwrite(File.join(tmpdir, "image.png"), "x\0needle\n")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      hits = []
      Treegrep::SearchRoot.traverse_for_search(effective) do |p|
        next unless Treegrep::ContentTextMatch.content_filter_active?("needle")

        Treegrep::ContentTextMatch.matches_in_file(p, "needle", case_sensitive: true, regex: false, smart_case: false).each do |h|
          hits << { path: p, **h }
        end
      end
      assert_equal 1, hits.size
      assert hits.first[:path].end_with?("readme.txt")
    end
  end

  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH] [REQ-TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH]
  # [IMPL-TREEGREP_FILENAME_TEXT_MATCH] [ARCH-TREEGREP_FILENAME_TEXT_MATCH] [REQ-TREEGREP_FILENAME_TEXT_MATCH]
  # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
  # How: REQ boundary — default binary skip applies only to content; file-name filter can still match image.png by basename substring.
  def test_traverse_binary_skipped_for_content_filename_still_matches_REQ_TREEGREP_CONTENT_DEFAULT_BINARY_SKIP_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.binwrite(File.join(tmpdir, "image.png"), "x\0needle\n")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      name_paths = []
      content_hits = []
      Treegrep::SearchRoot.traverse_for_search(effective) do |p|
        name_paths << p if Treegrep::FilenameTextMatch.keep_path?(p, "image", regex: false, smart_case: false)
        next unless Treegrep::ContentTextMatch.content_filter_active?("needle")

        Treegrep::ContentTextMatch.matches_in_file(p, "needle", regex: false, smart_case: false).each do |h|
          content_hits << { path: p, **h }
        end
      end
      assert_equal 1, name_paths.size
      assert name_paths.first.end_with?("image.png")
      assert_empty content_hits
    end
  end
end
