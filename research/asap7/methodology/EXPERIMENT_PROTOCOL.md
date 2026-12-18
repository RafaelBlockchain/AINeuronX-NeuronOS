ASAP7 Experiment Protocol
    
AINeuronX N200 AI-NATIVE

Document: "research/asap7/methodology/EXPERIMENT_PROTOCOL.md"
Program: AINeuronX N200 AI-NATIVE ASAP7 Research
Protocol Version: 2.0.0
Status: APPROVED METHODOLOGY BASELINE
Research Scope: 12 Shared Lines + 58 N200-Specific Lines
Architecture Baseline: N200 ISA v2.0.0

---

1. Purpose

This document defines the mandatory engineering protocol for planning, preparing, executing, measuring, verifying, documenting, reproducing, and reviewing experiments conducted under the AINeuronX N200 AI-NATIVE ASAP7 Research Program.

Every experiment must follow this protocol to establish:

- Technical reproducibility.
- Traceability to approved RTL revisions.
- Consistent experimental configurations.
- Reliable PPA evaluation.
- Objective acceptance criteria.
- Verifiable engineering evidence.
- Transparent reporting of failures and limitations.
- Separation between experimental results and approved architecture.

A successful tool invocation alone does not constitute engineering validation.

An experiment must not receive a PASS result without applicable acceptance criteria, supporting evidence, and documented engineering review.

2. Scope and Authority

This protocol governs the current N200 ASAP7 research scope:

Research group| Lines| Execution priority
Shared research and infrastructure| 12| First
N200 AI-NATIVE research| 58| Second
Current authorized total| 70| Sequential

The protocol applies to:

- Standard-cell and library characterization.
- Process, voltage, and temperature evaluation.
- RTL synthesis and logic optimization.
- Register and memory characterization.
- Arithmetic and numeric-format evaluation.
- Systolic architecture evaluation.
- Static timing analysis.
- Power and energy estimation.
- Physical-design evaluation.
- Experiment reproducibility and evidence management.

2.1 Repository Independence

This document belongs exclusively to the N200 AI-NATIVE repository.

N300 AI-CONCURRENT is maintained in a separate GitHub repository and is outside the current execution authorization.

The methodology may be reused in a future N300 research phase. However:

- N300 must maintain independent experiment configurations.
- N300 must generate its own execution records and evidence.
- N300 must independently validate its architecture and implementation.
- N200 results must never be presented as proof of N300 correctness or performance.
- No N300 experiment is authorized by this document.

N300 research may begin only after formal completion and explicit engineering approval of the N200 ASAP7 research program.

2.2 Document Authority

The following documents govern the N200 ASAP7 research program:

- "research/asap7/README.md": program scope, inventory, execution sequence, status conventions, and governance.
- "research/asap7/methodology/EXPERIMENT_PROTOCOL.md": experiment lifecycle, execution procedures, evidence, acceptance, and closure.
- "research/asap7/methodology/PPA_METRICS.md": PPA definitions, equations, units, measurement stages, and comparison rules.
- "research/asap7/methodology/REPRODUCIBILITY.md": experiment manifests, environment identification, integrity verification, and independent reproduction.

Each document governs its assigned technical subject.

If an inconsistency is identified, the affected experiment must not proceed until the inconsistency has been documented and resolved.

3. Mandatory Execution Sequence

The research program must follow the sequence defined below.

Stage A — Shared Research Infrastructure

Execute and review the following 12 shared research lines:

1. SH-01 Standard Cell Characterization.
2. SH-02 Process Corner Characterization.
3. SH-03 Voltage Scaling.
4. SH-04 Temperature Corner Evaluation.
5. SH-05 Library Characterization.
6. SH-06 Logic Synthesis Optimization.
7. SH-07 Physical Verification Infrastructure.
8. SH-08 Parasitic Extraction.
9. SH-09 Automated PPA Evaluation.
10. SH-10 Experiment Reproducibility.
11. SH-11 Regression Testing Infrastructure.
12. SH-12 Benchmark Infrastructure.

These lines establish the common experimental methodology and infrastructure required by the N200 research program.

Shared infrastructure results do not automatically validate N200-specific architecture or implementation behavior.

Stage B — N200-Specific Research

After the applicable shared infrastructure has been established and reviewed, execute the 58 N200-specific research lines defined in "README.md".

The required technical groups are:

1. RTL and logic synthesis.
2. Registers and memory.
3. Arithmetic and numeric operations.
4. Systolic architecture.
5. Timing and frequency.
6. Power and energy.
7. Physical design.

Every experiment must preserve its permanent research identifier and maintain traceability to the exact N200 baseline used.

Stage C — N200 Final Verification

After the 70 research lines have documented final dispositions:

- Audit experiment records.
- Verify configuration and evidence completeness.
- Review failures and blocked experiments.
- Confirm reproducibility classifications.
- Audit PPA and physical-design results.
- Review applicable acceptance criteria.
- Produce the consolidated N200 research report.
- Obtain explicit final engineering approval.

Stage D — Future N300 Research

N300 research may begin only after Stage C has been completed and formally approved.

The future N300 program must execute its own architecture-specific research and independently validate any reused shared methodology.

No N200 result automatically qualifies as an N300 result.

4. Experiment Identification

Every experiment must have a unique and permanent identifier.

Shared research identifiers:

- "SH-01" through "SH-12".

N200-specific research identifiers:

- "N200-01" through "N200-58".

An identifier must remain associated with its original research objective throughout the program.

Identifiers must be preserved across:

- Experiment specifications.
- Configuration manifests.
- Execution logs.
- Generated reports.
- Verification records.
- Reproducibility records.
- Result summaries.
- GitHub commits.
- Associated evidence and artifacts.

An identifier must never be reassigned to a different research objective.

4.1 Execution Attempts

Each experiment may have multiple execution attempts.

Every attempt must have an identifiable attempt number or unique run identifier.

For example:

- "N200-18-RUN-001"
- "N200-18-RUN-002"
- "N200-18-RUN-003"

A new execution attempt must not overwrite the original record.

The permanent research identifier remains unchanged when an experiment is corrected or repeated.

5. Pre-Execution Requirements

No experiment may enter execution until its mandatory prerequisites have been reviewed.

5.1 Architecture Identification

Record the architecture:

"AINeuronX N200 AI-NATIVE"

Identify the exact repository, branch, source revision, and Git commit hash.

The experiment must identify the precise RTL files used.

5.2 Baseline Preservation

The approved N200 RTL baseline must remain identifiable and recoverable.

Mandatory rules:

- Preserve the approved reference implementation.
- Do not silently replace approved RTL files.
- Keep experimental modifications isolated.
- Identify every experimental variant.
- Record the original baseline revision.
- Preserve the relationship between the baseline and each experimental modification.

Use isolated experimental branches or dedicated experiment directories when modifications are necessary.

5.3 ISA and Functional Architecture Protection

The following are mandatory:

- Preserve N200 ISA v2.0.0.
- Preserve the approved functional architecture.
- Preserve approved instruction behavior.
- Preserve approved register semantics.
- Preserve approved vector execution semantics.
- Preserve approved systolic dataflow behavior.
- Do not introduce unapproved instructions or architectural features.

Any proposed architectural change requires separate engineering authorization.

An experimental PPA improvement does not authorize a change to the approved ISA, functional architecture, or RTL baseline.

5.4 Tool and Library Identification

Record all applicable tools and versions:

- RTL simulation tools.
- Synthesis tools.
- Static timing analysis tools.
- Physical-design tools.
- Power estimation tools.
- Formal verification tools, when applicable.
- Physical verification tools.
- Parasitic extraction tools.
- Supporting scripts and dependencies.

Also record:

- ASAP7 PDK revision.
- Standard-cell library revision.
- Library model and configuration.
- Process corner definitions.
- Technology mapping files.
- Relevant rule decks.

Different tool versions must not be assumed to produce identical results.

5.5 Configuration Validation

Before execution, verify:

- Required input files exist.
- Library files are accessible.
- Technology mappings are valid.
- Timing constraints are available.
- Process corner definitions are identified.
- Voltage assumptions are documented.
- Temperature assumptions are documented.
- Tool configuration is complete.
- Dependencies are available.
- Required output directories are accessible.

An experiment with missing critical inputs must not enter execution.

If a required dependency is unavailable, document the condition and assign the appropriate execution and validation classifications.

6. Experimental Baseline

Every experiment must identify its reference configuration.

The baseline record must contain, as applicable:

1. Approved RTL revision.
2. Git commit hash.
3. Applicable ISA version.
4. ASAP7 PDK revision.
5. Standard-cell library and revision.
6. Process corner.
7. Voltage assumptions.
8. Temperature assumptions.
9. Clock constraints.
10. Synthesis constraints.
11. Physical-design constraints.
12. Tool names and versions.
13. Scripts and dependencies.
14. Relevant configuration files.

Results must be compared against an identifiable baseline.

A comparison is invalid when relevant configuration differences are omitted.

6.1 Official N200 Frequency Reference

The official N200 reference frequency remains:

75 MHz

The experimental frequency evaluation targets are:

Evaluation point| Frequency| Classification
Official reference| 75 MHz| Approved reference
Experimental point 1| 100 MHz| Research target
Experimental point 2| 150 MHz| Research target
Experimental point 3| 200 MHz| Research target
Experimental point 4| 250 MHz| Research target
Experimental point 5| 300 MHz| Research target

The experimental targets are not guaranteed operating frequencies.

The research must determine which targets satisfy the applicable timing constraints under the documented configurations and assumptions.

The official 75 MHz reference must not be changed automatically as a consequence of an experimental result.

Any proposed frequency specification change requires separate engineering evaluation and explicit approval.

6.2 Frequency Calculation

When frequency is derived from a measured or reported clock period, document the period and its measurement stage.

The conversion is:

[
f_{\mathrm{MHz}}=\frac{1000}{T_{\mathrm{ns}}}
]

The calculated frequency must not be represented as a measured operating frequency unless the measurement method actually supports that claim.

7. Experiment Lifecycle and Status Model

Execution status, engineering validation result, reproducibility classification, and metric availability are independent dimensions.

They must be recorded separately.

A single status field must not combine these different concepts.

7.1 Execution Status

Use only the following execution statuses:

Status| Definition
PLANNED| Research objective defined but not prepared for execution.
READY| Pre-execution requirements reviewed and satisfied.
IN_PROGRESS| Experiment execution is underway.
COMPLETED| Execution and required execution documentation have finished.

"COMPLETED" means that the execution activity has ended and its required records have been prepared.

It does not mean that the experiment has passed engineering validation.

7.2 Engineering Validation Result

Use only the following engineering validation results:

Result| Definition
NOT_EVALUATED| Acceptance criteria have not yet been evaluated.
PASS| Applicable acceptance criteria have been satisfied with supporting evidence.
FAIL| One or more applicable acceptance criteria have not been satisfied.
BLOCKED| An unresolved technical or external dependency prevents completion or evaluation.
NOT_APPLICABLE| The validation requirement does not apply, with documented justification.

A successful synthesis, simulation, or tool invocation does not automatically establish a PASS result.

A BLOCKED result requires a documented explanation of the blocking condition, its impact, and its disposition.

A NOT_APPLICABLE result requires a technical justification. It must not be used to conceal an unexecuted or failed experiment.

7.3 Reproducibility Classification

Use only the following reproducibility classifications:

Classification| Definition
REPRODUCIBLE| An independent rerun confirms results within predefined comparison criteria.
PARTIALLY_REPRODUCIBLE| The procedure or results can only be reconstructed in part, with documented limitations.
NOT_REPRODUCIBLE| The procedure or results cannot be reconstructed as required, or critical evidence is missing.
NOT_TESTED| No independent reproduction attempt has been performed.

Reproducibility must be evaluated independently of execution status and engineering validation.

A completed experiment is not automatically reproducible.

7.4 Metric Availability and Applicability

Individual metrics must use the following classifications where applicable:

Classification| Definition
NOT_MEASURED| The metric applies, but it has not been measured or calculated.
NOT_APPLICABLE| The metric does not apply to the experiment, with a documented reason.
NOT_AVAILABLE| The required data, model, tool capability, or measurement capability is unavailable.

These classifications apply to individual metrics and must not replace the experiment-level engineering validation result.

They are not numerical values.

Never replace a missing metric with zero or an inferred value.

7.5 Required Status Separation

Every experiment record must contain separate fields for:

- Execution Status.
- Engineering Validation Result.
- Reproducibility Classification.
- Individual Metric Availability, where applicable.

Example:

Field| Example value
Execution Status| COMPLETED
Engineering Validation Result| NOT_EVALUATED
Reproducibility Classification| NOT_TESTED
Critical Path Delay| NOT_MEASURED
DRC Result| NOT_APPLICABLE

This is an illustrative status combination, not a default result.

8. Standard Experiment Procedure

Every experiment must follow the steps below.

Step 1 — Define the Objective

Document:

- Experiment identifier.
- Research name.
- Research question.
- Technical objective.
- Expected engineering information.
- Relevant architectural component.
- Scope and limitations.
- Applicable acceptance criteria.

The objective must be sufficiently specific to permit an objective evaluation.

Step 2 — Establish Inputs

Identify all input files and their revisions.

Include applicable:

- RTL files.
- Constraints.
- Standard-cell libraries.
- PDK files.
- Configuration files.
- Scripts.
- Dependencies.
- Verification inputs.
- Reference data.

Step 3 — Validate the Environment

Verify:

- Tool availability.
- Tool versions.
- Library accessibility.
- Input integrity.
- Execution paths.
- Configuration validity.
- Dependencies.
- Required permissions.
- Output storage availability.

Record the environment validation result.

Step 4 — Review Acceptance Criteria

Acceptance criteria must be defined before execution.

They must be measurable, relevant to the research objective, and consistent with the approved research scope.

Do not introduce undocumented thresholds after execution to justify a PASS result.

Step 5 — Execute the Experiment

Execute the approved configuration.

Capture:

- Complete execution command or script.
- Start timestamp.
- Completion timestamp.
- Exit status.
- Standard output.
- Standard error.
- Tool-generated logs.
- Warnings.
- Errors.
- Relevant environment information.

Do not remove warnings or errors from the original execution record.

Step 6 — Collect Outputs

Preserve applicable outputs, including:

- Netlists.
- Synthesis reports.
- Timing reports.
- Area reports.
- Power reports.
- Physical-design reports.
- Verification reports.
- Parasitic extraction reports.
- Intermediate artifacts required for reproduction.

Preserve original tool-generated evidence whenever possible.

Step 7 — Verify Results

Compare the outputs against the predefined acceptance criteria.

Investigate:

- Unexpected results.
- Tool warnings.
- Execution errors.
- Incomplete reports.
- Configuration inconsistencies.
- Timing violations.
- Functional discrepancies.
- Unavailable metrics.

Step 8 — Review Evidence

Verify that the evidence is sufficient to support the engineering conclusion and to permit independent review.

Confirm that the required files, reports, configurations, and execution records are identifiable.

Step 9 — Assign Classifications

Assign the appropriate:

- Execution Status.
- Engineering Validation Result.
- Reproducibility Classification.
- Metric availability classifications.

Do not infer one classification from another.

Step 10 — Publish Documentation

Commit the experiment documentation and approved evidence to the N200 repository.

The commit must preserve traceability to the experiment identifier and source revision.

9. Required Experiment Record

Every experiment must maintain a structured record containing the following sections.

A. Identification

- Experiment ID.
- Experiment name.
- Research category.
- Protocol version.
- Architecture.
- Repository.
- Execution date.
- Execution attempt identifier.
- Responsible engineering owner.

B. Configuration

- Git commit hash.
- RTL revision.
- ISA version.
- ASAP7 revision.
- Standard-cell library and revision.
- Process corner.
- Voltage.
- Temperature.
- Clock period.
- Timing constraints.
- Synthesis constraints.
- Physical-design constraints, when applicable.
- Tool names and versions.
- Scripts and dependencies.

C. Execution

- Research objective.
- Input files.
- Dependencies.
- Execution commands.
- Environment details.
- Execution timestamps.
- Exit status.
- Standard output.
- Standard error.
- Warnings and errors.
- Generated artifacts.

D. Results

Record all applicable metrics, including:

- Standard cell area.
- Core area.
- Cell count.
- Critical path delay.
- Estimated maximum frequency.
- Setup slack.
- Hold slack.
- Dynamic power.
- Leakage power.
- Total power.
- Clock power.
- SRAM power.
- Energy per operation.
- Placement utilization.
- Routing congestion.
- Metal utilization.
- Wire delay.
- Timing violations.
- DRC results.
- LVS results.

Every metric must identify its value, unit, measurement or estimation method, and applicable measurement stage.

If a metric has not been obtained, use the appropriate availability classification and document the reason.

E. Verification

- Acceptance criteria.
- Verification method.
- Verification evidence.
- Engineering validation result.
- Reproducibility classification.
- Deviations.
- Unresolved issues.
- Limitations.

F. Conclusion

- Technical conclusion.
- Execution Status.
- Engineering Validation Result.
- Reproducibility Classification.
- Final disposition.
- Engineering reviewer.
- Review date.
- Approval record, when applicable.

Unavailable metrics must never be silently omitted when they are relevant to the experiment.

Estimated values must be clearly identified as estimates, including their estimation method and assumptions.

10. PPA Measurement Rules

All PPA results must identify their measurement stage and follow the authoritative definitions in:

"research/asap7/methodology/PPA_METRICS.md"

10.1 Area

Report standard-cell area and core area separately.

Do not confuse:

- Synthesized standard-cell area.
- Placed standard-cell area.
- Floorplanned core area.
- Routed implementation area.

Identify the applicable stage, tool, library, and configuration.

10.2 Timing

Record applicable:

- Clock period.
- Critical path delay.
- Setup slack.
- Hold slack.
- Timing violations.
- Timing constraints.
- Process corner.
- Voltage.
- Temperature.
- Parasitic assumptions.
- Analysis stage.

Every timing result must identify whether it is pre-layout, post-synthesis, post-placement, post-route, or another explicitly documented stage.

Do not present pre-layout timing as post-layout timing.

10.3 Power

Separate applicable:

- Dynamic power.
- Leakage power.
- Clock power.
- SRAM power.
- Total estimated power.

Document:

- Activity assumptions.
- Simulation activity files, when used.
- Voltage.
- Temperature.
- Operating conditions.
- Power estimation tool and version.
- Estimation stage.

Do not represent estimated power as measured silicon power.

10.4 Energy

Every energy-per-operation result must identify:

- The operation being evaluated.
- The number of operations.
- Measurement or estimation interval.
- Power model.
- Activity assumptions.
- Operating conditions.
- Calculation method.
- Unit.

Energy comparisons are invalid when operating assumptions differ unless an explicit normalization methodology is documented.

10.5 Physical Design

Report applicable:

- Floorplanning.
- Placement quality.
- Placement utilization.
- Routing completion.
- Congestion.
- Wire delay.
- Parasitic extraction.
- Cell density.
- Buffer insertion.
- DRC results.
- LVS results.

A synthesis result must never be presented as completed physical implementation.

A physical verification claim requires corresponding reports and identifiable design inputs.

11. Acceptance Criteria

Every experiment must define acceptance criteria before execution.

Acceptance criteria must be:

- Technically measurable.
- Relevant to the experiment objective.
- Consistent with the approved architecture.
- Supported by an identified verification method.
- Traceable to the experiment configuration.

Examples of required evidence:

Research type| Required acceptance evidence
Library characterization| Identified library, models, configuration, and characterization reports.
RTL synthesis| Successful synthesis, netlist, execution logs, and area report.
Logic optimization| Identifiable baseline, optimization configuration, and comparative reports.
Arithmetic| Functional verification and applicable implementation reports.
Register architecture| Functional and structural verification.
Memory| Applicable functional, structural, and characterization evidence.
Systolic arrays| Correctness evidence and applicable implementation reports.
Timing| Complete constraints, analysis configuration, and timing reports.
Power| Documented assumptions, activity information, and power reports.
Physical design| Applicable implementation, routing, DRC, and LVS evidence.
Reproducibility| Independent rerun and documented comparison against predefined criteria.

Numeric thresholds must be defined in the individual experiment specification or approved research plan.

No undocumented threshold may be introduced after execution to justify a PASS result.

A successful tool exit code alone is insufficient for acceptance.

11.1 PASS Requirements

An experiment may receive PASS only when:

1. Applicable acceptance criteria were defined before execution.
2. The required execution was completed.
3. The configuration is identifiable.
4. Required results and evidence are available.
5. Verification supports the stated conclusion.
6. Applicable reproducibility requirements have been evaluated.
7. The engineering review has been documented.

A PASS result applies only to the experiment scope, configuration, and evidence reviewed.

It does not automatically approve a new architecture, a different configuration, or a broader performance claim.

11.2 FAIL Requirements

Assign FAIL when one or more applicable acceptance criteria are not satisfied.

Document:

- Failed criterion.
- Observed result.
- Expected result.
- Supporting evidence.
- Failure stage.
- Known or suspected cause.
- Corrective action, if defined.

A failure must remain visible in the experiment history.

11.3 BLOCKED Requirements

Assign BLOCKED when an unresolved dependency prevents execution, verification, or evaluation.

Document:

- Blocking condition.
- Affected activity.
- Required dependency.
- Impact.
- Responsible action.
- Current disposition.

BLOCKED must not be used to conceal an observed failure.

12. Reproducibility Requirements

Every experiment must follow:

"research/asap7/methodology/REPRODUCIBILITY.md"

The reproducibility record must identify:

- Source commit.
- RTL revision.
- Tool versions.
- Library revisions.
- PDK revision.
- Constraints.
- Scripts.
- Environment configuration.
- Execution commands.
- Input artifacts.
- Output artifacts.
- Integrity information.
- Comparison criteria.

Where deterministic execution is supported, an independent rerun must produce equivalent results according to the predefined comparison criteria.

Where tools introduce nondeterminism, document:

- The source of nondeterminism.
- The expected variation.
- The comparison method.
- The observed variation.
- Its impact on the engineering conclusion.

Differences between repeated runs must be investigated when they affect the result or its interpretation.

A reproducibility classification must never be inferred from execution status alone.

A reproducibility claim requires evidence of the actual reproduction activity.

13. Failure Management

When an experiment fails:

1. Preserve the original logs.
2. Preserve generated artifacts.
3. Record the failure condition.
4. Identify the failing stage.
5. Identify the affected acceptance criteria.
6. Determine whether the cause is architectural, RTL-related, environmental, configuration-related, library-related, or tool-related.
7. Document corrective actions.
8. Execute a new controlled run after correction.
9. Maintain traceability to the original failed run.
10. Record the final engineering disposition.

Never overwrite failed evidence with successful results.

A corrected experiment must retain its original research identifier while distinguishing each execution attempt.

A failed experiment must not be silently converted to PASS.

A PASS after correction requires new supporting evidence, evaluation against the original or formally revised acceptance criteria, and documented engineering review.

Changes to acceptance criteria must be justified, versioned, and approved. They must not be used retroactively to conceal an unfavorable result.

14. Change Control

Changes affecting an experiment must be recorded and traceable.

Relevant changes include:

- RTL modifications.
- ISA or architecture proposals.
- Timing constraint changes.
- Synthesis constraint changes.
- PDK revisions.
- Library revisions.
- Tool upgrades.
- Voltage assumptions.
- Temperature assumptions.
- Clock configurations.
- Scripts.
- Dependencies.
- Physical-design configurations.
- Verification configurations.

When a change affects result comparability, identify the new configuration and explain the difference.

Approved baseline changes require separate explicit authorization.

Experimental improvements must not silently modify the official N200 architecture.

Any experiment using a modified RTL variant must identify:

- The original baseline.
- The modification.
- The reason for the modification.
- The affected files.
- The resulting commit.
- The expected impact.
- The approval status.

15. Evidence Management

All experiment evidence must be stored under the N200 ASAP7 research directory or in an explicitly documented external artifact-storage location.

Recommended organization:

research/
└── asap7/
    ├── README.md
    ├── methodology/
    │   ├── EXPERIMENT_PROTOCOL.md
    │   ├── PPA_METRICS.md
    │   └── REPRODUCIBILITY.md
    ├── shared/
    │   ├── libraries/
    │   ├── process_corners/
    │   ├── synthesis/
    │   └── verification/
    ├── n200/
    │   ├── logic/
    │   ├── registers/
    │   ├── arithmetic/
    │   ├── systolic/
    │   ├── timing/
    │   ├── power/
    │   └── physical_design/
    └── results/
        └── n200/

Evidence must be organized by experiment identifier and execution attempt.

Preserve original tool reports whenever possible.

Generated reports must not be edited to conceal:

- Warnings.
- Errors.
- Violations.
- Failed checks.
- Unfavorable results.
- Missing measurements.

Large generated artifacts may be stored outside Git when technically necessary.

In that case, record:

- Artifact identifier.
- Original filename.
- Storage location.
- File size, when available.
- Integrity hash.
- Creation date.
- Associated experiment and execution attempt.
- Retrieval procedure.

An external artifact is not considered traceable if its identity or retrieval location cannot be established.

16. Git and Version Control

All research documentation must be version-controlled.

Every result must be traceable to the corresponding source revision.

Git commits should identify the relevant experiment ID.

Recommended commit message format:

"research(asap7): document N200-XX experiment results"

For shared research:

"research(asap7): document SH-XX experiment results"

Methodology updates should identify the affected document and version.

For example:

"research(asap7): update experiment protocol to v2.0.0"

Changes to the approved architecture must not be bundled with ordinary experiment-result documentation.

Git history must preserve the distinction between:

- Approved baseline.
- Experimental modifications.
- Execution records.
- Verification evidence.
- Reproducibility evidence.
- Final research conclusions.

The committed files must remain consistent with the experiment records and referenced artifacts.

17. Engineering Review and Approval

An experiment can receive final PASS only after review of:

1. Research objective.
2. Configuration validity.
3. Source revision.
4. Execution logs.
5. Result completeness.
6. Acceptance criteria.
7. Verification evidence.
8. Reproducibility classification.
9. Documented limitations.
10. Final technical conclusion.

The approval record must identify:

- Reviewer.
- Decision.
- Review date.
- Experiment identifier.
- Execution attempt.
- Supporting evidence.
- Outstanding limitations, if any.

An experiment-level approval does not automatically establish program-level approval.

Program-level approval requires a separate audit of the complete N200 research inventory.

18. N200 Program Closure

The N200 ASAP7 research program can be closed only after all 70 authorized research lines have documented final dispositions.

Required closure conditions:

- All 12 shared research lines have documented execution and final dispositions.
- All 58 N200-specific research lines have documented execution and final dispositions.
- Required experiment evidence is preserved.
- Configurations and tool versions are traceable.
- Reproducibility has been evaluated.
- Failed items have formal dispositions.
- Blocked items have formal dispositions.
- NOT_APPLICABLE classifications have documented technical justification.
- Applicable acceptance criteria have been evaluated.
- PPA and timing conclusions have been audited.
- Applicable physical-design results have been reviewed.
- The consolidated final engineering report is complete.
- Explicit final engineering approval is recorded.

18.1 Closure Does Not Require Artificial PASS Results

Every research line must have a documented final disposition.

A research line does not automatically need to receive PASS to be included in the closure audit.

However:

- FAIL must remain FAIL unless a corrected and reviewed execution provides valid new evidence.
- BLOCKED must remain visible until its blocking condition is resolved or formally dispositioned.
- NOT_APPLICABLE requires technical justification and review.
- NOT_MEASURED and NOT_AVAILABLE must remain explicit metric classifications where applicable.
- Missing evidence must never be represented as successful validation.

A program closure decision must accurately describe all remaining limitations, failures, and unresolved conditions.

Formal closure must not be interpreted as proof that every experiment passed.

18.2 Final Research Report

The consolidated report must include:

- Program scope and methodology.
- The 70 research-line inventory.
- Experiment execution and validation summaries.
- Configuration and tool information.
- Synthesis results.
- Area results.
- Timing and frequency analysis.
- Power and energy estimates.
- Register and memory characterization.
- Arithmetic characterization.
- Systolic architecture results.
- Physical-design evidence, where available.
- Reproducibility results.
- Failed and blocked experiment dispositions.
- Measurement limitations.
- Final engineering conclusions.
- Explicit approval record.

The report must distinguish experimental evidence from assumptions, estimates, and unavailable data.

18.3 N300 Authorization Boundary

N300 ASAP7 research remains unauthorized until:

1. N200 completes its 70-line research scope.
2. N200 completes the required final verification.
3. The consolidated N200 report is reviewed.
4. Formal N200 engineering approval is recorded.

Only then may the independent N300 research phase begin.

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
9. Never substitute zero for a missing measurement.
10. Never classify an unavailable measurement as NOT_APPLICABLE without technical justification.
11. Never infer reproducibility from a successful original execution.
12. Never overwrite failed evidence with successful results.
13. Never transfer N200 results to N300 as proof of N300 correctness or performance.
14. Never begin N300 execution before formal N200 program closure and approval.
15. Never present predictive ASAP7 results as proof of commercial silicon performance.

20. Final Protocol Principle

Every ASAP7 result must be traceable, reproducible, technically justified, and independently reviewable.

The objective is not merely to execute 70 experiments.

The objective is to establish a complete, auditable, and defensible engineering evidence base for AINeuronX N200 AI-NATIVE while preserving its approved ISA v2.0.0, functional architecture, and official 75 MHz reference frequency.

All research conclusions must remain within the demonstrated capabilities and limitations of the available tools, models, libraries, configurations, and evidence.

The N200 ASAP7 research program must be completed and formally approved before the independent N300 AI-CONCURRENT ASAP7 research phase begins.
