# frozen_string_literal: true

require "minitest/autorun"
require_relative "../../lib/treegrep/search_root"

# test group: FUNCTION EFFECTIVE_SEARCH_ROOT — REQ-TREEGREP_DEFAULT_SEARCH_ROOT
class SearchRootEffectiveSearchRootDefaultBranchTest < Minitest::Test
  # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
  # Validates pseudo-code: when user_root_path is absent or "", EFFECTIVE_SEARCH_ROOT canonicalizes process_cwd
  # and returns absolute_directory_path (same as CANONICAL_DIRECTORY_PATH(process_cwd) on success).
  def test_effective_search_root_empty_string_uses_canonical_cwd_REQ_TREEGREP_DEFAULT_SEARCH_ROOT
    # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
    # How: Asserts FUNCTION EFFECTIVE_SEARCH_ROOT THEN-branch OUTPUT (RETURN cwd_result / CANONICAL_DIRECTORY_PATH).
    Dir.mktmpdir do |tmpdir|
      process_cwd = File.realpath(tmpdir)
      # OUTPUT: absolute_directory_path equal to realpath of cwd for existing directory (CONTRACT EFFECTIVE_SEARCH_ROOT).
      result = Treegrep::SearchRoot.effective_search_root("", process_cwd)
      assert_equal process_cwd, result
    end
  end
end
