# frozen_string_literal: true

require "find"

module Treegrep
  module SearchRoot
    module_function

    # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
    # How: FUNCTION EFFECTIVE_SEARCH_ROOT — empty user_root_path uses CANONICAL_DIRECTORY_PATH(process_cwd); else explicit branch (TBD).
    def effective_search_root(user_root_path, process_cwd)
      if empty_user_root?(user_root_path)
        canonical_directory_path(process_cwd)
      else
        raise NotImplementedError,
              "EFFECTIVE_SEARCH_ROOT delegation to RESOLVE_EXPLICIT_SEARCH_ROOT — [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] next RED"
      end
    end

    # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
    # How: PROCEDURE ATTACH_SUMMARY_SEARCH_ROOT — SET run_summary.effective_search_root TO DISPLAY_PATH(effective_root).
    def attach_summary_search_root(run_summary, effective_root)
      run_summary["effective_search_root"] = display_path(effective_root)
    end

    # [IMPL-TREEGREP_EXPLICIT_SEARCH_ROOT] [ARCH-TREEGREP_EXPLICIT_SEARCH_ROOT] [REQ-TREEGREP_EXPLICIT_SEARCH_ROOT]
    # How: PROCEDURE TRAVERSE_FOR_SEARCH — enumerate files under effective_root (Find.find; files only).
    def traverse_for_search(effective_root, &match_callback)
      Find.find(effective_root.to_s) do |path|
        match_callback.call(path) if File.file?(path)
      end
    end

    # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
    # How: DATA CANONICAL_DIRECTORY_PATH(process_cwd) — File.realpath for existing directory (essence_pseudocode).
    def canonical_directory_path(path_string)
      File.realpath(path_string)
    end

    # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
    # How: DATA DISPLAY_PATH — stable summary string for absolute directory path.
    def display_path(absolute_directory_path)
      absolute_directory_path.to_s
    end

    # [IMPL-TREEGREP_DEFAULT_SEARCH_ROOT] [ARCH-TREEGREP_DEFAULT_SEARCH_ROOT] [REQ-TREEGREP_DEFAULT_SEARCH_ROOT]
    # How: Guard for pseudo-code IF user_root_path IS absent OR == "".
    def empty_user_root?(user_root_path)
      user_root_path.nil? || user_root_path.to_s.empty?
    end

    private_class_method :canonical_directory_path, :display_path, :empty_user_root?
  end
end
