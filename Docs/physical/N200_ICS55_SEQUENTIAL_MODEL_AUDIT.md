N200 ICS55 — Sequential Model and Formal Tool Audit

1. Purpose

This document records the sequential-cell model audit and formal-tool requirements for the AINeuronX N200 16x16 systolic array targeting the ICS55 SVT library.

The objective is to establish a reproducible validation path without modifying the original RTL or making unsupported equivalence claims.

2. Frozen design configuration

- Design: AINeuronX N200
- Array: 16x16
- Tile count: 256
- Data width: 16 bits
- Vector lanes: 4
- Target frequency: 75 MHz
- Target period: 13.333333 ns
- Technology: ICsprout55_SC9T_BASIC_SVT
- PDK release: v2-2026.10.28
- Timing corners: TT and SS

The original RTL is frozen for this validation stage.

3. Sequential RTL semantics

The inspected N200 core uses:

always_ff @(posedge clk)
    if (!rst_n)

The reset is synchronous and active-low.

Any reference model used for equivalence must preserve:

- Positive-edge clocking.
- Synchronous reset behavior.
- Active-low reset polarity.
- Enable and handshake behavior.
- Initial-state assumptions.
- State-transition semantics.

An asynchronous-reset model is not an acceptable substitute.

4. ICS55 Verilog model inspection

Official model file:

IP/STD_cell/ICsprout55_SC9T_BASIC_SVT/verilog/
ICsprout55_9TSVT_basic.v

The file contains the DFFQX1_9TSVT model.

Its functional implementation invokes:

empyrean_dff

The primitive definition was not located in the inspected PDK release tree.

Current finding

The available model file cannot yet be considered a self-contained functional simulation model.

The dependency must be identified and validated before using this model for technology-mapped equivalence.

No replacement primitive or behavioral approximation may be presented as the official ICS55 implementation.

5. Required sequential-cell audit

Before technology-mapped equivalence:

1. Identify the official source of empyrean_dff.
2. Verify its availability and licensing conditions.
3. Inspect its clock, data, reset and initialization semantics.
4. Confirm that the DFFQX1_9TSVT model elaborates successfully.
5. Confirm that the model matches the selected Liberty cell.
6. Record all model dependencies and SHA-256 hashes.
7. Verify that the TT and SS Liberty libraries use compatible cell definitions.

If the required primitive cannot be obtained or validated, technology-mapped functional equivalence remains BLOCKED.

6. Formal tool inventory

The current repository workflows use:

- Yosys for synthesis.
- ABC through Yosys for technology mapping.
- Icarus Verilog for simulation.
- Verilator for lint and elaboration checks.

The reviewed workflows do not currently integrate:

- SymbiYosys / SBY.
- EQY.
- A dedicated sequential-equivalence flow.
- OpenSTA.

Tool availability must be established through an actual runner execution.

The audit must record:

- Tool name.
- Exact version.
- Executable path.
- Supported commands.
- Installation source.
- Execution result.

No formal capability is considered available merely because a package name appears in documentation.

7. Required validation stages

Stage A — RTL versus generic netlist

Evaluate a sequential-equivalence strategy using the exact N200 synthesis configuration.

Candidate Yosys commands include:

- equiv_make
- equiv_simple
- equiv_induct
- equiv_status -assert

These commands are candidates, not a pre-approved proof procedure.

The selected method must demonstrate that it handles the design's state, reset and handshake semantics correctly.

Stage B — Generic versus technology-mapped netlist

Use validated functional models for all mapped sequential cells.

The comparison must preserve the same external interface and input assumptions.

If the official cell models cannot be elaborated, this stage must remain BLOCKED.

Stage C — TT and SS analysis

Keep TT and SS independent.

Each run must use its corresponding Liberty library and record:

- Cell mapping.
- Sequential-cell types.
- Unmapped cells.
- Model compatibility.
- Tool versions.
- Input hashes.
- Execution logs.

Stage D — Preliminary STA

Use the independent N200 16x16 75 MHz clock-only SDC.

The analysis must identify:

- Recognized primary clock.
- Register-to-register timing paths.
- Unconstrained input paths.
- Unconstrained output paths.
- Timing violations.
- Missing timing assumptions.

Clock-only STA is preliminary and is not complete I/O timing closure or physical sign-off.

8. Reproducibility requirements

Every validation run must record:

- AINeuronX repository commit.
- PDK tag and exact commit.
- RTL SHA-256 hashes.
- Generic netlist SHA-256.
- TT netlist SHA-256.
- SS netlist SHA-256.
- Liberty SHA-256 hashes.
- Functional model SHA-256 hashes.
- SDC SHA-256.
- Script SHA-256.
- Tool versions.
- Complete logs.
- Final machine-readable status.

9. Acceptance criteria

A stage may be marked PASS only when its actual validation completes successfully and its evidence is retained.

Allowed statuses:

- PASS
- FAIL
- BLOCKED
- NOT RUN

A missing model, unsupported formal command, incomplete proof or missing report must never be represented as PASS.

10. Explicit exclusions

This audit does not authorize:

- RTL modifications.
- Changes to historical SDC files.
- Invented timing assumptions.
- Substitution of unofficial cell models.
- Claims of complete formal equivalence without proof.
- Claims of physical sign-off.

11. Current conclusion

The official ICS55 SVT Verilog model for DFFQX1_9TSVT references the empyrean_dff primitive.

That dependency has not yet been located in the inspected PDK release tree.

Technology-mapped sequential equivalence is therefore BLOCKED pending dependency resolution.

Formal-tool availability also requires an explicit runner inventory.

The N200 RTL remains frozen.

No equivalence or STA sign-off is claimed by this document.
