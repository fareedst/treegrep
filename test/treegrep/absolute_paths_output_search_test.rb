# frozen_string_literal: true

require "json"
require "pathname"
require "yaml"
require "minitest/autorun"
require_relative "../../lib/treegrep/search_root"
require_relative "../../lib/treegrep/search_run"

# [IMPL-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH]
# [IMPL-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH]
# [IMPL-TREEGREP_YAML_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_YAML_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_YAML_OUTPUT_TEXT_MATCH]
# [IMPL-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [ARCH-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH]
class AbsolutePathsOutputSearchTest < Minitest::Test
  # [IMPL-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH]
  # [IMPL-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH]
  # How: COLLECT_FILENAME_ONLY_MATCH_RECORDS + FORMAT_JSON_SEARCH_OUTPUT — MATCH_PATH_FOR_OUTPUT when absolute_paths true ([REQ-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH]).
  def test_json_filename_match_path_absolute_when_flag_true_REQ_TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      src = File.join(tmpdir, "src")
      Dir.mkdir(src)
      app = File.join(src, "app.rb")
      File.write(app, "x\n")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      raw_default = Treegrep::SearchRun.format_json_search_output(
        effective, "app.rb", "",
        filename_match_options: { regex: false, smart_case: false },
        absolute_paths: false
      )
      inner = JSON.parse(raw_default)["matches"].first["path"]
      raw = Treegrep::SearchRun.format_json_search_output(
        effective, "app.rb", "",
        filename_match_options: { regex: false, smart_case: false },
        absolute_paths: true
      )
      m = JSON.parse(raw)["matches"].first
      assert Pathname.new(m["path"]).absolute?, "expected absolute path, got #{m['path'].inspect}"
      assert_equal Treegrep::SearchRun.match_path_for_output(inner, effective, true), m["path"]
    end
  end

  # [IMPL-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH]
  # [IMPL-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH]
  # [IMPL-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [ARCH-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH]
  # How: COLLECT_CONTENT_MATCH_HIT_RECORDS + FORMAT_JSON — path absolute; line_number and line unchanged vs default flag ([REQ-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_JSON_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH]).
  def test_json_content_match_line_fields_unchanged_with_absolute_paths_REQ_TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      f = File.join(tmpdir, "f.rb")
      File.write(f, "a\nneedle here\n")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      base = JSON.parse(
        Treegrep::SearchRun.format_json_search_output(
          effective, "", "needle",
          content_match_options: { regex: false, smart_case: false }
        )
      )["matches"].first
      abs = JSON.parse(
        Treegrep::SearchRun.format_json_search_output(
          effective, "", "needle",
          content_match_options: { regex: false, smart_case: false },
          absolute_paths: true
        )
      )["matches"].first
      assert_equal base["line_number"], abs["line_number"]
      assert_equal base["line"], abs["line"]
      assert_equal "content", abs["kind"]
      assert Pathname.new(abs["path"]).absolute?
    end
  end

  # [IMPL-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH]
  def test_validate_absolute_paths_true_false_nil_REQ_TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH
    assert_equal false, Treegrep::SearchRun.validate_absolute_paths!(nil)
    assert_equal false, Treegrep::SearchRun.validate_absolute_paths!(false)
    assert_equal true, Treegrep::SearchRun.validate_absolute_paths!(true)
  end

  # [IMPL-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH]
  def test_validate_absolute_paths_invalid_raises_REQ_TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH
    err = assert_raises(Treegrep::SearchRun::InvalidAbsolutePathsFlagError) do
      Treegrep::SearchRun.validate_absolute_paths!("yes")
    end
    assert_match(/absolute_paths/i, err.message)
  end

  # [IMPL-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH]
  # How: MATCH_PATH_FOR_OUTPUT OUTPUT — relative path string unchanged when absolute_paths false ([REQ-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH]).
  def test_match_path_for_output_returns_path_unchanged_when_absolute_paths_false_REQ_TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH
    assert_equal "foo/bar", Treegrep::SearchRun.match_path_for_output("foo/bar", "/tmp", false)
  end

  # [IMPL-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH]
  def test_match_path_for_output_expand_without_realpath_REQ_TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH
    root = "/tmp"
    assert_equal "/tmp/foo/bar", Treegrep::SearchRun.match_path_for_output("foo/bar", root, true)
    assert_equal "/etc/passwd", Treegrep::SearchRun.match_path_for_output("/etc/passwd", root, true)
  end

  # [IMPL-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH]
  # [IMPL-TREEGREP_YAML_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_YAML_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_YAML_OUTPUT_TEXT_MATCH]
  # How: FORMAT_YAML_SEARCH_OUTPUT uses SEARCH_MATCHES_FOR_STRUCTURED_OUTPUT — match path absolute when absolute_paths true ([REQ-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_YAML_OUTPUT_TEXT_MATCH]).
  def test_yaml_filename_match_path_absolute_when_absolute_paths_true_REQ_TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      src = File.join(tmpdir, "src")
      Dir.mkdir(src)
      app = File.join(src, "app.rb")
      File.write(app, "x\n")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      raw = Treegrep::SearchRun.format_yaml_search_output(
        effective, "app.rb", "",
        filename_match_options: { regex: false, smart_case: false },
        absolute_paths: true
      )
      doc = YAML.safe_load(raw)
      path = doc["matches"].first["path"]
      assert Pathname.new(path).absolute?, "expected absolute path in YAML, got #{path.inspect}"
    end
  end

  # [IMPL-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH] [ARCH-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH]
  # [IMPL-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH] [ARCH-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH]
  # How: COLLECT_FILENAME_ONLY_TEXT_LISTING_LINES — MATCH_PATH_FOR_OUTPUT per path; :absolute_paths stripped before SearchRoot ([REQ-TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_FILENAME_MATCH_TEXT_MATCH]).
  def test_collect_with_absolute_paths_does_not_forward_to_search_root_REQ_TREEGREP_ABSOLUTE_PATH_OUTPUT_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      File.write(File.join(tmpdir, "a.txt"), "x\n")
      effective = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      lines = Treegrep::SearchRun.collect_filename_only_text_listing_lines(
        effective, "txt", "",
        filename_match_options: { regex: false, smart_case: false },
        absolute_paths: true
      )
      assert_equal 1, lines.size
      assert Pathname.new(lines.first).absolute?
    end
  end
end
