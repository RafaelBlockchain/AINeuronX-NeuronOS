ASAP7 Experiment Protocol

AINeuronX N200 AI-NATIVE

Document: "research/asap7/methodology/EXPERIMENT_PROTOCOL.md"
Program: AINeuronX N200 AI-NATIVE ASAP7 Research
Protocol Version: 1.0.0
Status: APPROVED DOCUMENT BASELINE
Research Scope: 12 Shared Lines + 58 N200-Specific Lines

---

1. Purpose

This document defines the mandatory engineering protocol for planning, executing, measuring, verifying, documenting, and approving experiments conducted under the AINeuronX N200 AI-NATIVE ASAP7 research program.

Every experiment must follow this protocol to ensure:

- Technical reproducibility.
- Traceability to approved RTL revisions.
- Consistent experimental configurations.
- Reliable PPA evaluation.
- Objective acceptance criteria.
- Verifiable engineering evidence.
- Separation between experimental results and approved architecture.

No experiment may be considered approved solely because a tool reports successful execution.

2. Scope

This protocol governs the initial N200 ASAP7 research program:

Research group| Lines| Execution order
Shared research and infrastructure| 12| First
N200 AI-NATIVE research| 58| Second
Total| 70| Sequential

The protocol applies to synthesis, timing analysis, power estimation, memory characterization, arithmetic evaluation, systolic architecture evaluation, and physical-design experiments.

Repository independence

This protocol belongs to the N200 AI-NATIVE repository.

N300 AI-CONCURRENT is maintained in a separate GitHub repository and is outside the current experimental execution scope.

The methodology may be reused in the future, but N300 must have independently documented configurations, executions, evidence, and acceptance results.

No N300 experiment is authorized by this document.

3. Mandatory Execution Order

The following sequence is mandatory.

Stage A — Shared Research Infrastructure

Execute:

- SH-01 Standard Cell Characterization.
- SH-02 Process Corner Characterization.
- SH-03 Voltage Scaling.
- SH-04 Temperature Corner Evaluation.
- SH-05 Library Characterization.
- SH-06 Logic Synthesis Optimization.
- SH-07 Physical Verification Infrastructure.
- SH-08 Parasitic Extraction.
- SH-09 Automated PPA Evaluation.
- SH-10 Experiment Reproducibility.
- SH-11 Regression Testing Infrastructure.
- SH-12 Benchmark Infrastructure.

These experiments establish the common infrastructure required for the N200 research program.

Stage B — N200-Specific Research

Execute the 58 N200 experiments in the following technical groups:

1. RTL and logic synthesis.
2. Registers and memory.
3. Arithmetic and numeric operations.
4. Systolic architecture.
5. Timing and frequency.
6. Power and energy.
7. Physical design.

Stage C — N200 Final Verification

After the 70 research lines have been executed:

- Audit experiment records.
- Verify evidence completeness.
- Review failures and blocked experiments.
- Confirm reproducibility.
- Review PPA and physical-design results.
- Produce the consolidated research report.
- Obtain explicit engineering approval.

N300 execution cannot begin before this stage is completed and approved.

4. Experiment Identification

Every experiment must have a unique and permanent identifier.

Shared experiments:

"SH-01" through "SH-12"

N200 experiments:

"N200-01" through "N200-58"

Each experiment must maintain its identifier across:

- Documentation.
- Execution logs.
- Generated reports.
- Netlists.
- Verification records.
- Result summaries.
- GitHub commits and associated evidence.

An experiment identifier must never be reassigned to a different research objective.

5. Pre-Execution Requirements

Before launching any experiment, the following conditions must be satisfied.

5.1 Architecture Identification

Record the architecture:

"AINeuronX N200 AI-NATIVE"

The exact RTL revision must be identified using its Git commit hash.

5.2 Baseline Preservation

The approved N200 RTL baseline must remain identifiable and recoverable.

Experimental modifications must not silently replace approved production or reference files.

Use isolated experimental branches or dedicated experiment directories when modifications are necessary.

Every experimental variant must reference its original baseline.

5.3 ISA and Functional Architecture Protection

The following are mandatory:

- Preserve N200 ISA v2.0.0.
- Preserve approved functional behavior.
- Do not introduce unapproved instructions.
- Do not change register semantics without authorization.
- Do not change vector execution semantics without authorization.
- Do not modify approved systolic dataflow behavior without authorization.

Any proposed architectural change requires separate engineering approval.

5.4 Tool and Library Identification

Record:

- Synthesis tool and version.
- Static timing analysis tool and version.
- Physical-design tool and version, when applicable.
- Simulation and verification tool versions.
- ASAP7 PDK revision.
- Standard cell library revision.
- Supporting scripts and dependencies.

Do not assume that different tool versions produce identical results.

5.5 Configuration Validation

Verify:

- Required input files exist.
- Library files are accessible.
- Technology mappings are valid.
- Constraints are available.
- Process corner definitions are identified.
- Voltage and temperature assumptions are documented.
- Tool configuration is complete.

An experiment with missing critical inputs must not enter execution.

6. Experimental Baseline

Every experiment must identify its reference configuration.

The baseline must include:

1. Approved RTL revision.
2. Applicable ISA version.
3. PDK revision.
4. Standard cell library.
5. Process corner.
6. Voltage assumptions.
7. Temperature assumptions.
8. Clock constraints.
9. Synthesis constraints.
10. Tool versions.

Results must be compared against an identified baseline.

A comparison is invalid if relevant configuration differences are not disclosed.

N200 Frequency Reference

The official N200 reference frequency remains:

75 MHz

The experimental frequency evaluation points are:

Experiment target| Frequency
Reference| 75 MHz
Experimental point 1| 100 MHz
Experimental point 2| 150 MHz
Experimental point 3| 200 MHz
Experimental point 4| 250 MHz
Experimental point 5| 300 MHz

These values are evaluation targets, not guaranteed operating frequencies.

The research must determine which targets satisfy the applicable timing constraints.

No experimental result automatically changes the official N200 frequency reference.

7. Experiment Execution Lifecycle

Every experiment must follow this lifecycle:

1. PLANNED
2. PRE-EXECUTION REVIEW
3. READY
4. IN_PROGRESS
5. EXECUTION COMPLETE
6. VERIFICATION
7. EVIDENCE REVIEW
8. PASS or FAIL
9. FINAL DOCUMENTATION

BLOCKED may be assigned whenever an unresolved dependency prevents execution.

NOT_APPLICABLE may be assigned when an experiment or individual metric does not apply, provided the technical justification is documented.

Status interpretation

Status| Definition
PLANNED| Research objective defined
READY| Prerequisites validated
IN_PROGRESS| Experiment executing
COMPLETED| Execution and documentation finished
PASS| Acceptance criteria satisfied
FAIL| Acceptance criteria not satisfied
BLOCKED| Unresolved dependency prevents progress
NOT_APPLICABLE| Not applicable, with documented justification

COMPLETED is not equivalent to PASS.

An experiment cannot receive PASS without the required evidence and acceptance review.

8. Standard Experiment Procedure

Step 1 — Define the Objective

Document:

- Experiment identifier.
- Research question.
- Technical objective.
- Expected engineering information.
- Relevant architectural component.
- Applicable acceptance criteria.

The objective must be specific enough to determine whether the experiment succeeded.

Step 2 — Establish Inputs

Record all input files and their revisions.

Include RTL, constraints, libraries, scripts, configuration files, and dependencies.

Step 3 — Validate the Environment

Check tool availability, versions, libraries, paths, configuration, and execution prerequisites.

Record environment validation results.

Step 4 — Execute the Experiment

Run the approved experiment configuration.

Capture:

- Complete execution command.
- Start and completion timestamps.
- Exit status.
- Standard output.
- Standard error.
- Tool-generated logs.
- Warnings and errors.

Do not remove warnings or errors from the original execution record.

Step 5 — Collect Outputs

Preserve generated outputs, including applicable:

- Netlists.
- Timing reports.
- Area reports.
- Power reports.
- Physical-design reports.
- Verification reports.
- Intermediate artifacts required for reproducibility.

Step 6 — Verify Results

Compare outputs against the defined acceptance criteria.

Investigate unexpected results, tool warnings, incomplete reports, and inconsistencies.

Step 7 — Review Evidence

Confirm that the evidence is sufficient to reproduce and independently review the experiment.

Step 8 — Assign Final Status

Assign PASS, FAIL, BLOCKED, or NOT_APPLICABLE as appropriate.

COMPLETED may be retained as an execution milestone but cannot replace the final engineering status.

Step 9 — Publish Documentation

Commit the experiment record and approved evidence to the N200 repository.

9. Required Experiment Record

Every experiment must contain a structured record with the following sections.

A. Identification

- Experiment ID.
- Experiment name.
- Research category.
- Protocol version.
- Architecture.
- Execution date.
- Responsible engineering owner.

B. Configuration

- Git commit hash.
- RTL revision.
- ISA version.
- ASAP7 revision.
- Standard cell library.
- Process corner.
- Voltage.
- Temperature.
- Clock period.
- Timing constraints.
- Tool versions.

C. Execution

- Objective.
- Input files.
- Dependencies.
- Execution commands.
- Environment details.
- Execution timestamps.
- Exit status.
- Warnings and errors.

D. Results

- Synthesis results, when applicable.
- Cell area.
- Core area, when applicable.
- Critical path delay.
- Estimated maximum frequency.
- Dynamic power.
- Leakage power.
- Total power.
- Energy per operation.
- Cell count.
- Routing congestion.
- Metal utilization.
- Timing violations.
- DRC results.
- LVS results.

E. Verification

- Acceptance criteria.
- Verification method.
- Verification evidence.
- Reproducibility outcome.
- Deviations.
- Unresolved issues.

F. Conclusion

- Final status.
- Technical conclusion.
- Limitations.
- Engineering review.
- Approval record.

Unavailable metrics must be marked NOT_APPLICABLE or NOT_MEASURED as appropriate, with an explanation.

Never substitute an estimated value for a measured value without explicitly identifying the estimation method.

10. PPA Measurement Rules

All PPA results must identify their measurement stage.

10.1 Area

Report standard cell area and core area separately.

Do not confuse synthesized cell area with floorplanned core area.

10.2 Timing

Record:

- Clock period.
- Critical path delay.
- Setup slack.
- Hold slack.
- Timing violations.
- Timing constraints.
- Process corner.

A timing result must identify whether it is pre-layout or post-layout.

10.3 Power

Separate:

- Dynamic power.
- Leakage power.
- Clock power, when available.
- SRAM power, when available.
- Total estimated power.

Document activity assumptions, simulation activity files, voltage, temperature, and operating conditions.

10.4 Energy

Energy per operation must identify:

- The operation being evaluated.
- The number of operations.
- Measurement interval.
- Power model.
- Activity assumptions.
- Calculation method.

Energy results must not be compared when their operating assumptions differ without an explicit normalization methodology.

10.5 Physical Design

Report applicable:

- Placement quality.
- Routing completion.
- Congestion.
- Wire delay.
- Parasitic extraction.
- Cell density.
- Buffer insertion.
- DRC violations.
- LVS result.

A synthesis result must never be presented as completed physical implementation.

11. Acceptance Criteria

Each experiment must define acceptance criteria before execution.

Acceptance criteria must be technically measurable and consistent with the research objective.

Examples:

Research type| Required acceptance evidence
Library characterization| Identified library, cell data, configuration, and reports
RTL synthesis| Successful synthesis, netlist, logs, and area report
Arithmetic| Functional verification and applicable implementation reports
Register architecture| Functional and structural verification
Systolic arrays| Correctness evidence and applicable implementation reports
Timing| Complete timing constraints and timing reports
Power| Documented assumptions and power reports
Physical design| Applicable implementation, DRC, and LVS evidence
Reproducibility| Independent rerun with comparable results

Numeric thresholds must be defined in the individual experiment specification or approved research plan.

No undocumented threshold may be introduced after execution to justify a PASS result.

A successful tool exit code alone is insufficient for acceptance.

12. Reproducibility Requirements

Every experiment must be reproducible using its documented inputs and configuration.

The reproducibility record must identify:

- Source commit.
- Tool versions.
- Library revisions.
- Constraints.
- Scripts.
- Environment configuration.
- Execution commands.
- Output artifacts.

Where deterministic execution is supported, the rerun must produce equivalent results.

Where tools introduce nondeterminism, define an acceptable comparison method and document observed variation.

Differences between repeated runs must be investigated when they affect the engineering conclusion.

Reproducibility classification

Classification| Meaning
REPRODUCIBLE| Independent rerun confirms equivalent results
PARTIALLY_REPRODUCIBLE| Some results can be reproduced; limitations documented
NOT_REPRODUCIBLE| Results cannot be independently reproduced
NOT_TESTED| Reproduction has not yet been attempted

A final PASS requires reproducibility evidence appropriate to the experiment.

13. Failure Management

When an experiment fails:

1. Preserve the original logs.
2. Preserve generated artifacts.
3. Record the failure condition.
4. Identify the failing stage.
5. Determine whether the cause is architectural, RTL-related, environmental, configuration-related, or tool-related.
6. Document corrective actions.
7. Execute a new controlled run after correction.
8. Maintain traceability to the original failed run.

Never overwrite failed evidence with successful results.

A corrected experiment must retain the same research identifier while distinguishing its execution attempts.

A failed experiment must not be silently converted to PASS without documented corrective evidence and review.

14. Change Control

Changes affecting an experiment must be recorded.

Relevant changes include:

- RTL changes.
- Constraints changes.
- PDK revisions.
- Library revisions.
- Tool upgrades.
- Voltage assumptions.
- Temperature assumptions.
- Clock configurations.
- Scripts and dependencies.

When a change affects result comparability, the experiment must identify the new configuration and explain the difference.

Approved baseline changes require separate authorization.

Experimental improvements must not silently modify the official N200 architecture.

15. Evidence Management

All evidence must be stored under the N200 ASAP7 research directory.

Recommended organization:

research/
└── asap7/
    ├── methodology/
    │   ├── EXPERIMENT_PROTOCOL.md
    │   ├── PPA_METRICS.md
    │   └── REPRODUCIBILITY.md
    ├── shared/
    ├── n200/
    └── results/
        └── n200/

Evidence must be organized by experiment identifier.

Preserve original tool reports whenever possible.

Generated reports must not be edited to conceal warnings, errors, violations, or unfavorable outcomes.

Large generated artifacts may be managed through an explicitly documented artifact-storage strategy, provided their identity, integrity, and retrieval location are recorded.

16. Git and Version Control

All research documentation must be version-controlled.

Every result must be traceable to the corresponding source revision.

Git commits should identify the relevant experiment ID.

Recommended commit message format:

"research(asap7): document N200-XX experiment results"

For shared research:

"research(asap7): document SH-XX experiment results"

Changes to the approved architecture must not be bundled with ordinary experiment-result documentation.

The Git history must preserve the distinction between:

- Approved baseline.
- Experimental modifications.
- Verification evidence.
- Final research conclusions.

17. Engineering Review and Approval

An experiment can receive final PASS only after review of:

1. Research objective.
2. Configuration validity.
3. Execution logs.
4. Result completeness.
5. Acceptance criteria.
6. Verification evidence.
7. Reproducibility.
8. Documented limitations.

The approval record must identify the reviewer, decision, date, and supporting evidence.

Program-level approval requires a separate final audit of the complete N200 research inventory.

Individual experiment approvals do not automatically establish program-level approval.

18. N200 Program Closure

The N200 ASAP7 program requires:

- 12 shared research lines completed and reviewed.
- 58 N200-specific research lines completed and reviewed.
- Required experiment evidence preserved.
- Reproducibility evaluated.
- Failed and blocked items formally dispositioned.
- PPA and timing conclusions audited.
- Applicable physical-design results reviewed.
- Final consolidated report completed.
- Explicit engineering approval recorded.

The final report must distinguish PASS, FAIL, BLOCKED, NOT_APPLICABLE, and any remaining limitations.

No unresolved failure may be represented as a successful result.

19. Research Integrity Rules

The following rules are mandatory:

1. Never fabricate measurements.
2. Never infer PASS from a successful tool invocation alone.
3. Never conceal warnings or errors.
4. Never compare incompatible configurations without disclosure.
5. Never confuse estimated PPA with measured silicon performance.
6. Never claim physical verification without corresponding evidence.
7. Never modify the approved ISA implicitly.
8. Never replace the approved RTL baseline without authorization.
9. Never transfer N200 results to N300 as proof of N300 correctness or performance.
10. Never begin N300 execution before formal N200 program closure.

20. Final Protocol Principle

Every ASAP7 result must be traceable, reproducible, technically justified, and independently reviewable.

The objective is not merely to execute 70 experiments. The objective is to establish a complete and defensible engineering evidence base for AINeuronX N200 AI-NATIVE before advancing to N300 AI-CONCURRENT.
