# frozen_string_literal: true

require "minitest/autorun"

# S11 [PROC-AGENT_REQ_CHECKLIST] Phase H — impl-code-test-linkage § 4 (The E2E decision).
#
# This is not a browser/GUI harness. Phase H applies when behavior requires UI invocation; this
# repository has no bin/, no CLI wrapper, and no native menus or visual surfaces, so every Active
# treegrep IMPL stays testability integration (not e2e_only). Checklist H2 (e2e_only + e2e_only_reason)
# and H3 (E2E test + why composition is insufficient) apply only to e2e_only slices — see
# implementation-decisions.md (e2e_only_reason required when testability is e2e_only).
#
# Named platform constraint for “why not a separate E2E suite”: N/A — no window server, WKWebView,
# Electron shell, or OS file dialog exists in this codebase; public API is plain Ruby callable from
# Minitest (unit + composition already cover bindings per Phase G).
#
# [REQ-MODULE_VALIDATION] [PROC-TEST_STRATEGY]
# [REQ-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
# [REQ-TREEGREP_MISSING_SEARCH_ROOT] [REQ-TREEGREP_SEARCH_ROOT_DIRECTORY] [REQ-TREEGREP_FILENAME_TEXT_MATCH]
# [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT]
# [IMPL-TREEGREP_MISSING_SEARCH_ROOT] [IMPL-TREEGREP_SEARCH_ROOT_DIRECTORY] [IMPL-TREEGREP_FILENAME_TEXT_MATCH]
class S11PhaseHIntegrationBoundaryTest < Minitest::Test
  def test_active_treegrep_impl_yaml_phase_h_fields_REQ_MODULE_VALIDATION
    impl_dir = File.expand_path("../../tied/implementation-decisions", __dir__)
    tokens = %w[
      IMPL-TREEGREP_DEFAULT_SEARCH_ROOT
      IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT
      IMPL-TREEGREP_MISSING_SEARCH_ROOT
      IMPL-TREEGREP_SEARCH_ROOT_DIRECTORY
      IMPL-TREEGREP_FILENAME_TEXT_MATCH
    ]
    tokens.each do |token|
      path = File.join(impl_dir, "#{token}.yaml")
      assert File.file?(path), "expected IMPL detail at #{path}"
      body = File.read(path)
      assert_match(/^\s*testability:\s+integration\s*$/m, body,
                   "#{token}: testability must be integration (no e2e_only surface) for S11")
      assert_includes body, "S11 E2E boundary:",
                      "#{token}: essence_pseudocode must document S11 E2E boundary (Phase H)"
    end
  end
end
