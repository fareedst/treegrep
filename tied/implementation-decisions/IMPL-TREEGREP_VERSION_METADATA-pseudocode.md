# [IMPL-TREEGREP_VERSION_METADATA] [ARCH-TREEGREP_VERSION_METADATA] [REQ-TREEGREP_VERSION_METADATA]
# Summary: VERSION_LINE — treegrep {STRING} (build {BUILD_DATE}) for CLI ([REQ-TREEGREP_VERSION_METADATA]). [IMPL-TREEGREP_VERSION_METADATA]

FUNCTION VERSION_LINE() -> String:
  # How: contract precision for Layer B validation.
  Contract:
    INPUT: per block signature
    OUTPUT: per block signature
    PRE: preconditions satisfied by caller
    POST: observable result matches REQ
    EFFECTS: per implementation (pure computation or documented I/O)
    FAILURE_MODES: documented error paths when block may RAISE
    DATA_TRANSITION: input to output mapping when state or return value changes
    TERMINATION: normal completion via RETURN; RAISE paths documented under FAILURE_MODES
  # [IMPL-TREEGREP_VERSION_METADATA] [ARCH-TREEGREP_VERSION_METADATA] [REQ-TREEGREP_VERSION_METADATA] How: single string for --version, help, stderr header ([REQ-TREEGREP_VERSION_METADATA]).
  RETURN "treegrep " + STRING + " (build " + BUILD_DATE + ")"
END FUNCTION
