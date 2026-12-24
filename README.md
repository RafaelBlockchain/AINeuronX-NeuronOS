# AINeuronX N200 AI-NATIVE
## AI-Native Virtual Accelerator Architecture and NeuronOS Runtime

**AINeuronX N200** is an AI-native computing architecture under active
architectural redesign and implementation.

The project combines:
- A programmable AI-native execution architecture.
- Scalar, vector and tensor processing subsystems.
- A 512-bit architectural vector model.
- Memory, DMA and NoC architecture.
- A software runtime and execution environment.
- RTL verification and architectural validation.
- ASAP7-based implementation research.

AINeuronX is developed in Colombia by **Rafael González Cortés**.

The N200 is being redesigned to establish a coherent architecture
for AI-native computation, with a complete software and hardware
execution model.

---

## Resumen en español

**AINeuronX N200 AI-NATIVE** es una arquitectura de computación
especializada en inteligencia artificial, actualmente en una fase
de rediseño arquitectónico y consolidación de implementación.

El proyecto integra:

- Arquitectura de ejecución AI-NATIVE.
- Procesamiento escalar, vectorial y tensorial.
- Modelo arquitectónico vectorial de 512 bits.
- Arquitectura de memoria.
- DMA y redes de interconexión NoC.
- Runtime y entorno de ejecución NeuronOS.
- Verificación funcional mediante simulación y CI.
- Investigación de implementación utilizando ASAP7.

El objetivo es construir una arquitectura coherente, verificable
y escalable para cargas de trabajo de inteligencia artificial.

---

# 1. Project Identity

| Attribute | Description |
|---|---|
| Project | AINeuronX |
| Architecture | N200 AI-NATIVE |
| Repository | AINeuronX-NeuronOS |
| Architecture generation | N200 |
| ISA target | N200 ISA v3.0.0 |
| Execution model | AI-native computing |
| Vector architecture | 512-bit |
| Vector register target | 32 × 512-bit |
| Research platform | ASAP7 v1.7 |
| Frequency objective | 300 MHz |
| Runtime | NeuronOS |
| Development status | Active redesign |

The 300 MHz frequency is a design objective, not an achieved
operating frequency.

The 512-bit vector architecture is an architectural requirement.
Its complete RTL implementation and end-to-end verification
remain engineering objectives.

---

# 2. Architectural Direction

The N200 redesign establishes a unified architectural direction.

The architecture must provide coherent execution across:

1. Scalar processing.
2. Vector processing.
3. Tensor processing.
4. Numeric formats.
5. Memory operations.
6. DMA transactions.
7. NoC communication.
8. Parallel and concurrent execution.
9. Scheduling and synchronization.
10. Architectural writeback and retirement.

The architecture must be defined before implementation details
are treated as normative.

No isolated RTL module is considered proof of complete
architectural functionality.

## 2.1 Architectural requirements

The redesign includes the following mandatory objectives:

- A complete 512-bit vector datapath.
- Thirty-two architectural vector registers.
- Vector masks and variable vector length.
- Defined numeric formats and arithmetic semantics.
- Functional tensor execution.
- Memory-backed operand loading.
- Functional DMA transactions.
- A coherent NoC and interconnect architecture.
- Concurrent execution and scheduling.
- Defined completion, synchronization and exception behavior.
- End-to-end verification.

## 2.2 Architectural hierarchy

The project follows a controlled document hierarchy:

**Level 1 — High-Level Architectural Requirements**

Defines the mandatory N200 architectural requirements.

**Level 2 — Detailed Master Architecture**

Defines the overall organization and engineering direction.

**Level 3 — Normative Subsystem Specifications**

Defines the detailed behavior of the ISA, scalar, vector, tensor,
numeric formats, memory, DMA, NoC, concurrency and runtime.

**Level 4 — Implementation Plans**

Translates architectural specifications into RTL and software
implementation structures.

**Level 5 — ASAP7 Research**

Defines technology qualification, implementation methodology,
physical research and PPA evaluation.

**Level 6 — Verification Evidence**

Provides traceable evidence through simulations, tests,
continuous integration and implementation reports.

---

# 3. N200 ISA

The project is transitioning from the historical N200 ISA v2.0.0
to the redesigned N200 ISA v3.0.0.

ISA v2.0.0 is retained as a historical reference.

ISA v3.0.0 is under development and must be reconciled with
the approved architectural requirements.

The new ISA must define:

- Instruction encoding.
- Architectural state.
- Scalar instruction behavior.
- Vector instruction behavior.
- Tensor instruction behavior.
- Numeric format semantics.
- Memory instructions.
- DMA operations.
- Synchronization.
- Exceptions.
- Execution and retirement behavior.
- Runtime and compiler interfaces.

No ISA v3 implementation may be declared conformant until
its specification and verification requirements are established.

---

# 4. Vector Processing Architecture

The N200 target architecture includes:

- 32 architectural vector registers.
- 512 bits per vector register.
- Variable vector length.
- Architectural mask registers.
- Defined lane behavior.
- Defined tail behavior.
- Vector arithmetic.
- Vector memory operations.
- Architectural writeback.

A 512-bit vector represents 64 bytes.

Physical memory banks do not need to be 512 bits wide.
Banking and segmentation are acceptable if they preserve
the architectural semantics and required data movement.

## Current engineering status

The existing RTL contains a small lane-based vector arithmetic
implementation.

The audited implementation uses default configurations
of four lanes and 16-bit operands.

It does not yet demonstrate the complete 32 × 512-bit
architectural vector register file and datapath.

The existing implementation is therefore a partial foundation,
not a completed N200 vector subsystem.

---

# 5. Tensor Processing Architecture

The N200 includes an existing systolic integer-compute prototype.

The audited implementation contains:

- Systolic processing elements.
- Signed integer multiplication.
- Integer accumulation.
- Operand propagation.
- Matrix input buffering.
- Systolic control.
- Small matrix multiplication verification.

The existing processing elements use a default configuration
of 16-bit operands and 32-bit accumulators.

An 8 × 8 systolic configuration is also present.

## Current engineering status

The existing systolic implementation is a reusable foundation.

However, the complete tensor architecture remains under redesign.

The following capabilities are not yet demonstrated end to end:

- Tensor instruction execution through ISA v3.
- Descriptor-based tensor execution.
- DMA-backed operand loading.
- Complete memory integration.
- Full numeric format support.
- Architectural tensor writeback.
- Tensor execution through the 3D network.
- Complete tensor retirement and exception handling.

The presence of a systolic array does not establish
a complete architectural tensor subsystem.

---

# 6. Numeric Architecture

The redesigned N200 must define and verify its supported
numeric formats.

The architectural evaluation includes:

- INT8.
- INT16.
- FP8 E4M3FN.
- FP8 E5M2.
- FP16.
- BF16.
- FP32 where required by the approved architecture.

The architecture must define:

- Operand conversion.
- Multiplication precision.
- Accumulator precision.
- Overflow behavior.
- Rounding.
- Saturation, if supported.
- Numeric exceptions.
- Deterministic accumulation behavior.

A numeric format is not considered implemented merely
because it appears in a document, descriptor or module name.

---

# 7. Memory Architecture

The memory subsystem is being redesigned to support
the complete N200 execution architecture.

Its architectural responsibilities include:

- Address-space definition.
- Memory hierarchy.
- Bank organization.
- Parallel access.
- Arbitration.
- Transaction interfaces.
- Backpressure.
- Address and alignment validation.
- Error reporting.
- Memory ordering.
- Synchronization.
- Vector transfers of 64 bytes.
- Tensor operand loading.
- Architectural writeback.

The physical bank width and number of banks remain
implementation decisions subject to architectural analysis.

The memory subsystem must support complete vector and
tensor semantics without imposing unnecessary restrictions
on the physical memory organization.

---

# 8. DMA Architecture

The existing DMA implementations have not demonstrated
a complete canonical data-transfer engine.

The redesigned DMA architecture must establish:

- Real memory read transactions.
- Real memory write transactions.
- Descriptor validation.
- Transfer length handling.
- Address validation.
- Transfer segmentation.
- Transaction identification.
- Arbitration.
- Backpressure.
- Error reporting.
- Completion signaling.
- Memory visibility and synchronization.
- Integration with tensor and vector execution.

Historical DMA descriptors are retained for reference.
They do not establish a functional DMA implementation
or define the new ISA v3 contract.

---

# 9. NoC and Interconnect

The N200 architecture requires a coherent communication
system between compute, memory and execution subsystems.

The redesigned NoC must define:

- Topology.
- Routing.
- Transaction interfaces.
- Flow control.
- Arbitration.
- Congestion handling.
- Backpressure.
- Error handling.
- Completion semantics.
- Integration with DMA.
- Integration with tensor and vector execution.

Existing NoC modules require architectural and integration
verification before they can be considered part of the
canonical N200 implementation.

---

# 10. Parallel and Concurrent Execution

The N200 redesign must establish a coherent execution
and scheduling model.

The architecture must define:

- Execution contexts.
- Operation dependencies.
- Resource allocation.
- Scalar/vector/tensor coordination.
- Memory dependencies.
- Concurrent operations.
- Arbitration.
- Synchronization.
- Completion tracking.
- Exceptions and recovery.

The scheduler must coordinate actual subsystem resources.
A control signal or isolated state machine does not prove
architectural concurrency.

---

# 11. NeuronOS Runtime

NeuronOS is the software runtime associated with the
AINeuronX architecture.

Its purpose is to provide the software execution layer
for N200-compatible workloads.

The runtime development includes:

- Execution management.
- Runtime configuration.
- Command handling.
- Resource coordination.
- Execution interfaces.
- Local deployment.
- Integration with the N200 architecture.

The N200 Virtual Download product direction is based on
a downloadable runtime that can execute locally on compatible
computers and servers.

The product is a software-delivered virtual accelerator.
It must not be confused with a claim that a physical N200 ASIC
has already been fabricated.

Runtime functionality and architectural hardware conformance
must be validated independently.

---

# 12. ASAP7 Research Platform

ASAP7 v1.7 is the active predictive technology research
platform for the N200 redesign.

The research direction includes:

- PDK provenance.
- Technology and library qualification.
- RTL readiness.
- Timing constraints.
- Synthesis methodology.
- Physical implementation methodology.
- Timing analysis.
- Area evaluation.
- Power evaluation.
- Reproducibility.
- PPA reporting.

ASAP7 is a predictive research platform.

Results obtained using ASAP7 must not be represented as
proof of commercial silicon fabrication or production readiness.

## Frequency objective

The N200 design objective is 300 MHz.

The corresponding nominal clock period is approximately
3.333333 ns.

This is a target for future implementation and timing
evaluation, not an achieved result.

## Synthesis authorization

**SYNTHESIS IS NOT APPROVED.**

Synthesis and physical implementation must remain blocked
until the required architectural, implementation and
qualification conditions have been satisfied and explicit
authorization has been granted.

---

# 13. Verification and Continuous Integration

Verification is a mandatory part of N200 development.

The project uses RTL simulation, structural checks,
testbenches and GitHub Actions.

The existing `Golden Check N200` workflow includes:

- RTL compute simulation.
- Vector arithmetic checks.
- Small integer tensor computation.
- Yosys structural validation.

Existing tests provide useful evidence for the specific
configurations they exercise.

They do not establish complete architectural conformance.

## Verification requirements

Future verification must include:

- ISA differential conformance.
- Scalar architectural tests.
- Full-width vector tests.
- Vector register-file tests.
- Mask and tail behavior.
- Numeric format tests.
- General tensor matrix multiplication.
- Accumulator boundary tests.
- Memory transaction tests.
- DMA transfer tests.
- NoC integration tests.
- Concurrency tests.
- Backpressure tests.
- Exception and synchronization tests.
- End-to-end runtime execution.
- Reproducible performance evaluation.

Every result must be traceable to the source revision,
specification version, test environment and acceptance criteria.

A successful simulation proves only the behavior actually tested.

A structural synthesis check does not establish physical
timing closure.

---

# 14. Current Engineering Status

The N200 is in an active architectural redesign phase.

The following table distinguishes existing foundations
from capabilities that remain incomplete.

| Subsystem | Current status |
|---|---|
| Architectural governance | Approved baseline |
| High-level requirements | Approved baseline |
| Detailed master architecture | Active |
| ISA v3.0.0 | Under development |
| Scalar architecture | Requires consolidation |
| Vector architecture | Redesign required |
| Tensor architecture | Redesign required |
| Numeric architecture | Requires specification |
| Memory architecture | Redesign required |
| DMA architecture | Redesign required |
| NoC architecture | Requires consolidation |
| Concurrent execution | Requires architectural definition |
| NeuronOS runtime | Active development |
| ASAP7 research | Active preparation |
| 300 MHz timing closure | Not demonstrated |
| Full 512-bit execution | Not verified |
| Complete end-to-end conformance | Not achieved |
| Synthesis authorization | Not approved |

These statuses describe the engineering state and must
not be interpreted as commercial performance claims.

---

# 15. Architectural Documentation

The principal architecture documents are:

## Governance

`Docs/architecture/N200_ARCHITECTURE_DOCUMENT_HIERARCHY_AND_GOVERNANCE.md`

Defines document authority, architectural hierarchy,
change control and historical preservation.

## High-Level Requirements

`Docs/architecture/N200_HIGH_LEVEL_AI_NATIVE_ARCHITECTURE_REQUIREMENTS.md`

Defines the approved high-level architectural requirements.

## Master Architecture

`Docs/architecture/N200_AI_NATIVE_300_MASTER_ARCHITECTURE.md`

Defines the detailed N200 architectural organization.

## RTL Consolidation

`Docs/architecture/N200_RTL_ARCHITECTURE_CONSOLIDATION_PLAN.md`

Defines the RTL consolidation and integration direction.

## Historical ISA

`Docs/architecture/N200_ISA_SPEC.md`

Retained as the historical N200 ISA v2.0.0 reference.

It is not the normative authority for ISA v3.0.0.

## Tensor Audit

`Docs/architecture/N200_TENSOR_AND_SYSTOLIC_SUBSYSTEM_AUDIT.md`

Records the current tensor and systolic subsystem findings.

## Tensor and DMA Descriptor History

`Docs/architecture/N200_TENSOR_DMA_DESCRIPTOR_SPEC.md`

Historical descriptor contract associated with ISA v2.0.0.

## ASAP7 Master Plan

`N200-ASAP7/docs/architecture/N200_ASAP7_MASTER_PLAN.md`

Defines the N200 ASAP7 research direction.

---

# 16. Engineering Principles

The following principles govern N200 development:

1. Architectural requirements precede implementation.
2. Specifications must have clear authority.
3. Historical documents must remain traceable.
4. RTL must implement defined architectural behavior.
5. Interfaces must be verified end to end.
6. Functional claims require reproducible evidence.
7. Performance claims require measured evidence.
8. Physical implementation claims require physical evidence.
9. Incomplete modules must not be presented as complete.
10. Synthesis requires explicit authorization.
11. Changes must be audited against the actual repository.
12. Verification must be linked to exact source revisions.

The project prioritizes correctness, consistency,
reproducibility and long-term architectural integrity.

---

# 17. Development Workflow

The primary engineering environment is GitHub.

The development workflow is based on:

1. Recovering the current repository files.
2. Auditing the actual source.
3. Reviewing architectural consistency.
4. Preparing complete document or implementation updates.
5. Publishing reviewed changes.
6. Executing GitHub Actions.
7. Inspecting test results.
8. Recording verified evidence.
9. Continuing to the next subsystem.

GitHub Actions is the primary automated verification
environment whenever the required checks can be performed
there.

No implementation is considered verified merely because
its source code has been published.

---

# 18. Project Objective

The N200 objective is to establish a complete AI-native
computing architecture with coherent scalar, vector,
tensor, memory, DMA, NoC and concurrent execution systems.

The architecture must provide a verifiable software-to-hardware
execution path.

The N200 Virtual Download product direction extends this
work into a locally deployable software runtime for compatible
computers and servers.

The long-term objective is an architecture that can be
specified, implemented, verified, distributed and evaluated
through reproducible engineering evidence.

---

# 19. Project Status Notice

AINeuronX N200 is under active development.

Architectural requirements, RTL implementation, runtime
integration and physical research have different maturity
levels.

The repository may contain historical implementations,
experimental modules, prototypes, incomplete components
and active redesign work.

Their presence does not imply that every subsystem is
complete or architecturally conformant.

All capability and performance claims must be supported
by the corresponding implementation and verification evidence.

---

# AINeuronX N200 AI-NATIVE

**Architecture first. Verified implementation. Reproducible evidence.**

Developed in Colombia.
