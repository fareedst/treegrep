# TIED, LEAP, and CITDP: traceability across layers

This document is for **expert programmers** who want to understand how **TIED** (token-linked requirements, architecture, and implementation records), **LEAP** (Logic Elevation And Propagation), and **CITDP** (change-impact analysis) work together in the treegrep repository—and **how the linkages enforce coherent changes** instead of letting docs, tests, and code drift apart.

For day-to-day CLI and API use, see the [README](../README.md) and [API reference](api.md).

---

## What each piece is

### TIED

**TIED** is the project’s structured knowledge base: semantic tokens (`REQ-*`, `ARCH-*`, `IMPL-*`, `PROC-*`) stored as **YAML indexes** plus **detail files**, with cross-references in both directions.

- **Requirements (`REQ-*`)** — *what* must hold and *why* (acceptance language, satisfaction criteria, validation criteria).
- **Architecture decisions (`ARCH-*`)** — *how* the system is shaped (constraints, alternatives rejected, approach).
- **Implementation decisions (`IMPL-*`)** — *how* the code realizes that architecture, including **`essence_pseudocode`**: executable-grade pseudo-code with **mandatory block comments** naming which REQ/ARCH/IMPL each block satisfies ([`PROC-IMPL_PSEUDOCODE_TOKENS`](../tied/processes.md)).

The **canonical token registry** is [`tied/semantic-tokens.yaml`](../tied/semantic-tokens.yaml) (methodology + project tokens; **~3,905 lines** in this checkout). Project-specific treegrep behavior lives under [`tied/requirements/`](../tied/requirements/), [`tied/architecture-decisions/`](../tied/architecture-decisions/), and [`tied/implementation-decisions/`](../tied/implementation-decisions/). **Methodology** under `tied/methodology/` is **read-only** in the client workflow ([`PROC-TIED_METHODOLOGY_READONLY`](../ai-principles.md)).

### LEAP (Logic Elevation And Propagation)

Defined in [`tied/processes.md`](../tied/processes.md) as **[`PROC-LEAP`]**:

1. **Bottom-up:** When **code or tests** diverge from **IMPL pseudo-code** during TDD/E2E, you update the written record in order **IMPL → ARCH → REQ** in the **same work item**, so intent stays authoritative.
2. **Bidirectional:** Work may **start** at any layer; to be **complete**, changes must **propagate up and down** the stack. Code is only “done” when tests pass **and** requirements are met **and** the stack is traceable.
3. **Cognitive model:** IMPL pseudo-code is the **logical representation** of the solution; source code **implements** that record—not the other way around.

```mermaid
flowchart TD
  REQ["REQ_star\nWhat and why"]
  ARCH["ARCH_star\nStructural how"]
  IMPL["IMPL_star\nCode how plus\nessence_pseudocode"]
  Tests["Tests\ntoken named"]
  Code["Code\ntoken comments"]
  REQ --> ARCH
  ARCH --> IMPL
  IMPL --> Tests
  IMPL --> Code
  Tests -.->|"LEAP bottom_up"| IMPL
  IMPL -.->|"scope change"| ARCH
  ARCH -.->|"scope change"| REQ
```

### CITDP

**CITDP** (Current / Intended / Transition / Delta / Proof) is the **change vocabulary** used when analyzing impact: what is true today, what should be true, what moves between them, and **what evidence** (tests, validation) proves the transition.

**Storage (treegrep project, 2026-08-27):**

| Path | Role |
|---|---|
| [`tied/citdp/`](./../tied/citdp/) | **Canonical** — new behavior-changing CITDP records (`CITDP-{id}.yaml`); see [`tied/docs/citdp-policy.md`](../tied/docs/citdp-policy.md) |
| [`docs/citdp/`](./citdp/) | **Legacy archive** — 33 read-only pre-migration records (older schema); audit history only |

The step-by-step procedure that weaves CITDP with TDD, LEAP, and validation is **[`PROC-AGENT_REQ_CHECKLIST`](../tied/docs/agent-req-implementation-checklist.md)** (steps **S01–S16**), including sub-procedures **SUB-LEAP-MICRO** (during TDD when pseudo-code is wrong) and **SUB-YAML** (edit + `lint_yaml` loop).

```mermaid
flowchart LR
  C[Current_state] --> I[Intended_state]
  I --> T[Transition_plan]
  T --> D[Delta_in_REQs_ARCH_IMPL]
  D --> P[Proof_tests_and_validation]
  P --> C
```

---

## Quantified traceability (this repository)

Counts are from a typical checkout and **scale with the project**; they illustrate **surface area**, not a magic threshold.

| Artifact | Count | Role |
| --- | ---: | --- |
| Project requirement detail files (`REQ-TREEGREP_*`) | **76** | One YAML per functional REQ; `traceability` lists ARCH, IMPL, tests |
| Architecture decision detail files (`ARCH-TREEGREP_*`) | **76** | Mirrors REQ coverage for treegrep-scoped decisions |
| Implementation decision detail files (`IMPL-TREEGREP_*`) | **56** | Some IMPLs cover multiple REQs; cross-refs stitch the graph |
| `tied/semantic-tokens.yaml` lines | **~3,905** | Registry + cross-references for REQ/ARCH/IMPL/PROC |
| Minitest files `test/treegrep/*_test.rb` | **67** | Unit + composition; names often embed `REQ_TREEGREP_*` |
| CITDP YAML — canonical (`tied/citdp/`) | **1+** | New behavior-changing change records |
| CITDP YAML — legacy archive (`docs/citdp/`) | **33** | Pre-migration audit history (read-only) |

**Implication:** a single behavioral change rarely touches “one comment”—it typically touches **REQ detail**, **ARCH detail**, **IMPL detail** (especially `essence_pseudocode`), **tests**, **code comments**, and sometimes **CITDP** + **README/API docs** (per checklist **S14**). The **density of links** is what makes **silent drift** expensive: validators and reviewers expect tokens to still resolve.

### What a one-REQ change tends to touch

| Layer | Typical edits |
| --- | --- |
| `tied/requirements.yaml` + `tied/requirements/REQ-*.yaml` | Wording, criteria, traceability lists |
| `tied/architecture-decisions.yaml` + `tied/architecture-decisions/ARCH-*.yaml` | Constraints, approach, links to IMPL |
| `tied/implementation-decisions.yaml` + `tied/implementation-decisions/IMPL-*.yaml` | `essence_pseudocode` blocks + `code_locations` |
| `tied/semantic-tokens.yaml` | New or renamed tokens |
| `test/treegrep/*_test.rb` | RED/GREEN tests; names reference REQ |
| `lib/treegrep/*.rb` | Implementation; comments reference REQ/ARCH/IMPL |
| `docs/api.md` / [README](../README.md) | User-facing contracts when behavior is user-visible |
| `tied/citdp/*.yaml` | Encouraged for new non-trivial behavior-changing work |
| `docs/citdp/*.yaml` | Legacy archive only — do not add new records |

---

## Concrete walkthrough: `REQ-TREEGREP_CLI`

This shows **one vertical slice** through the stack.

1. **Requirement** — [`tied/requirements/REQ-TREEGREP_CLI.yaml`](../tied/requirements/REQ-TREEGREP_CLI.yaml)  
   - Describes the CLI contract (OptionParser, exit codes, help, mapping to SearchRoot/SearchRun).  
   - `traceability.architecture` → **`ARCH-TREEGREP_CLI`**  
   - `traceability.implementation` → **`IMPL-TREEGREP_CLI`**  
   - `traceability.tests` → methods in `cli_test.rb`, `usage_help_bin_composition_test.rb`, etc.

2. **Architecture** — [`tied/architecture-decisions/ARCH-TREEGREP_CLI.yaml`](../tied/architecture-decisions/ARCH-TREEGREP_CLI.yaml)  
   - Stdlib-only constraints, integration with existing modules.

3. **Implementation** — [`tied/implementation-decisions/IMPL-TREEGREP_CLI.yaml`](../tied/implementation-decisions/IMPL-TREEGREP_CLI.yaml)  
   - `public_api`: `Treegrep::CLI.run`, `Treegrep::CLI.help_text`, `bin/treegrep`  
   - `code_locations`: `lib/treegrep/cli.rb`, `cli_help.rb`, `byte_size_parse.rb`, `bin/treegrep`  
   - **`essence_pseudocode`**: blocks such as `APPLY_DEFAULT_MAX_CONTENT_FILE_BYTES!`, `BUILD_CONTENT_MATCH_OPTIONS`, `CLI_RUN`, each prefixed with comments naming **`[IMPL-TREEGREP_CLI] [ARCH-TREEGREP_CLI] [REQ-TREEGREP_CLI]`** and related tokens—this is the **main anti-drift anchor** between prose REQ and Ruby.

4. **Tests** — e.g. `test/treegrep/cli_test.rb` with names like `test_json_format_REQ_TREEGREP_CLI`.

5. **Code** — `lib/treegrep/cli.rb` implements the orchestration described in the IMPL; help text is assembled per **`REQ-TREEGREP_DECORATED_HELP_DISPLAY`** / **`REQ-TREEGREP_CONCISE_USAGE_HELP_TEXT_MATCH`** as linked from the same IMPL.

If you change CLI behavior **only** in Ruby without updating IMPL pseudo-code, you have broken **LEAP**: the next honest sync requires **elevating** the new logic into IMPL (and possibly ARCH/REQ if the contract changed).

---

## How linkages enforce coherent future changes

| Mechanism | What it prevents |
| --- | --- |
| **REQ ↔ ARCH ↔ IMPL cross-refs** | “Mystery requirements” with no owning design or pseudo-code |
| **IMPL `essence_pseudocode` + per-block token comments** | Untraceable implementation steps; tests aligned to the wrong behavior |
| **Test names / comments referencing `REQ_*`** | Passing tests that nobody can map to a requirement |
| **Code comments referencing `REQ_*` / `ARCH_*` / `IMPL_*`** | Orphaned implementation with no spec trail |
| **`tied_validate_consistency` / `validate_tokens.sh`** | Broken indexes, missing detail files, dangling token references |
| **`lint_yaml` on TIED edits** | Corrupt or un-mergeable YAML that would desync automation |
| **`tied/citdp/`** + legacy **`docs/citdp/`** | Lost rationale for *why* a change was safe—harder onboarding and regression analysis |
| **[`PROC-AGENT_REQ_CHECKLIST`](../tied/docs/agent-req-implementation-checklist.md) S01–S16** | Skipping RED tests, composition tests, or doc sync after a REQ change |

LEAP’s **reverse propagation** (**IMPL → ARCH → REQ**) is the **pressure relief valve**: when reality (tests/code) discovers a better or different behavior, **the database of intent is updated first**, so the next reader—human or agent—does not inherit two conflicting truths.

---

## Comparison to “comments and a README”

| Approach | Failure mode |
| --- | --- |
| README-only | API docs diverge from behavior; no single REQ to test against |
| Ad hoc comments | No graph of dependencies; refactors drop “why” |
| Issue-tracker tickets | Tickets close; knowledge leaves the repo |
| **TIED + LEAP + tests** | Behavior is **named**, **linked**, **tested**, and **validated**; intentional contract changes require touching the same token chain |

---

## Further reading (in-repo)

- [`tied/processes.md`](../tied/processes.md) — LEAP, dev cycle, token audit, YAML edit loop  
- [`tied/docs/agent-req-implementation-checklist.md`](../tied/docs/agent-req-implementation-checklist.md) — full S01–S16 procedure  
- [`tied/docs/pseudocode-writing-and-validation.md`](../tied/docs/pseudocode-writing-and-validation.md) — pseudo-code gating rules  
- [`ai-principles.md`](../ai-principles.md) — agent obligations and priority order  
- [`AGENTS.md`](../AGENTS.md) — canonical AI operating guide for this workspace  
