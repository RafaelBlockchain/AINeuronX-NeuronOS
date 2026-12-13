AINeuronX N200-ASAP7

MASTER ARCHITECTURE AND RESEARCH PLAN

Document ID: N200-ASAP7-MASTER-PLAN-001
Version: 1.0
Status: ACTIVE — INITIAL RESEARCH PHASE
Project: AINeuronX N200-ASAP7
Target PDK: ASAP7 v1.7
Technology: Predictive 7 nm FinFET
Synthesis Tool: Yosys
Physical Design Tool: OpenROAD
Timing Analysis: OpenSTA
Reference Platform: AINeuronX N200 ICS55 V2
Repository Scope: Independent experimental research line

---

1. PURPOSE

The AINeuronX N200-ASAP7 project establishes an independent experimental semiconductor research and evaluation platform for the N200 AI-Native architecture.

Its primary objective is to incorporate the official ASAP7 v1.7 predictive FinFET Process Design Kit (PDK), prepare the N200 RTL for compatibility, and execute a reproducible synthesis and physical-design evaluation flow.

This project will investigate the implementation characteristics of the N200 architecture using a predictive 7 nm technology model.

The results will provide an additional technological reference for evaluating:

- Logic synthesis.
- Standard-cell mapping.
- Area estimation.
- Timing characteristics.
- Power estimation.
- Physical implementation.
- Routing feasibility.
- Architectural scalability.

ASAP7 is an independent experimental research platform and does not replace the existing ICS55 V2 implementation.

---

2. FUNDAMENTAL PROTECTION RULE

ICS55 V2 MUST REMAIN COMPLETELY UNMODIFIED.

This is a mandatory architectural and operational requirement.

The N200-ASAP7 project must operate independently.

The following restrictions apply:

1. No existing ICS55 V2 source file may be modified.
2. No existing ICS55 V2 configuration may be overwritten.
3. No existing ICS55 V2 synthesis flow may be replaced.
4. No existing ICS55 V2 physical-design configuration may be changed.
5. No existing ICS55 V2 verification infrastructure may be modified.
6. No experimental ASAP7 result may overwrite an ICS55 V2 result.
7. No experimental RTL modification may be transferred into the original N200 RTL without a separate review and approval.
8. No ASAP7-specific configuration may be introduced into the ICS55 V2 environment.

The experimental project must maintain its own:

- PDK installation.
- RTL working environment.
- Synthesis scripts.
- Physical-design scripts.
- Timing constraints.
- Verification procedures.
- Reports.
- Audit records.
- CI/CD workflows.

ICS55 V2 remains the protected reference implementation.

---

3. PROJECT OBJECTIVES

The project is organized around five initial objectives.

OBJECTIVE 1 — ASAP7 v1.7 PDK INCORPORATION

Establish a controlled and independently verifiable ASAP7 v1.7 installation.

Required activities:

- Identify the authoritative upstream source.
- Record the original repository and release information.
- Verify the official version.
- Download or clone the required PDK files.
- Verify file integrity using cryptographic checksums.
- Generate a complete file inventory.
- Identify licensing conditions.
- Identify technology libraries.
- Identify standard-cell libraries.
- Identify available timing models.
- Identify physical abstracts and technology files.
- Document missing or unavailable components.

Required deliverable:

"pdk/manifests/ASAP7_V1_7_PROVENANCE_MANIFEST.json"

Acceptance criteria:

- Source provenance documented.
- Version identified.
- File inventory generated.
- Integrity verification completed.
- Licensing information recorded.
- Missing components explicitly documented.

No PDK component may be considered verified until its provenance and integrity checks have been completed.

OBJECTIVE 2 — YOSYS AND OPENROAD CONFIGURATION

Establish an independent synthesis and physical-design environment.

Primary tools:

- Yosys.
- OpenROAD.
- OpenSTA.

Required activities:

1. Identify compatible tool versions.
2. Document installation requirements.
3. Configure independent execution environments.
4. Prepare synthesis scripts.
5. Configure technology-library loading.
6. Prepare timing-analysis integration.
7. Configure OpenROAD technology inputs.
8. Establish reproducible execution procedures.
9. Document tool versions and dependencies.

Expected flow:

RTL → Yosys → Technology Mapping → Netlist → OpenROAD → Physical Design → OpenSTA → Reports

The availability of DRC and LVS verification will depend on the existence and compatibility of the corresponding technology rule decks and verification infrastructure.

Required deliverable:

A reproducible and independently documented Yosys/OpenROAD toolchain.

OBJECTIVE 3 — N200 RTL COMPATIBILITY

Prepare the actual N200 RTL for evaluation against ASAP7 v1.7.

The original N200 RTL must remain protected.

All compatibility work must occur inside the independent N200-ASAP7 environment.

Required activities:

- Identify the N200 RTL source files.
- Establish source provenance.
- Inventory RTL dependencies.
- Identify unsupported constructs.
- Check SystemVerilog compatibility.
- Evaluate synthesis compatibility.
- Identify technology-dependent assumptions.
- Separate architecture from implementation-specific configurations.
- Prepare any necessary compatibility adaptations.
- Maintain traceability between original RTL and experimental copies.

No architectural behavior may be silently changed.

Any adaptation must be documented, justified and independently verified.

Required deliverable:

"rtl/N200_ASAP7_RTL_COMPATIBILITY_REPORT.md"

OBJECTIVE 4 — FIRST TECHNOLOGY SYNTHESIS

Execute the first controlled synthesis of the N200 architecture using ASAP7 v1.7.

Prerequisites:

- PDK provenance verified.
- Required libraries identified.
- Toolchain configured.
- RTL compatibility established.
- Synthesis constraints documented.
- Baseline configuration recorded.

Required measurements:

- Total synthesized cell count.
- Sequential cell count.
- Combinational cell count.
- Estimated standard-cell area.
- Cell utilization, when applicable.
- Critical-path delay.
- Maximum estimated operating frequency.
- Timing violations.
- Unmapped cells.
- Unsupported constructs.
- Synthesis warnings.

Power estimation must only be reported when the necessary models, operating assumptions and activity information are available.

Required deliverable:

"reports/N200_ASAP7_FIRST_SYNTHESIS_REPORT.md"

All results must include the exact RTL revision, PDK version, library configuration, tool versions and execution parameters.

OBJECTIVE 5 — FIRST N200-ASAP7 AUDIT

Generate the first comprehensive experimental audit.

The audit must evaluate:

- PDK provenance.
- PDK integrity.
- Library completeness.
- Toolchain reproducibility.
- RTL compatibility.
- Synthesis completion.
- Technology mapping.
- Area estimation.
- Timing analysis.
- Unresolved technical issues.
- Limitations of predictive technology models.

The report must distinguish measured tool outputs from estimates and assumptions.

Required deliverable:

"reports/N200_ASAP7_INITIAL_AUDIT_REPORT.md"

The audit must assign a clear status to every evaluated requirement.

Possible statuses:

- PASS
- FAIL
- BLOCKED
- NOT VERIFIED
- NOT APPLICABLE

---

4. PROJECT ARCHITECTURE

The project must maintain the following independent repository structure:

N200-ASAP7/
├── docs/
│   ├── architecture/
│   │   └── N200_ASAP7_MASTER_PLAN.md
│   ├── methodology/
│   └── audits/
│
├── pdk/
│   ├── asap7/
│   └── manifests/
│
├── rtl/
│
├── constraints/
│
├── synthesis/
│
├── physical_design/
│
├── verification/
│
├── reports/
│
└── .github/
    └── workflows/

Each directory has an independent responsibility.

docs/

Project documentation, methodology and audit specifications.

pdk/

ASAP7 technology files and controlled PDK integration.

rtl/

Experimental N200 RTL copies and compatibility adaptations.

constraints/

Clock definitions, timing constraints and implementation assumptions.

synthesis/

Yosys scripts, configurations and synthesis outputs.

physical_design/

OpenROAD configurations, floorplanning, placement, clock-tree synthesis and routing.

verification/

RTL checks, equivalence procedures, structural checks and implementation verification.

reports/

Reproducible synthesis, timing, physical-design and audit reports.

.github/

Independent GitHub Actions workflows for automated validation.

---

5. PDK PROVENANCE AND INTEGRITY POLICY

ASAP7 v1.7 must be traceable to its authoritative upstream distribution.

The project must preserve:

- Original source URL.
- Upstream repository identity.
- Release or version identifier.
- Retrieval date.
- Original archive checksum, when applicable.
- Individual file checksums.
- File inventory.
- License information.
- Local installation manifest.

SHA-256 must be used for integrity verification.

The project must distinguish between:

1. Official upstream files.
2. Locally generated files.
3. Modified experimental files.
4. Derived technology files.
5. Third-party dependencies.

Official upstream files must not be silently modified.

Any necessary adaptation must be stored separately and documented.

---

6. RTL PROTECTION AND TRACEABILITY

The experimental RTL must maintain a clear relationship with the original N200 architecture.

Every experimental RTL file must be identifiable through:

- Original source path.
- Original revision or commit.
- Experimental file path.
- Modification status.
- Compatibility rationale.
- Verification status.

The project must distinguish between:

REFERENCE RTL

The original N200 implementation.

EXPERIMENTAL RTL

An isolated copy used for ASAP7 compatibility and synthesis.

ADAPTED RTL

An experimental file modified to satisfy specific synthesis or technology requirements.

No experimental adaptation automatically becomes part of the original N200 implementation.

---

7. SYNTHESIS METHODOLOGY

The initial synthesis must follow a controlled sequence.

1. Validate source files.
2. Validate RTL dependencies.
3. Execute elaboration.
4. Execute hierarchy checks.
5. Execute synthesis.
6. Load the appropriate ASAP7 libraries.
7. Perform technology mapping.
8. Generate the mapped netlist.
9. Execute structural checks.
10. Generate area statistics.
11. Execute timing analysis.
12. Archive the results.

All synthesis runs must be reproducible.

Every run must record:

- Git commit.
- RTL source revision.
- PDK manifest version.
- Library configuration.
- Tool versions.
- Synthesis parameters.
- Timing constraints.
- Execution result.

---

8. PHYSICAL DESIGN METHODOLOGY

After successful synthesis, the project may advance to physical-design evaluation.

The intended sequence is:

1. Technology and library configuration.
2. Floorplanning.
3. Power-distribution planning.
4. Placement.
5. Clock-tree synthesis.
6. Global routing.
7. Detailed routing.
8. Parasitic extraction.
9. Post-route timing analysis.
10. Physical-design audit.

Each stage requires documented inputs and outputs.

The project must not claim signoff-level DRC, LVS or silicon validation without the appropriate qualified verification resources.

---

9. COMPARATIVE EVALUATION WITH ICS55 V2

ICS55 V2 will serve as the protected reference platform.

Comparative analysis may be performed using equivalent architectural RTL, functional behavior, workload definitions and documented constraints.

The comparison must identify differences in:

- Technology assumptions.
- Standard-cell libraries.
- Cell area.
- Logic mapping.
- Timing characteristics.
- Estimated power.
- Physical implementation.
- Toolchain limitations.

Comparisons must account for differences between predictive technology models and the reference process.

No direct performance conclusion may be drawn from nominal process-node labels alone.

The ASAP7 results must be reported as experimental estimates, not as demonstrated silicon performance.

---

10. AUTOMATION AND CONTINUOUS INTEGRATION

The N200-ASAP7 project will maintain independent GitHub Actions workflows.

Planned automation:

- PDK manifest validation.
- PDK integrity verification.
- RTL structural validation.
- RTL elaboration.
- Synthesis execution.
- Technology mapping checks.
- Timing-report generation.
- Audit artifact generation.

Each workflow must operate exclusively on the N200-ASAP7 project environment.

No workflow may write to ICS55 V2 files or configurations.

---

11. EXPERIMENTAL REPRODUCIBILITY

Every significant experiment must be reproducible.

The project must preserve:

- Source revision.
- Tool versions.
- PDK version.
- Configuration files.
- Execution commands.
- Input checksums.
- Output artifacts.
- Error logs.
- Audit conclusions.

Results without sufficient execution metadata must not be considered fully reproducible.

---

12. TECHNOLOGY LIMITATIONS

ASAP7 is a predictive technology platform.

Its use does not establish:

- Actual fabrication readiness.
- Foundry manufacturing qualification.
- Verified commercial silicon performance.
- Guaranteed power consumption.
- Guaranteed operating frequency.
- Production-level physical signoff.

All conclusions must remain within the scope of the available models, libraries, tools and verification resources.

---

13. INITIAL PROJECT MILESTONES

Milestone| Description| Status
M01| ASAP7 v1.7 provenance and integrity| PENDING
M02| Yosys/OpenROAD configuration| PENDING
M03| N200 RTL compatibility| PENDING
M04| First ASAP7 technology synthesis| PENDING
M05| Initial N200-ASAP7 audit| PENDING

Milestones must be approved based on documented evidence, not assumptions.

A milestone cannot be marked PASS until its acceptance criteria have been satisfied.

---

14. FINAL RESEARCH OBJECTIVE

The ultimate purpose of N200-ASAP7 is to establish an independent, reproducible and technically auditable evaluation of the AINeuronX N200 architecture using ASAP7 v1.7.

This research line will provide additional implementation evidence, expose architectural and synthesis limitations, and establish a basis for future technology comparisons.

The project is intended to expand the technological knowledge and implementation flexibility of AINeuronX without compromising existing validated work.

---

15. MASTER PROJECT RULE

N200-ASAP7 IS AN INDEPENDENT EXPERIMENTAL RESEARCH LINE.

ICS55 V2 MUST REMAIN UNMODIFIED.

All PDK integration, RTL adaptations, synthesis configurations, physical-design experiments and reports must remain isolated within N200-ASAP7.

Any future proposal to transfer changes or results into another AINeuronX implementation requires a separate technical audit and explicit approval.

---

END OF DOCUMENT

AINeuronX N200-ASAP7
Master Architecture and Research Plan
Document ID: N200-ASAP7-MASTER-PLAN-001
Version: 1.0
