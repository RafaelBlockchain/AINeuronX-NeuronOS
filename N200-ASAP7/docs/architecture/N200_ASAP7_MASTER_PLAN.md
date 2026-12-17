
AINeuronX N200-ASAP7

MASTER ARCHITECTURE AND RESEARCH PLAN

Document ID: N200-ASAP7-MASTER-PLAN-001
Version: 1.1
Status: ACTIVE — ACQUISITION AUDITED, RESEARCH IN PROGRESS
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

ASAP7 v1.7 is a predictive academic research PDK. It is not a foundry-qualified manufacturing process and does not establish actual silicon performance or production readiness.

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
9. No experimental frequency target may silently change the approved N200 reference frequency.
10. No ASAP7 experiment may silently change the approved N200 ISA or architectural behavior.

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
- Local integrity inventory generated.
- Licensing information recorded.
- Missing components explicitly documented.
- Acquisition audit successfully completed.

Current status:

ACQUISITION_AUDITED

The acquisition audit has confirmed upstream identity, the pinned commit, all five submodule commits, local file inventory generation and local SHA-256 inventory generation.

The following activities remain pending:

- Manual license review.
- Independent vendor checksum authentication.
- Calibre deck acquisition and verification.
- Further technical qualification of the libraries.

The acquisition audit does not authorize synthesis.

No PDK component may be considered fully qualified until its applicable provenance, licensing, integrity and compatibility requirements have been completed.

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

The approved N200 ISA v2.0.0 and the validated functional architecture remain protected.

Any adaptation must be documented, justified and independently verified.

Required deliverable:

"rtl/N200_ASAP7_RTL_COMPATIBILITY_REPORT.md"

OBJECTIVE 4 — FIRST TECHNOLOGY SYNTHESIS

Execute the first controlled synthesis of the N200 architecture using ASAP7 v1.7.

Prerequisites:

- PDK acquisition audit completed.
- Required libraries identified and qualified for the intended synthesis use.
- Applicable licensing restrictions reviewed.
- Toolchain configured.
- RTL compatibility established.
- Synthesis constraints documented.
- Baseline configuration recorded.
- Synthesis authorization explicitly approved.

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

Synthesis must not begin solely because PDK acquisition has passed.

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

SHA-256 must be used for local integrity inventory.

The project must distinguish between:

1. Official upstream files.
2. Locally generated files.
3. Modified experimental files.
4. Derived technology files.
5. Third-party dependencies.

Official upstream files must not be silently modified.

Any necessary adaptation must be stored separately and documented.

LOCAL CHECKSUM INVENTORY

Local SHA-256 values establish a reproducible inventory of acquired files.

They do not independently authenticate those files against vendor-published checksums.

VENDOR CHECKSUM AUTHENTICATION

This is a separate verification requirement and must not be reported as complete until independently verified.

ACQUISITION AUDIT

The acquisition audit verifies the upstream repository identity, pinned commit, required submodule commits and local inventory.

It does not establish license compliance, full technology qualification, RTL compatibility or synthesis readiness.

CURRENT VERIFIED UPSTREAM REVISION

Repository:

https://github.com/The-OpenROAD-Project/asap7

Version:

ASAP7 v1.7

Pinned upstream commit:

d24f8b857ff74cf5b21ab18a7e1b11a3954c449b

Verified submodule commits:

asap7_pdk_r1p7:
58d72c9d291e186a77468586ab0c43d8a21eda6a

asap7_sram_0p0:
522eeccbccefcd66e61893fa1059df24d95e9f86

asap7sc6t_26:
390b49923f5e9acb4f0a945c2590c5627c89bcdb

asap7sc7p5t_27:
adb6d0d354e76e46a782ad06498f1977257d5742

asap7sc7p5t_28:
f970bd3c3292b79ae4d022a3ec80533534614066

ACQUISITION AUDIT EVIDENCE

GitHub Actions workflow run:

50026244908

Result:

SUCCESS

Acquisition script:

pdk/asap7/acquire_and_verify.py

Script version:

1.1.3

Provenance manifest:

pdk/manifests/ASAP7_V1_7_PROVENANCE_MANIFEST.json

Manifest version:

1.1.1

The acquisition audit recorded:

- 9,653 regular files.
- 20 symbolic links.
- 10,064,371,235 total bytes.
- 38 timing-library resources.
- 101 physical-library resources.
- 38 auxiliary technology resources.
- 13 potential license-file candidates.

These counts describe the audited local inventory. They do not establish vendor authentication, licensing compliance or library compatibility.

The audit explicitly retained:

ready_for_synthesis: false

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

The N200 ISA v2.0.0 remains unchanged by this research project.

Any proposed architectural change requires a separate review and explicit approval.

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

No synthesis result may be accepted without sufficient execution metadata.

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

All comparative experiments must preserve the original ICS55 V2 implementation.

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

All workflow results must preserve execution logs, commit references and artifacts required for reproducibility.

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

All reports must distinguish:

- Direct tool measurements.
- Derived calculations.
- Predictive model estimates.
- Assumptions.
- Unverified hypotheses.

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

The term "7 nm" identifies the predictive technology platform and must not be interpreted as proof of a commercially manufacturable N200 implementation.

---

13. N200 FREQUENCY REFERENCE AND EXPERIMENTAL TARGETS

The approved N200 AI-NATIVE reference frequency remains:

75 MHz

This reference frequency is not modified by the ASAP7 research project.

ASAP7 frequency evaluation is an independent experimental activity.

The following frequencies are experimental investigation points:

- 100 MHz.
- 150 MHz.
- 200 MHz.
- 250 MHz.
- 300 MHz.

These values are targets for evaluation, not achieved results or guaranteed operating frequencies.

Each frequency point requires:

- A documented timing constraint.
- A defined RTL revision.
- A defined library configuration.
- Synthesis results.
- Static timing analysis.
- Timing violation reporting.
- Reproducible execution evidence.

The maximum supported experimental frequency must be determined from actual synthesis, timing and physical-design evidence.

No experimental result may silently replace the approved 75 MHz N200 reference.

The N200 ISA v2.0.0 and approved functional architecture remain unchanged.

---

14. INITIAL PROJECT MILESTONES

Milestone status is based on documented evidence.

M01 | ASAP7 v1.7 provenance and acquisition | ACQUISITION_AUDITED

M02 | Yosys/OpenROAD configuration | PENDING

M03 | N200 RTL compatibility | PENDING

M04 | First ASAP7 technology synthesis | BLOCKED

M05 | Initial N200-ASAP7 audit | PENDING

M01 — ACQUISITION_AUDITED

The upstream source identity, pinned commit, five submodule commits and local inventory have passed the acquisition audit.

This milestone has not yet achieved full technology qualification.

Remaining M01 qualification activities include:

- Manual license review.
- Independent vendor checksum authentication.
- Calibre deck acquisition and verification.
- Applicable library qualification.

M02 — PENDING

The independent Yosys/OpenROAD toolchain has not yet completed its required configuration and qualification.

M03 — PENDING

N200 RTL compatibility against ASAP7 has not yet been formally established.

M04 — BLOCKED

First technology synthesis cannot begin until its prerequisites have been completed and explicitly approved.

M05 — PENDING

The comprehensive experimental audit depends on the availability of the required technical evidence.

Milestones must be approved based on documented evidence, not assumptions.

A milestone cannot be marked PASS until its acceptance criteria have been satisfied.

ACQUISITION_AUDITED must not be treated as equivalent to VERIFIED.

---

15. VERIFICATION AND READINESS STATES

The project must use explicit and separate verification states.

NOT VERIFIED

Required evidence is missing or insufficient.

ACQUIRED

The upstream source has been acquired.

INTEGRITY CHECKED

Repository identity, pinned commits, submodules and local inventory checks have been completed.

ACQUISITION_AUDITED

The acquisition audit has passed.

VERIFIED

All formally required verification criteria for the specific scope have been satisfied and approved.

## READY FOR SYNTHESIS

**Current status: NOT READY FOR SYNTHESIS**

The ASAP7 v1.7 acquisition audit has passed. However, acquisition verification does not constitute complete PDK qualification or authorization to execute synthesis.

The following requirements remain outstanding:

- Complete third-party license review.
- Verify vendor-provided checksums where available.
- Resolve the Calibre availability and verification requirements.
- Validate the compatibility of the selected standard-cell libraries with the N200 RTL and synthesis flow.
- Validate timing-library configuration and operating conditions.
- Validate physical-library configuration and technology files.
- Establish reproducible Yosys and OpenROAD configurations.
- Complete the required technical and methodological reviews.

The acquisition audit establishes provenance and repository integrity. It does not establish functional, timing, physical-design or manufacturing qualification.

### Synthesis authorization

Synthesis is not authorized by this document alone.

Execution requires:

1. Completion of the applicable qualification requirements.
2. Documented evidence for each acceptance criterion.
3. A successful review of the synthesis environment.
4. Explicit approval before the first synthesis execution.

Until these conditions are satisfied:

- `ready_for_synthesis` must remain `false`.
- No synthesis result may be reported as completed.
- No frequency target may be reported as achieved.
- No PPA result may be presented as measured experimental evidence.

### Frequency evaluation targets

The official N200 reference frequency remains **75 MHz**.

The following frequencies are experimental evaluation targets only:

| Frequency | Classification |
|---|---|
| 75 MHz | Official reference |
| 100 MHz | Experimental target |
| 150 MHz | Experimental target |
| 200 MHz | Experimental target |
| 250 MHz | Experimental target |
| 300 MHz | Experimental target |

No experimental target becomes an official operating frequency without supporting synthesis, timing and validation evidence.

---

## PROJECT GOVERNANCE AND PROTECTED BASELINES

The following baselines remain protected:

- N200 ISA v2.0.0.
- Approved N200 functional architecture.
- Approved N200 RTL.
- ICS55 V2 reference implementation and verification environment.

ASAP7 experiments must remain isolated from the protected ICS55 V2 implementation.

Any proposed modification to these baselines requires a separate technical justification, review and explicit approval.

The N200-ASAP7 research project must preserve traceability between source revisions, PDK provenance, tool configurations, execution records and experimental results.

---

## FINAL PROJECT STATUS

| Component | Current status |
|---|---|
| ASAP7 v1.7 acquisition | ACQUISITION_AUDITED |
| Provenance manifest | VERIFIED |
| Acquisition script | APPROVED |
| PDK documentation | APPROVED |
| Master architecture plan | ACTIVE |
| Synthesis configuration | PENDING |
| RTL compatibility | PENDING |
| Physical-design qualification | PENDING |
| Synthesis authorization | NOT APPROVED |

The project remains in the **acquisition-audited and research-in-progress** stage.

Completion of the acquisition audit is an important prerequisite, but it must not be confused with full technology qualification or synthesis readiness.

---

## MASTER PROJECT RULE

**N200-ASAP7 IS AN INDEPENDENT EXPERIMENTAL RESEARCH LINE.**

**ICS55 V2 MUST REMAIN UNMODIFIED.**

All PDK integration, RTL adaptations, synthesis configurations, physical-design experiments and reports must remain isolated within N200-ASAP7.

No synthesis execution is authorized until the applicable qualification requirements have been completed and explicit approval has been granted.

No experimental result may be presented as verified silicon performance or manufacturing qualification.

---

**AINeuronX N200-ASAP7**

Master Architecture and Research Plan

Document ID: `N200-ASAP7-MASTER-PLAN-001`

Version: `1.1`

END OF DOCUMENT.
