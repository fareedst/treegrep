# frozen_string_literal: true

require "minitest/autorun"
require_relative "../../lib/treegrep/search_match"

# Composition: SearchMatch public singleton transport (content_hits_for_search_run_path) → CONTENT_PATH_PASSES_CONTENT_GATE
# (PROC-IMPL_CODE_TEST_SYNC Phase G — no UI; verifies binding vs PATH_MATCHES_SEARCH_RUN content-only branch).
class SearchMatchCompositionTest < Minitest::Test
  # --- COMPOSITION_CONTENT_HITS_AND_GATE (IMPL essence PROCEDURE) ---
  # [IMPL-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [ARCH-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH]
  # [IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH]
  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH] [REQ-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH]
  # How: Trigger content_hits_for_search_run_path → unit content_path_passes_content_gate? with same co/pb; effect must equal PATH_MATCHES_SEARCH_RUN when name query inactive ([IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH]).
  def test_composition_hits_then_gate_matches_path_matches_content_only_REQ_TREEGREP_NAME_CONTENT_AND_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      path = File.join(tmpdir, "f.txt")
      File.write(path, "needle line\n")
      cq = "needle"
      co = { regex: false, smart_case: false }
      pb = :fail_fast
      hits = Treegrep::SearchMatch.content_hits_for_search_run_path(path, cq, co, pb)
      composed = Treegrep::SearchMatch.content_path_passes_content_gate?(hits, co)
      full = Treegrep::SearchMatch.path_matches_search_run?(path, "", cq, content_match_options: co, permission_behavior: pb)
      assert_equal full, composed,
                     "COMPOSITION_CONTENT_HITS_AND_GATE must match PATH_MATCHES_SEARCH_RUN content-only branch ([IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH])"
    end
  end

  # [IMPL-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [ARCH-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH] [REQ-TREEGREP_TEXT_OUTPUT_CONTENT_MATCH_TEXT_MATCH]
  # [IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH] [IMPL-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [ARCH-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH] [REQ-TREEGREP_NAME_CONTENT_OR_TEXT_MATCH]
  # [IMPL-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_TEXT_MATCH] [REQ-TREEGREP_CONTENT_TEXT_MATCH] [ARCH-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH] [REQ-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH]
  # How: invert_match — same composition contract; gate flips empty vs non-empty hit lists ([REQ-TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH]).
  def test_composition_hits_then_gate_matches_path_matches_invert_REQ_TREEGREP_CONTENT_INVERT_MATCH_TEXT_MATCH
    Dir.mktmpdir do |tmpdir|
      path = File.join(tmpdir, "empty.txt")
      File.write(path, "no needle here\n")
      cq = "needle"
      co = { regex: false, smart_case: false, invert_match: true }
      pb = :fail_fast
      hits = Treegrep::SearchMatch.content_hits_for_search_run_path(path, cq, co, pb)
      composed = Treegrep::SearchMatch.content_path_passes_content_gate?(hits, co)
      full = Treegrep::SearchMatch.path_matches_search_run?(path, "", cq, content_match_options: co, permission_behavior: pb)
      assert_equal full, composed,
                     "COMPOSITION_CONTENT_HITS_AND_GATE invert path must match PATH_MATCHES_SEARCH_RUN ([IMPL-TREEGREP_NAME_CONTENT_AND_TEXT_MATCH])"
    end
  end
end
