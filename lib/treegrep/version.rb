# frozen_string_literal: true

module Treegrep
  # [IMPL-TREEGREP_VERSION_METADATA] [ARCH-TREEGREP_VERSION_METADATA] [REQ-TREEGREP_VERSION_METADATA]
  # Canonical semantic version and build label for --version, help footer, and stderr report header (same strings).
  module Version
    STRING = "0.1.0"
    # Dev / unreleased builds: placeholder when no release stamp is injected ([REQ-TREEGREP_VERSION_METADATA]).
    BUILD_DATE = "dev"

    module_function

    def version_line
      "treegrep #{STRING} (build #{BUILD_DATE})"
    end
  end
end
