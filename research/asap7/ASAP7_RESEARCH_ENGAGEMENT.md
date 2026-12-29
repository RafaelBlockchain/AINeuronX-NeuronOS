AINeuronX N200 AI-NATIVE — ASAP7 Research Engagement

Document status: Public research and technical engagement statement
Program: AINeuronX N200 AI-NATIVE
Repository: https://github.com/RafaelBlockchain/AINeuronX-NeuronOS
Research platform: ASAP7 v1.7 predictive PDK
Origin: Colombia
Last reviewed: 2026-12-29

---

1. Purpose

This document introduces the AINeuronX N200 AI-NATIVE research program and explains how the project uses the ASAP7 predictive process design kit (PDK) as an experimental technology platform.

It is intended to make the project's scope, methodology, current engineering status, limitations, and interest in technical exchange clear to researchers, educators, EDA practitioners, and the broader open hardware community.

This is a public technical statement. It is not a claim of endorsement, partnership, review, or recognition by the developers or maintainers of ASAP7.

2. Who We Are

AINeuronX is an independent computing-architecture and software research and development initiative based in Colombia. The N200 AI-NATIVE program is developing an AI-oriented execution architecture together with its software runtime, NeuronOS.

The project is maintained in the public repository:

- Project: AINeuronX N200 AI-NATIVE
- Repository: https://github.com/RafaelBlockchain/AINeuronX-NeuronOS
- Architecture: N200 AI-NATIVE
- Software environment: NeuronOS
- Research focus: AI-oriented scalar, vector, tensor, memory, data-movement, interconnect, and concurrent execution architecture.

The project is being developed independently. Its public repository is the primary location for architecture documents, implementation work, verification workflows, and research records.

3. Why ASAP7

ASAP7 is a predictive 7 nm-class FinFET process design kit developed at Arizona State University in collaboration with ARM Research for academic and research use. The official ASAP7 project describes it as a predictive research aid and explicitly cautions that designs produced with it are not manufacturable.

AINeuronX uses ASAP7 v1.7 because a documented predictive technology platform can support controlled exploration of implementation trade-offs, standard-cell mapping, timing constraints, area estimation, power-analysis methodology, and reproducible physical-design experiments.

The project recognizes the work of the researchers and contributors who developed and maintain the ASAP7 ecosystem. The use of ASAP7 is an application of publicly available research infrastructure; it does not imply a direct relationship with its originating institutions or contributors.

4. How AINeuronX Uses ASAP7

ASAP7 is the active predictive technology research platform for the N200 program. The intended research process is staged and evidence-driven:

1. Establish architectural and ISA requirements before implementation claims are made.
2. Qualify the PDK, libraries, toolchain, constraints, and source inputs.
3. Assess RTL readiness and structural consistency.
4. Define controlled experiments with explicit acceptance criteria.
5. Preserve source revisions, configurations, logs, reports, and checksums.
6. Classify execution, engineering validation, reproducibility, metric availability, and authorization independently.
7. Report measured, calculated, estimated, and unavailable metrics distinctly.
8. Retain evidence so that experiments can be audited and independently reproduced where possible.

The current methodology and supporting records are maintained in the repository:

- "ASAP7 experiment protocol" (methodology/EXPERIMENT_PROTOCOL.md)
- "PPA metrics and reporting" (methodology/PPA_METRICS.md)
- "Reproducibility methodology" (methodology/REPRODUCIBILITY.md)

These documents define the research process; their existence must not be interpreted as proof that every experiment or implementation stage has been completed.

5. N200 Architecture Under Research

The N200 architecture is being redesigned as a coherent AI-native computing system. Its architectural objectives include:

- Scalar execution.
- A 512-bit vector architecture with 32 architectural vector registers.
- Vector masks, variable vector length, and defined lane and tail behavior.
- Tensor and systolic computation.
- Defined numeric formats and arithmetic semantics.
- Memory-backed operand delivery and architectural writeback.
- Functional DMA transactions.
- NoC and interconnect communication.
- Parallel and concurrent execution, synchronization, and exception handling.
- A software execution environment through NeuronOS.

These are architectural objectives and engineering requirements, not a declaration that every subsystem is already implemented or verified. The repository's architecture documents and verification evidence define the current state of each subsystem.

6. Research Questions and Evaluation Objectives

The ASAP7 research program is intended to help evaluate implementation feasibility and trade-offs for the N200 architecture. Areas of investigation include:

- Standard-cell area and cell utilization.
- Critical-path delay and timing constraints.
- Power estimation and measurement methodology.
- Interconnect and routing effects.
- Datapath organization and implementation cost.
- Memory, vector, and tensor subsystem integration.
- Reproducibility across controlled tool and configuration environments.
- The relationship between architectural requirements and physical implementation evidence.

The N200 program has a 300 MHz design objective (nominal period approximately 3.333 ns). This is a target for future evaluation, not an achieved or guaranteed operating frequency.

The architectural requirement for 512-bit vector execution must likewise be distinguished from a verified full-width RTL datapath, physical implementation, or end-to-end conformance result.

7. Research Integrity, Limitations, and Authorization

ASAP7 is a predictive academic/research PDK, not a production-qualified foundry process. Results obtained with it are technology-model-based research outputs. They do not establish commercial manufacturability, production yield, tape-out readiness, or guaranteed silicon performance.

AINeuronX therefore commits to the following distinctions:

- Architectural requirement is not the same as implemented functionality.
- RTL simulation is not physical timing closure.
- Synthesis results are not routed physical-design results.
- Estimated power is not measured silicon power.
- Predictive PDK results are not commercial silicon specifications.
- A successful CI workflow proves only the checks actually executed.
- A virtual software runtime is a separate product from a physical ASIC implementation.

Synthesis and physical implementation are not currently authorized for execution in the N200 program. Any future execution of restricted stages requires completion of the applicable qualification gates and explicit, scope-specific authorization from the project owner. This statement does not grant such authorization.

8. Independent Project Status and Relationship Disclaimer

AINeuronX is an independent project. It is not affiliated with, endorsed by, sponsored by, or officially associated with Arizona State University (ASU), ARM/Arm, or the ASAP7 maintainers.

References to ASU, Arm, ASAP7, and related publications identify the origin and technical basis of the research platform. They must not be interpreted as evidence that those organizations or their personnel know of, review, approve, or participate in AINeuronX.

No collaboration, institutional recognition, or technical validation is claimed unless it is separately and publicly documented by the relevant parties.

9. Invitation to Technical Exchange

AINeuronX welcomes technically substantive discussion, corrections, and suggestions concerning:

- Correct use and interpretation of ASAP7 v1.7.
- PDK and standard-cell library qualification.
- Reproducible open-source implementation flows.
- RTL readiness and physical-design methodology.
- Timing, area, power, and routing evaluation.
- Research reporting and evidence quality.

The public GitHub repository is the project's contact and discussion point. Issues and repository discussions, where enabled, can be used to raise technical questions or propose improvements:

https://github.com/RafaelBlockchain/AINeuronX-NeuronOS

Any future exchange will be represented accurately and will not be described as institutional endorsement unless explicitly authorized by the relevant institution.

10. Acknowledgment and References

AINeuronX acknowledges the research contributions of the Arizona State University and ARM Research teams, as well as the broader contributors to the ASAP7 PDK and its open implementation ecosystem.

Primary references:

1. L. T. Clark, V. Vashishtha, L. Shifren, A. Gujja, S. Sinha, B. Cline, C. Ramamurthy, and G. Yeric, “ASAP7: A 7-nm FinFET Predictive Process Design Kit,” Microelectronics Journal, vol. 53, pp. 105–115, July 2016. https://doi.org/10.1016/j.mejo.2016.04.006
2. Arizona State University, ASAP: Arizona State Predictive PDK, official project information and current PDK details: https://asap.asu.edu/
3. The OpenROAD Project, ASAP7 PDK and Cell Libraries, version and repository documentation: https://github.com/The-OpenROAD-Project/asap7

Users of ASAP7 should consult the official project documentation and applicable license terms, and cite the originating publication in technical work as requested by the PDK maintainers.

---

AINeuronX N200 AI-NATIVE
Independent architecture research. Predictive technology evaluation. Reproducible engineering evidence.
