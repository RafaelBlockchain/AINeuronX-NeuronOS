# N200 ISA V3.0.0 SPECIFICATION

- Document ID: `N200-ISA-V3-SPEC-001`
- Document Version: `0.19.0`
- Architecture: AINeuronX N200 AI-NATIVE
- ISA Version: `3.0.0`
- Status: `PROPOSED — ARCHITECTURAL BASELINE; ENCODING AND SEMANTIC CLOSURE PENDING`
- Architecture Level: LEVEL 3 — NORMATIVE ISA SPECIFICATION (PROPOSED)
- Parent Governance: `Docs/architecture/N200_ARCHITECTURE_DOCUMENT_HIERARCHY_AND_GOVERNANCE.md`
- Parent Requirements: `Docs/architecture/N200_HIGH_LEVEL_AI_NATIVE_ARCHITECTURE_REQUIREMENTS.md`
- Parent Architecture: `Docs/architecture/N200_AI_NATIVE_300_MASTER_ARCHITECTURE.md`
- Numeric Authority: `Docs/architecture/N200_NUMERIC_ARCHITECTURE_SPEC.md`
- Historical ISA: `Docs/architecture/N200_ISA_SPEC.md` — v2.0.0
- Target Implementation Platform: ASAP7 v1.7
- Target Frequency: 300 MHz — NOT YET ACHIEVED
- Synthesis Authorization: NOT APPROVED

---

## 1. PURPOSE

This document establishes the proposed architectural instruction set specification for the AINeuronX N200 AI-NATIVE processor.

N200 ISA v3.0.0 defines the architectural contract between:

- Software and hardware.
- Compiler and execution architecture.
- Emulator and RTL implementation.
- Scalar execution.
- Vector execution.
- Tensor execution.
- Memory and data movement.
- DMA and NoC subsystems.
- Parallel and concurrent execution.
- Synchronization and exception handling.

The ISA shall define what an instruction means independently of the internal microarchitecture used to execute it.

The specification shall establish one authoritative definition for:

- Instruction representation.
- Instruction formats.
- Opcode and domain allocation.
- Architectural registers.
- Operand interpretation.
- Execution semantics.
- Result generation.
- Memory access semantics.
- Execution ordering.
- Synchronization.
- Exceptions.
- Completion and retirement.
- Reserved and illegal instruction behavior.

The objective is to establish a coherent AI-native instruction architecture capable of supporting the complete N200 architectural requirements.

This document is a proposed ISA specification. Its publication does not establish implementation or conformance.

### 1.1 Architectural Objectives

The N200 ISA shall support:

1. General-purpose scalar computation.
2. Full 512-bit vector processing.
3. Tensor and matrix operations.
4. AI-oriented numerical formats.
5. Explicit memory operations.
6. Functional DMA operations.
7. Concurrent execution.
8. Deterministic synchronization.
9. Architectural exception handling.
10. Precise instruction completion and retirement.
11. Compiler and emulator interoperability.
12. Future architectural extensibility.

### 1.2 Architectural Independence

Instruction semantics shall not depend on undocumented implementation behavior.

The same legal instruction and architectural input state must produce the same architecturally specified result across conforming implementations.

Microarchitectural differences are permitted only when they preserve the ISA contract.

---

## 2. DOCUMENT AUTHORITY AND GOVERNANCE

### 2.1 Authority Hierarchy

This specification shall follow the authority hierarchy established by:

"Docs/architecture/N200_ARCHITECTURE_DOCUMENT_HIERARCHY_AND_GOVERNANCE.md"

The N200 architectural document hierarchy is organized as follows:

Level 1 — Architectural Requirements

"Docs/architecture/N200_HIGH_LEVEL_AI_NATIVE_ARCHITECTURE_REQUIREMENTS.md"

Defines the mandatory architectural requirements, capabilities, constraints, and acceptance objectives for N200.

Level 2 — Master Architecture

"Docs/architecture/N200_AI_NATIVE_300_MASTER_ARCHITECTURE.md"

Defines the approved high-level architectural organization, subsystem responsibilities, architectural boundaries, and system-level design intent.

Level 3 — Normative Architectural Specifications

Level 3 contains complementary specifications with distinct areas of authority:

- Numeric Architecture Specification: defines numeric formats, arithmetic behavior, precision, rounding, overflow, exceptional values, and numeric operation profiles.
- ISA v3 Specification: defines architectural instruction behavior, instruction encoding, architectural state, instruction semantics, and software-visible execution contracts.
- Subsystem Architecture Specifications: define the normative architectural contracts for their respective subsystems, including vector processing, tensor processing, memory, DMA, NoC, and parallel and concurrent execution.

These Level 3 specifications are peers within the document hierarchy. Their authority is determined by their respective architectural scope. None may silently override another specification outside its defined scope.

Where two or more Level 3 specifications share an architectural boundary, their interfaces and shared behavior must be explicitly coordinated and mutually consistent.

Level 4 — Implementation

Contains RTL, runtime, firmware, compiler, emulator, and other implementation artifacts.

Implementations shall conform to the applicable approved Level 1, Level 2, and Level 3 architectural requirements and specifications.

An implementation does not establish or modify normative architectural behavior merely by implementing it.

Level 5 — Technology and Physical Design

Contains technology-specific implementation, synthesis, timing, physical-design, and PPA activities, subject to the applicable qualification and authorization gates.

Level 6 — Verification and Evidence

Contains verification plans, testbenches, conformance results, qualification reports, reproducibility records, and evidence supporting architectural and implementation claims.

Verification evidence demonstrates compliance; it does not independently redefine architectural requirements.

Historical audits, legacy specifications, superseded documents, and exploratory research are informative unless explicitly promoted through the governance process. They shall not be treated as current normative authority merely because they remain in the repository.

The ISA specification shall:

1. Conform to Level 1 architectural requirements.
2. Conform to Level 2 master architecture decisions.
3. Coordinate with the Numeric Architecture Specification and all applicable Level 3 subsystem specifications.
4. Define instruction-level contracts without silently inventing or overriding subsystem behavior.
5. Identify unresolved cross-specification dependencies explicitly.
6. Avoid treating proposed, pending, or unverified behavior as approved normative behavior.

If a conflict is identified, it shall be recorded and resolved through the document governance process. No implementation, historical document, or lower-level artifact may silently override an applicable higher-level architectural requirement or an approved specification within its authority scope.

### 2.2 Relationship with Numeric Architecture

The numeric architecture is defined by:

`Docs/architecture/N200_NUMERIC_ARCHITECTURE_SPEC.md`

The ISA shall reference approved numeric operation profiles.

The ISA shall not independently redefine:

- Floating-point encoding.
- Integer overflow policy.
- Floating-point rounding.
- Accumulator precision.
- NaN behavior.
- Subnormal handling.
- Numeric conversion semantics.

Where a numeric decision remains pending, the ISA shall identify the dependency and shall not silently assume an implementation-specific behavior.

### 2.3 Relationship with Subsystem Specifications

The ISA establishes the architectural instruction contract.

Subsystem specifications shall define the detailed architectural behavior of their respective execution domains.

These include:

- Scalar architecture.
- Vector architecture.
- Tensor architecture.
- Memory architecture.
- DMA architecture.
- NoC and interconnect.
- Parallel and concurrent execution.
- Exception, synchronization and control.

Subsystem documents shall not independently allocate conflicting instruction encodings.

### 2.4 Historical ISA v2.0.0

N200 ISA v2.0.0 is historical.

Its instruction formats, opcode allocations, descriptors and implementation assumptions shall not constrain the redesign.

The following documents remain historical references:

- `Docs/architecture/N200_ISA_SPEC.md`
- `Docs/architecture/N200_ISA_INSTRUCTION_MATRIX.md`

They shall not be modified to represent ISA v3.0.0.

Compatibility with v2.0.0 shall be evaluated explicitly. It shall never be assumed from matching instruction names or register identifiers.

### 2.5 Normative Language and Architectural Classification

The following normative terms apply:

- MUST: mandatory architectural requirement.
- MUST NOT: prohibited architectural behavior.
- SHOULD: recommended behavior unless a justified exception is documented.
- MAY: permitted optional behavior.

The following architectural classification terms apply:

- REQUIRED: a capability or behavior mandated by an applicable governing requirement or an explicitly approved architectural decision.
- REQUIRED CAPABILITY: an architectural capability that the subsystem must provide. Its instruction forms, interfaces, implementation and verification may remain pending.
- CANDIDATE: a design option under evaluation. Candidate status does not establish a requirement or architectural approval.
- PROPOSED: a documented solution or architectural definition awaiting review and explicit approval.
- PENDING: a decision or technical question that has not received explicit architectural approval.

These classifications are not interchangeable.

A REQUIRED CAPABILITY does not mean that its instruction encoding or detailed semantics have been approved.

A CANDIDATE does not become a requirement merely by appearing in an instruction inventory.

A PROPOSED definition does not become normative until explicitly approved.

A PENDING decision must not be interpreted as resolved, approved, implemented or verified.

Only an explicitly authorized APPROVED decision establishes an approved architectural decision.

Implementation and verification status must be recorded separately from architectural approval.

---

## 3. ISA ARCHITECTURAL PRINCIPLES

### 3.1 Explicit Semantics

Every instruction shall have a complete architectural definition.

Its specification shall identify:

- Purpose.
- Instruction format.
- Opcode and domain.
- Operand sources.
- Destination.
- Operand interpretation.
- Execution behavior.
- Result behavior.
- Architectural state changes.
- Exceptions.
- Completion semantics.
- Verification requirements.

No instruction shall be considered fully specified if any architecturally observable behavior remains ambiguous.

### 3.2 Deterministic Behavior

Every legal instruction shall have deterministic architectural semantics.

Implementations shall not introduce undocumented differences in:

- Operand interpretation.
- Arithmetic precision.
- Register updates.
- Memory effects.
- Exceptions.
- Synchronization.
- Retirement.

### 3.3 AI-Native Execution

The ISA shall treat scalar, vector and tensor processing as first-class architectural capabilities.

Tensor and vector instructions shall not be modeled merely as optional extensions to scalar execution.

The architecture shall permit independent execution where dependencies and resource constraints allow it.

### 3.4 Explicit State Transitions

Every instruction shall define which architectural state elements it reads and writes.

Architectural state changes shall be precise and verifiable.

Instructions shall not modify unspecified architectural state.

### 3.5 Explicit Dependencies

Instruction dependencies shall be defined at the architectural level.

Implementations may use different internal scheduling and execution mechanisms, but shall preserve required ordering and visibility.

### 3.6 Extensibility

The ISA shall reserve a controlled mechanism for future instruction extensions.

Reserved encodings shall have deterministic legality behavior.

Future extensions shall not reinterpret existing approved instructions without an explicit ISA versioning and compatibility process.

---

## 4. ARCHITECTURAL REGISTER MODEL

### 4.1 Register Architecture

The N200 architectural register baseline is:

| Register class | Count | Width | Total storage |
|---|---:|---:|---:|
| Scalar registers | 32 | 32 bits | 1,024 bits |
| Vector registers | 32 | 512 bits | 16,384 bits |
| Tensor registers | 32 | 64 bits | 2,048 bits |
| DMA registers | 32 | 64 bits | 2,048 bits |
| Vector mask registers | 8 | 64 bits | 512 bits |

The table establishes the architectural redesign baseline.

It does not establish that every register class has already been implemented or that every register class must be directly accessible through identical instruction formats.

The access mechanisms and legal instruction operands shall be defined in the relevant ISA sections.

### 4.2 Scalar Register File

The scalar register file (SRF) shall contain:

- 32 architectural registers.
- 32 bits per register.
- Register identifiers R0–R31.

The current architectural baseline specifies:

- No permanently reserved zero register.
- Two source operands and one destination for ordinary binary arithmetic instructions unless an instruction explicitly defines another form.
- Source operands are read before destination writeback.
- Source/destination aliasing is permitted unless an instruction explicitly prohibits it.
- Modular integer arithmetic remains subject to the approved numeric operation profile.

The reset values of scalar registers are undefined unless an explicit architectural reset requirement is approved.

### 4.3 Vector Register File

The vector register file (VRF) shall contain:

- 32 architectural registers.
- 512 bits per register.
- Register identifiers V0–V31.
- 64 bytes per register.

The architectural vector register width is fixed at 512 bits.

The physical implementation may use multiple banks, lanes, segments or internal datapaths, provided that complete architectural 512-bit behavior is preserved.

The following baseline rules apply:

- Lane zero occupies the least significant element position.
- Elements are packed in little-endian order.
- Lane organization depends on the active element format.
- Source/destination aliasing is permitted unless an instruction defines otherwise.
- Inactive masked lanes preserve their destination elements unless explicitly specified otherwise.

The reset values of vector registers are undefined unless an explicit architectural reset requirement is approved.

### 4.4 Vector Mask Registers

The mask register file (MRF) shall contain:

- Eight architectural mask registers.
- 64 bits per register.
- Register identifiers M0–M7.

Each mask bit corresponds to an architectural vector lane position.

Mask interpretation shall be coordinated with the active element format and VLEN.

The exact mapping between mask bits, active lanes, tail elements and each vector instruction shall be defined explicitly.

Masked-off destination elements shall be preserved unless an instruction explicitly defines another behavior.

### 4.5 Tensor Registers

The master architecture establishes a candidate tensor register organization of:

- 32 registers.
- 64 bits per register.

The final tensor register semantics, operand access rules, descriptor interaction and writeback behavior shall be coordinated with the Tensor Architecture Specification.

This document does not assume that a 64-bit tensor register can directly represent every tensor operand or result.

### 4.6 DMA Registers

The master architecture establishes a candidate DMA register organization of:

- 32 registers.
- 64 bits per register.

The final DMA register semantics shall be coordinated with the DMA Architecture and Descriptor Specification.

DMA register access shall not be confused with actual data movement.

A DMA instruction shall not be considered architecturally complete merely because a descriptor or command has been written.

---

## 5. VECTOR LENGTH ARCHITECTURAL STATE

### 5.1 VLEN Register

The N200 architectural baseline defines one shared vector-length state element.

Its properties are:

- Width: 7 bits.
- Architectural range: 0–64.
- Maximum architectural vector capacity: 64 elements.
- Scope: shared architectural vector-length state.

The value represents the active vector length in elements, not bytes.

### 5.2 Format-Dependent Capacity

The maximum number of elements depends on the active element width.

| Element format | Width | Maximum lanes |
|---|---:|---:|
| INT8 | 8 bits | 64 |
| FP8 E4M3FN | 8 bits | 64 |
| FP8 E5M2 | 8 bits | 64 |
| INT16 | 16 bits | 32 |
| FP16 | 16 bits | 32 |
| BF16 | 16 bits | 32 |
| FP32 | 32 bits | 16 |

An instruction shall not access lanes beyond the capacity of the selected element format.


### 5.3 VLEN Validation

VLEN shall be validated against the architectural range and the
element capacity of each vector instruction.

The global architectural range is:

`0 <= VLEN <= 64`

A VSETVL instruction requesting a value greater than 64 shall
generate a Vector Configuration Exception.

When such an exception occurs:

- The previous VLEN value must remain unchanged.
- No vector register may be modified.
- No mask register may be modified.
- No memory operation may be initiated by the rejected instruction.
- No unrelated architectural state may be modified, except
  for the architectural exception state required to report the fault.

A vector instruction shall validate VLEN against the maximum
element capacity C supported by its selected numeric format.

The instruction is valid only when:

`0 <= VLEN <= C`

If VLEN exceeds C, the instruction shall generate a
Vector Configuration Exception before producing architectural
execution side effects.

The rejected vector instruction shall not:

- Write vector destination registers.
- Modify mask registers.
- Generate vector memory reads or writes.
- Produce partial vector results.
- Modify unrelated architectural state, except for the
  architectural exception state required to report the fault.

The previous architectural state must remain preserved.

The Vector Configuration Exception shall be precise and attributable
to the instruction that caused the invalid configuration.

Exception encoding, exception priority and detailed exception
reporting fields remain subject to the architectural exception
specification.

Operations involving multiple element formats must validate
their VLEN requirements according to their explicitly defined
instruction semantics. No implicit capacity rule is permitted.

### 5.4 VLEN Modification

VLEN is modified through an explicit scalar control instruction.

The proposed architectural mnemonic is:

`VSETVL`

The VSETVL instruction shall:

- Read its requested VLEN value from a scalar architectural register.
- Update the single shared architectural VLEN state.
- Accept architectural values in the range `0–64`.
- Operate independently of vector arithmetic execution.
- Preserve all vector registers V0–V31.
- Preserve all mask registers M0–M7.
- Preserve memory and unrelated architectural state.

The VSETVL instruction does not implicitly modify vector register
contents, mask contents, numeric state or memory.

The exact instruction encoding, opcode assignment and binary format
remain subject to ISA encoding closure.

#### 5.4.1 VLEN Update Ordering

Within an architecturally ordered instruction stream, a subsequent
vector instruction must observe the VLEN value established by the
preceding completed VSETVL instruction.

An implementation must not silently execute a subsequent vector
instruction using an obsolete VLEN value.

The precise coordination requirements for multiple execution
contexts accessing the shared VLEN state shall be defined by the
Parallel and Concurrent Execution Architecture Specification.

This shared architectural state does not imply independent
per-context VLEN registers.


#### 5.4.2 Invalid VLEN Values

If the source register of VSETVL contains a value greater than 64,
the instruction shall generate a Vector Configuration Exception.

The previous VLEN value must remain unchanged.

No vector register, mask register, memory location or unrelated
architectural state may be modified, except for the architectural
exception state required to report the fault.

A valid VSETVL instruction shall update the shared VLEN state
according to the requested value.

The instruction shall not silently truncate, wrap or clamp an
invalid requested value.

The exception must be precise and attributable to VSETVL.

The exception encoding, priority and reporting fields remain
subject to the architectural exception specification.

### 5.5 Reset Behavior

The initial reset value of VLEN remains undefined in the current architectural baseline.

Software shall explicitly establish a valid VLEN before issuing vector operations that depend on it.

---

## 6. ARCHITECTURAL DATA REPRESENTATION

### 6.1 Vector Element Ordering

For all vector registers:

- Bit zero is the least significant bit.
- Lane zero occupies the least significant element position.
- Subsequent lanes increase toward more significant bit positions.
- Elements use the defined little-endian architectural packing convention.

### 6.2 Register Width and Execution Width

Architectural register width shall not be confused with execution-unit width.

A 512-bit vector operation may be internally executed through multiple segments or cycles.

Such an implementation is conforming only if it preserves the specified architectural result, ordering, masking, exceptions and writeback behavior.

### 6.3 Memory Representation

Memory representation and vector register packing shall be coordinated through the Memory Architecture Specification.

A 512-bit architectural vector transfer shall preserve all 64 bytes and their defined ordering.

The physical memory interface is not required to be 512 bits wide.

### 6.4 Numeric Representation

Numeric operand and result interpretation shall follow:

`Docs/architecture/N200_NUMERIC_ARCHITECTURE_SPEC.md`

An instruction shall identify its numeric operation profile or the architectural mechanism selecting that profile.

The ISA shall not assume that every numeric format supports every operation.

---

## 7. ARCHITECTURAL STATE AND RESET

### 7.1 Architectural State

The complete ISA architectural state shall include, at minimum:

- Scalar register state.
- Vector register state.
- Mask register state.
- VLEN state.
- Tensor architectural state.
- DMA architectural state.
- Program execution state.
- Exception state.
- Synchronization state.
- Memory-visible architectural state.

The precise organization and visibility of each state element shall be defined in its respective section.

### 7.2 Reset Semantics

Reset behavior shall be explicitly defined for every architecturally visible state element.

Undefined reset values shall not be interpreted as zero.

Software and firmware shall initialize state before relying on its contents.

### 7.3 State Preservation

Instructions shall preserve all architectural state not explicitly defined as modified by their semantics.

An implementation shall not introduce unintended register changes, mask changes, VLEN changes or memory side effects.

### 7.4 State Observability

Architecturally visible state shall be observable through defined execution results, register access mechanisms or approved control and debug interfaces.

Implementation-private state shall not be exposed as architectural state unless explicitly specified.

---


# N200 ISA V3.0.0 SPECIFICATION

## 8. INSTRUCTION ENCODING ARCHITECTURE

### 8.1 Encoding Objectives

The N200 ISA v3.0.0 instruction encoding architecture shall provide a deterministic and extensible representation for all architectural instructions.

The encoding system shall support:

- Scalar instructions.
- Vector instructions.
- Tensor instructions.
- Memory instructions.
- DMA instructions.
- Control instructions.
- Synchronization instructions.
- Exception-related instructions.
- Future architectural extensions.

Every instruction encoding shall identify its architectural instruction class and provide sufficient information to decode its operands and execution semantics.

### 8.2 Encoding Principles

The encoding architecture shall follow these principles:

1. Unambiguous instruction identification.
2. Explicit instruction-format selection.
3. Explicit operand identification.
4. Deterministic decoding.
5. Defined instruction legality.
6. Controlled extension mechanisms.
7. Reserved encoding protection.
8. Consistent compiler and emulator interpretation.
9. Consistent RTL decoder interpretation.
10. Independently verifiable binary representation.

No instruction may rely on undocumented decoder assumptions.

### 8.3 Instruction Width

The final architectural instruction width remains an ISA v3 decision.

The historical ISA v2.0.0 used fixed 32-bit instructions, but that historical decision shall not automatically constrain the redesign.

The ISA v3 encoding review shall evaluate:

- Fixed-width 32-bit encoding.
- Fixed-width wider encoding.
- Mixed-width instruction encoding.
- Extended instruction sequences.

The selected architecture must balance:

- Encoding capacity.
- Decoder complexity.
- Instruction-fetch efficiency.
- Register operand requirements.
- Vector and tensor operation requirements.
- Future extensibility.
- Compiler complexity.
- Verification complexity.

No instruction width is normatively approved by this section.

### 8.4 Encoding Uniqueness

Every approved instruction encoding shall identify exactly one architectural instruction interpretation.

The decoder shall not assign multiple meanings to the same encoding within the same ISA version and architectural execution context.

Any permitted interpretation dependent on architectural state shall be explicitly specified.

### 8.5 Encoding and Execution Separation

Instruction decoding shall identify the instruction and extract its architectural operands.

The decoder shall not independently redefine the arithmetic, memory, synchronization or exception semantics established by the ISA.

Execution units shall consume a canonical decoded-instruction representation derived from the approved ISA definition.

---

## 9. INSTRUCTION FORMAT ARCHITECTURE

### 9.1 Format Families

The ISA v3 design shall evaluate dedicated instruction formats for the following classes:

| Format family | Architectural purpose |
|---|---|
| R-format | Register-to-register operations |
| I-format | Immediate and scalar control operations |
| M-format | Memory access operations |
| V-format | Vector operations |
| T-format | Tensor operations |
| D-format | DMA and data movement operations |
| C-format | Control and synchronization operations |
| X-format | Extended or future instruction representations |

These names are provisional format identifiers, not approved binary format assignments.

### 9.2 Register-Operation Format

A register-operation format shall support instructions requiring register operands.

Its candidate fields include:

- Instruction class.
- Operation identifier.
- Destination register.
- Source register 1.
- Source register 2.
- Optional control fields.
- Optional extension fields.

The number and width of fields depend on the final instruction-width decision.

### 9.3 Immediate-Operation Format

An immediate-operation format shall support instructions using a literal value encoded in the instruction.

Its candidate fields include:

- Instruction class.
- Operation identifier.
- Destination register.
- Source register.
- Immediate value.
- Immediate interpretation or control information where required.

Immediate width and sign-extension behavior shall be defined for each approved format and instruction.

### 9.4 Memory-Operation Format

A memory-operation format shall support architectural memory access.

Its candidate fields may include:

- Memory operation identifier.
- Base register.
- Offset or address-generation operand.
- Data register.
- Access width.
- Memory ordering attributes where applicable.
- Optional vector or tensor transfer information.

Address generation, alignment, access permissions and exception semantics shall be explicitly specified.

### 9.5 Vector-Operation Format

A vector-operation format shall support the 512-bit architectural vector register model.

Its candidate fields may include:

- Vector operation identifier.
- Destination vector register.
- Source vector registers.
- Element format selection.
- Mask register selection.
- VLEN interaction.
- Immediate or control information.
- Optional scalar operand reference.

The final format must support the required architectural operand combinations without ambiguous field interpretation.

### 9.6 Tensor-Operation Format

A tensor-operation format shall support tensor and matrix execution.

Its candidate fields may include:

- Tensor operation identifier.
- Source tensor operands.
- Destination or accumulation target.
- Numeric profile selection.
- Shape or dimension information.
- Execution mode.
- Accumulation control.
- Operation or dependency identification where architecturally required.

Large tensor descriptors shall not be forced into insufficient instruction fields.

The final architecture may use descriptor-based operations, register references or extended instruction representations.

### 9.7 DMA-Operation Format

A DMA-operation format shall support architecturally defined data movement commands.

Its candidate fields may include:

- DMA operation identifier.
- Descriptor or command reference.
- Source and destination references.
- Transfer configuration.
- Completion behavior.
- Synchronization or dependency information.

An instruction that submits a DMA operation shall have explicit submission and completion semantics.

Descriptor writes alone shall not constitute proof of successful data movement.

### 9.8 Control and Synchronization Format

Control and synchronization instructions shall have explicitly defined behavior.

Their candidate fields may include:

- Control operation identifier.
- State register reference.
- Synchronization scope.
- Dependency identifier.
- Immediate control information.
- Exception or execution-control information.

The architectural meaning of each field shall be defined by its instruction specification.

### 9.9 Extended Format

An extended format may provide additional encoding capacity for instructions that cannot be represented safely within a base format.

The extended representation shall define:

- Extension identification.
- Base-to-extension association.
- Field interpretation.
- Instruction boundary detection.
- Illegal extension behavior.
- Decoder recovery behavior.

No extension shall silently alter the interpretation of an already approved base instruction.

---

## 10. INSTRUCTION FIELD ARCHITECTURE

### 10.1 Field Definition Requirements

Every instruction format shall define:

- Field name.
- Bit width.
- Bit position.
- Permitted values.
- Reserved values.
- Architectural meaning.
- Validation requirements.
- Interaction with other fields.

No field shall be considered architecturally defined solely because an RTL decoder extracts it.

### 10.2 Operation Identifier

Each instruction shall contain or derive an operation identifier sufficient to distinguish its architectural operation.

Operation identifiers shall be assigned through the ISA opcode allocation process.

This document does not assign numeric opcode values.

### 10.3 Register Identifiers


Register identifier fields shall be sized according to the selected register class.

When the encoded field width exceeds the minimum number of bits required for the register namespace, all unused identifier values shall be explicitly defined as reserved or illegal.

A decoder shall reject any reserved or illegal register identifier.

When the field width exactly matches the minimum required width, every binary value represents a valid index within the corresponding register class.

### 10.4 Source and Destination Fields

Every instruction shall define its source and destination register requirements.

An instruction may have:

- No source registers.
- One source register.
- Two source registers.
- Multiple source registers.
- No destination register.
- One destination register.
- Multiple architectural destinations.

The format shall represent all required operands without relying on undocumented field reuse.

### 10.5 Field Reuse

A field may have different interpretations in different instruction formats.

However:

1. The selected format must determine the interpretation unambiguously.
2. Field reuse must be documented.
3. Reserved values must have defined behavior.
4. No field may acquire an implicit meaning from RTL implementation details.

### 10.6 Immediate Fields

Immediate values shall define:

- Width.
- Signed or unsigned interpretation.
- Sign-extension or zero-extension behavior.
- Scaling, if any.
- Alignment requirements, if any.
- Legal value range.
- Reserved values.

An instruction shall not rely on an unspecified immediate interpretation.

### 10.7 Reserved Fields

Reserved fields shall have explicitly defined legal values.

Unless an instruction definition specifies otherwise:

- Reserved bits shall be encoded using the required reserved value.
- Nonconforming reserved-field values shall cause an illegal-instruction condition.
- Implementations shall not assign private meanings to reserved values.

The final reserved-bit policy shall be consistent across decoder, emulator and compiler.

---

## 11. INSTRUCTION DOMAINS AND CLASSIFICATION

### 11.1 Domain Architecture

N200 ISA v3 shall organize instructions into identifiable architectural domains.

The proposed domain families are:

| Domain | Architectural responsibility |
|---|---|
| Scalar | General-purpose scalar computation |
| Vector | SIMD and vector computation |
| Tensor | Matrix and tensor computation |
| Memory | Architectural memory access |
| DMA | Autonomous data movement |
| Control | Execution and architectural control |
| Synchronization | Ordering and coordination |
| System | System-visible architectural operations |
| Extension | Future approved architectural capabilities |

These domain names define conceptual responsibilities only.

They do not establish numeric domain identifiers or opcode allocations.

### 11.2 Domain Identification

Every instruction shall belong to exactly one primary architectural domain.

An instruction may interact with other domains, but its primary classification shall remain unambiguous.

For example:

- A vector load belongs to the memory or vector domain according to the final domain-allocation policy.
- A tensor operation belongs to the tensor domain even when it uses memory-loaded operands.
- A DMA submission belongs to the DMA domain.
- A barrier instruction belongs to the synchronization domain.

The final ownership policy shall be defined before opcode allocation.

### 11.3 Domain Independence

Domains shall have clearly defined responsibilities.

Domain classification shall not imply that the corresponding hardware subsystem must operate independently of all other subsystems.

Execution independence, resource sharing and synchronization requirements shall be defined separately.

### 11.4 Domain Extensions

Future domain extensions shall require:

- Defined architectural purpose.
- Defined ownership.
- Defined encoding space.
- Defined instruction semantics.
- Defined exception behavior.
- Compiler and emulator support requirements.
- Verification requirements.
- Governance approval.

---

## 12. OPCODE ALLOCATION GOVERNANCE

### 12.1 Opcode Allocation Authority

Opcode allocation shall be centralized in the N200 ISA v3.0.0 specification.

No subsystem specification, RTL module, compiler implementation or emulator implementation may independently establish an opcode allocation.

### 12.2 Allocation Requirements

Before an opcode is approved, its instruction definition shall include:

1. Unique instruction name.
2. Architectural domain.
3. Instruction format.
4. Complete binary encoding.
5. Operand definitions.
6. Result definitions.
7. Numeric semantics where applicable.
8. Architectural state effects.
9. Memory effects where applicable.
10. Exception behavior.
11. Execution and completion semantics.
12. Compiler implications.
13. Emulator implications.
14. RTL implications.
15. Verification requirements.

### 12.3 Opcode Uniqueness

Every approved opcode allocation shall be unique within its defined encoding scope.

The specification shall explicitly identify:

- Domain allocation.
- Opcode width.
- Opcode value.
- Format association.
- Extension behavior.
- Reserved allocations.

### 12.4 Reserved Opcode Space

Reserved opcode values shall remain unavailable for private implementation use.

Future allocation shall follow formal change control.

### 12.5 No Premature Allocation

This document section does not allocate numeric opcodes.

All domain identifiers, operation identifiers and binary opcode values remain pending until the encoding architecture and instruction inventory have been reviewed together.

---

## 13. INSTRUCTION LEGALITY AND DECODER CONTRACT

### 13.1 Legal Instruction Definition

An instruction is architecturally legal only when:

- Its encoding is allocated.
- Its format is valid.
- Its domain is valid.
- Its opcode is allocated.
- Its register identifiers are legal.
- Its reserved fields satisfy the specification.
- Its operand combination is supported.
- Its architectural state requirements are satisfied.
- Its execution conditions are valid.

### 13.2 Illegal Instruction Conditions

An illegal-instruction condition shall be raised for an instruction containing:

- An unallocated opcode.
- An unallocated domain.
- An invalid instruction format.
- An illegal register identifier.
- An invalid reserved-field value.
- An unsupported operand combination.
- An invalid extension representation.
- An explicitly prohibited architectural state combination.

The exact exception priority and architectural state preservation behavior shall be defined in the exception architecture.

### 13.3 Decoder Responsibilities

The canonical ISA decoder shall:

1. Identify instruction boundaries.
2. Determine instruction format.
3. Extract instruction fields.
4. Identify architectural domain.
5. Identify allocated operation.
6. Validate field legality.
7. Validate register classes and indices.
8. Validate reserved fields.
9. Produce a canonical decoded-instruction representation.
10. Identify illegal instructions.
11. Provide sufficient information for downstream issue and execution.

### 13.4 Canonical Decoded Instruction

The decoder output shall provide a stable architectural representation.

Its proposed information categories include:

- Instruction validity.
- Instruction format.
- Architectural domain.
- Operation identifier.
- Source register classes.
- Source register identifiers.
- Destination register classes.
- Destination register identifiers.
- Immediate value and interpretation.
- Numeric profile reference where applicable.
- Mask and VLEN control information where applicable.
- Memory or DMA attributes where applicable.
- Exception classification.

The exact interface width and RTL signal names shall be determined after the final binary encoding and instruction inventory are approved.

### 13.5 Decoder and Execution Separation

The decoder shall not execute instructions.

It shall not independently implement arithmetic semantics or memory side effects.

Execution units shall consume validated decoded instructions and implement the corresponding architectural semantics.

### 13.6 Decoder Consistency

The compiler, emulator and RTL decoder shall use the same authoritative ISA definitions.

Independent duplicate opcode tables shall be prohibited unless generated from the canonical ISA source or verified against it.

### 13.7 Decoder Verification

Decoder verification shall include:

- Every allocated instruction encoding.
- Every legal instruction format.
- Every legal register boundary.
- Reserved-field violations.
- Illegal opcode values.
- Illegal domain values.
- Invalid extension combinations.
- Invalid operand combinations.
- Instruction-boundary errors.
- Differential agreement between independent decoder models.

No decoder implementation shall be declared ISA v3 conformant before these requirements are satisfied.

---

## 14. INSTRUCTION WIDTH AND ENCODING DECISION REGISTER

### 14.1 Pending Encoding Decisions

The following decisions remain open:

| ID | Decision | Status |
|---|---|---|
| ENC-001 | Final instruction width | PENDING |
| ENC-002 | Fixed-width versus mixed-width architecture | PENDING |
| ENC-003 | Format family definitions and final binary layouts | PROPOSED |
| ENC-004 | Domain identifier width and allocation | PENDING |
| ENC-005 | Opcode width and allocation policy | PENDING |
| ENC-006 | Register field widths and placement | PENDING |
| ENC-007 | Immediate field widths and extension rules | PENDING |
| ENC-008 | Extended instruction mechanism | PENDING |
| ENC-009 | Reserved-field encoding policy | PENDING |
| ENC-010 | Instruction-boundary and fetch behavior | PENDING |
| ENC-011 | Canonical decoded-instruction interface | PENDING |
| ENC-012 | Illegal encoding and decoder recovery behavior | PENDING |
| ENC-013 | Domain ownership for cross-domain operations | PENDING |
| ENC-014 | Binary compatibility and migration policy | PENDING |

### 14.2 Decision Closure

Each encoding decision shall include:

- Technical alternatives.
- Architectural consequences.
- Decoder implications.
- Compiler implications.
- Emulator implications.
- Verification requirements.
- Compatibility impact.
- Explicit approval.

### 14.3 No Implementation Assumptions

No RTL implementation shall assume final field widths, opcode values or instruction boundaries from this proposed section.

The historical v2.0.0 encoding shall not be silently reused as the v3.0.0 encoding authority.

---


# N200 ISA v3.0.0 Specification

## Part 3 — Scalar and Vector Instruction Set

**Document:** `Docs/architecture/N200_ISA_V3_SPECIFICATION.md`  
**Version:** 0.2.0  
**ISA Version:** 3.0.0  
**Status:** PROPOSED — ARCHITECTURAL BASELINE; ENCODING AND SEMANTIC CLOSURE PENDING

---

# 15. Scalar Instruction Set Architecture

## 15.1 Purpose

The Scalar Instruction Set defines operations performed on the architectural Scalar Register File (SRF).

The scalar instruction set provides:

- Integer arithmetic.
- Logical operations.
- Bit manipulation.
- Comparison and conditional evaluation.
- Scalar data movement.
- Address and index calculation.
- Architectural state access where permitted.
- Scalar support for vector, tensor, and memory instruction preparation.

Scalar instructions operate on the architectural scalar state and must have deterministic, explicitly specified behavior.

## 15.2 Scalar Register Model

The scalar register file is defined as:

| Property | Architectural baseline |
|---|---|
| Register count | 32 |
| Register width | 32 bits |
| Register identifiers | R0–R31 |
| Reserved zero register | None |
| Source aliasing | Allowed |
| Source read timing | Before destination write |
| Reset value | Undefined |

All scalar instructions must comply with this register model.

An instruction that reads and writes the same architectural register must read its source operands before committing its destination result.

## 15.3 Scalar Arithmetic Operations

The following operations form the proposed scalar arithmetic instruction inventory.

| Operation | Description | Status |
|---|---|---|
| ADD | Integer addition | Required |
| SUB | Integer subtraction | Required |
| MUL | Integer multiplication | Required |
| DIV | Integer division | Candidate |
| REM | Integer remainder | Candidate |
| MIN | Signed or unsigned minimum | Candidate |
| MAX | Signed or unsigned maximum | Candidate |
| NEG | Two's-complement negation | Candidate |
| ABS | Absolute value | Candidate |
| MAC | Multiply-accumulate | Candidate |

The final ISA must distinguish signed and unsigned interpretations wherever the operation requires them.

### 15.3.1 ADD

ADD computes the sum of two scalar source operands.

The architectural result is written to the selected destination register.

The integer overflow behavior of ADD is not globally approved.

The applicable numeric operation profile must explicitly define:

- Operand width and signedness.
- Arithmetic evaluation width.
- Destination result width.
- Overflow behavior.
- Result interpretation.
- Exception behavior, where applicable.

Modular wraparound is a candidate behavior for ADD, not an approved universal ISA rule.

An implementation shall not assume modular behavior unless the applicable numeric operation profile has been fully specified and formally approved.

### 15.3.2 SUB

SUB computes the difference between two scalar source operands.

The architectural result is written to the selected destination register.

The integer overflow behavior of SUB is not globally approved.

The applicable numeric operation profile must explicitly define:

- Operand width and signedness.
- Arithmetic evaluation width.
- Destination result width.
- Overflow behavior.
- Result interpretation.
- Exception behavior, where applicable.

Modular wraparound is a candidate behavior for SUB, not an approved universal ISA rule.

An implementation shall not assume modular behavior unless the applicable numeric operation profile has been fully specified and formally approved.

### 15.3.3 MUL

MUL computes the product of two scalar source operands.

The final specification must define:

- Operand interpretation.
- Product width.
- Destination result width.
- Truncation behavior.
- Overflow behavior.
- Whether an extended-result form is required.

### 15.3.4 DIV and REM

Division and remainder are candidate operations.

Before approval, the specification must resolve:

- Signed and unsigned variants.
- Division by zero behavior.
- Minimum signed integer divided by negative one.
- Quotient rounding convention.
- Remainder sign convention.
- Exception reporting.

No implementation may assume unspecified division behavior.

## 15.4 Scalar Logical Operations

The following operations are included in the proposed scalar logical inventory.

| Operation | Description |
|---|---|
| AND | Bitwise conjunction |
| OR | Bitwise disjunction |
| XOR | Bitwise exclusive OR |
| NOT | Bitwise inversion |
| ANDN | AND with inverted second operand |
| ORN | OR with inverted second operand |

Logical operations operate on the full 32-bit scalar register width unless an instruction explicitly specifies another behavior.

## 15.5 Scalar Shift and Bit Manipulation Operations

The proposed inventory includes:

| Operation | Description | Status |
|---|---|---|
| SLL | Logical shift left | Required |
| SRL | Logical shift right | Required |
| SRA | Arithmetic shift right | Required |
| ROL | Rotate left | Candidate |
| ROR | Rotate right | Candidate |
| CLZ | Count leading zeros | Candidate |
| CTZ | Count trailing zeros | Candidate |
| POPCNT | Population count | Candidate |
| BEXT | Bit-field extraction | Candidate |
| BINS | Bit-field insertion | Candidate |

The final specification must define:

- Shift amount interpretation.
- Shift amounts greater than or equal to operand width.
- Signedness behavior.
- Rotation semantics.
- Bit-field boundary behavior.

No behavior may depend on an implementation-specific shift convention.

## 15.6 Scalar Comparison Operations

The proposed comparison inventory includes:

| Operation | Description |
|---|---|
| EQ | Equal |
| NE | Not equal |
| LT | Signed or unsigned less than |
| LE | Signed or unsigned less than or equal |
| GT | Signed or unsigned greater than |
| GE | Signed or unsigned greater than or equal |

Comparison results must have a deterministic architectural representation.

The final ISA must define whether comparison operations:

1. Write a scalar destination register.
2. Update dedicated condition state.
3. Support both forms through distinct instructions.

No implicit condition-register behavior is assumed.

## 15.7 Scalar Data Movement

The scalar instruction architecture must provide mechanisms for:

- Register-to-register movement.
- Immediate-value construction.
- Immediate-value extension.
- Scalar constant generation.
- Scalar address preparation.
- Architectural state transfer where authorized.

Proposed instruction classes:

| Class | Description |
|---|---|
| MOV | Scalar register movement |
| MOVI | Immediate-value construction |
| LUI | Upper immediate construction |
| AUIPC | PC-relative upper immediate construction |
| CMOV | Conditional scalar movement |

These are semantic instruction names, not assigned opcode mnemonics or binary encodings.

The final specification must define immediate widths, sign extension, zero extension, and instruction composition rules.

## 15.8 Scalar Address and Index Operations

The scalar architecture must support address and index calculations needed by:

- Memory operations.
- Vector memory operations.
- Tensor operations.
- DMA descriptor preparation.
- Control and synchronization operations.

The ISA must not assume that a scalar address is equivalent to a physical memory address.

Address translation, protection, memory regions, and transaction attributes belong to the applicable memory and system architecture specifications.

## 15.9 Scalar Instruction Semantic Contract

Every approved scalar instruction must define:

1. Instruction identity.
2. Source operand count and types.
3. Destination operand count and types.
4. Operand interpretation.
5. Operation semantics.
6. Result representation.
7. Overflow and exceptional behavior.
8. Architectural state read.
9. Architectural state written.
10. Exception conditions.
11. Execution ordering requirements.
12. Conformance test requirements.

An instruction without a complete semantic contract is not approved for implementation.

---

# 16. Vector Instruction Set Architecture

## 16.1 Purpose

The Vector Instruction Set defines operations performed on the architectural Vector Register File (VRF).

The N200 vector architecture is designed around full-width 512-bit architectural vector registers.

The ISA must preserve the complete architectural vector width across:

- Register access.
- Operand selection.
- Arithmetic execution.
- Masking.
- Result generation.
- Memory transfers.
- Architectural writeback.

A narrow physical implementation may use internal segmentation only if it preserves the complete architectural semantics.

## 16.2 Vector Register Model

| Property | Architectural baseline |
|---|---|
| Register count | 32 |
| Register width | 512 bits |
| Register identifiers | V0–V31 |
| Architectural vector length | Shared VLEN |
| Mask registers | 8 |
| Mask register width | 64 bits |
| Lane numbering | Lane 0 is least significant |
| Element packing | Little-endian |
| Masked-off destination elements | Preserved |
| Reset value | Undefined |

The vector architecture must not silently reduce the architectural register width to 64, 128, or 256 bits.

## 16.3 Vector Length and Lane Capacity
The general VLEN behavior for operations involving multiple
element formats remains subject to explicit semantic definition.

SV-017 establishes the approved widening and narrowing
conversion semantics, including its explicit conversion
ratios, segment selection, and operation-specific constraints.

SV-017 does not establish a universal multi-format VLEN
rule for every vector operation.

Each multi-format operation must define its applicable
element capacities, logical lane interpretation, VLEN
validation, and destination behavior explicitly.

No implementation may infer or assume a universal
multi-format VLEN behavior from the conversion rules alone.

## 16.4 Vector Mask Architecture

The N200 vector architecture provides eight architectural mask registers:

`M0–M7`

Each mask register contains 64 bits.

The mask architecture supports element-level predication.

### 16.4.1 Mask Bit-to-Lane Mapping

Mask bit positions correspond directly to architectural vector lane positions.

The mapping is:

- Mx[0] corresponds to vector lane 0.
- Mx[1] corresponds to vector lane 1.
- Mx[i] corresponds to vector lane i.
- Mx[63] corresponds to vector lane 63.

For vector instructions that support mask-based predication:

- A mask bit equal to 1 enables the corresponding lane.
- A mask bit equal to 0 disables the corresponding lane.
- The instruction semantics must explicitly identify the selected mask register (M0–M7).
- No implicit global mask register or default mask register exists.
- Mask selection is an explicit per-instruction architectural property.

Each vector instruction must declare whether mask-based predication is:

- NOT SUPPORTED: the instruction executes according to its unpredicated semantics and does not consume a mask operand.
- OPTIONAL: the instruction may execute unpredicated across all active lanes or predicated using its explicitly selected mask register.
- REQUIRED: the instruction must use its explicitly selected mask register for lane execution.

When predication is OPTIONAL and the instruction executes unpredicated, all active lanes within the valid VLEN range are enabled.

When predication is used:

- A selected mask bit equal to 1 enables execution of its corresponding active lane.
- A selected mask bit equal to 0 disables execution of its corresponding active lane.
- Disabled active lanes preserve their corresponding destination elements as defined in Section 16.4.2.
- Tail lanes remain subject to the approved TAIL UNDISTURBED policy in Sections 16.4.4 and 16.4.5.

The selected mask register is read as an instruction operand. Selecting or consuming a mask register does not modify its contents.

The exact binary encoding, operand field position, and encoding representation of mask selection remain subject to ISA encoding closure. This does not defer or weaken the architectural requirement for explicit per-instruction mask selection.

### 16.4.2 Masked-Off Element Behavior

A disabled lane must not modify its corresponding destination element.

The previous destination value must be preserved.

For masked vector memory operations:

- A disabled load lane must not modify its destination element.
- A disabled store lane must not generate a memory write.
- Disabled lanes must not cause unintended memory side effects.

Masking must not be interpreted as permission to access inactive lanes.

### 16.4.3 Mask Register Integrity

Mask registers are architectural state.

Vector arithmetic and vector memory instructions must not modify mask registers unless their explicit architectural definition requires a mask result.

Mask manipulation instructions must operate according to their own defined semantics.

Vector comparison instructions may modify only their explicitly selected destination mask register according to Section 16.8.

Comparison-generated mask results must preserve inactive, tail, and out-of-capacity destination bits as defined by Section 16.8.

Mask manipulation instructions remain subject to their own architectural semantics.

The exact relationship between masking and exception generation remains subject to the applicable vector exception semantics.

## 16.4.4 Vector Tail Semantics

N200 adopts the TAIL UNDISTURBED policy as its approved architectural baseline.

This policy applies when VLEN is valid for the element capacity C
of the selected numeric format.

For this section, a valid VLEN satisfies:

`0 <= VLEN <= C`

If VLEN exceeds the capacity C, the instruction must not rely on
the tail semantics defined in this section to determine its behavior.

Invalid VLEN handling, exception generation, execution suppression
and architectural state preservation remain subject to SV-012.

This section does not authorize execution with an invalid VLEN value.

For a vector instruction with active vector length VLEN and element capacity C:

- Active vector elements occupy lane positions `0` through `VLEN - 1`.
- Tail elements occupy lane positions `VLEN` through `C - 1`.
- Tail elements are outside the active vector length.
- Tail elements must preserve their previous architectural values.

The default tail policy is TAIL UNDISTURBED.

For instructions that write vector registers:

- Active and enabled lanes may update their destination elements according to the instruction semantics.
- Masked-off active lanes must preserve their previous destination elements.
- Tail lanes must preserve their previous destination elements.

For vector load instructions:

- Tail destination elements must remain unchanged.
- Tail lanes must not generate memory read accesses.

For vector store instructions:

- Tail lanes must not generate memory write accesses.
- No memory side effect may be generated for tail elements.

The TAIL UNDISTURBED policy applies independently of physical execution segmentation, lane scheduling, pipeline organization or internal datapath width.

An implementation must preserve the architectural destination state for all tail elements.

An instruction may define a different tail policy only through an explicit architectural specification and approval.

No implementation-defined tail behavior is permitted.

This policy does not independently define comparison-generated mask results, vector exception behavior or partial-completion semantics. Those behaviors remain subject to their respective architectural decisions.

## 16.4.5 Mask and Tail Interaction

For a valid VLEN value not exceeding the selected element capacity C,
VLEN establishes the active vector element range.

If VLEN exceeds C, the behavior is governed by SV-012 and shall not
be inferred from the mask and tail interaction rules in this section.

Mask predication operates only within the active vector element range of the instruction.

For an instruction with active vector length VLEN and element capacity C:

1. Lane positions below VLEN belong to the active vector range.
2. Lane positions from VLEN through C - 1 belong to the tail range.
3. Mask bits corresponding to active lanes determine whether those lanes execute when the instruction supports predication.
4. A disabled active lane must preserve its previous destination element.
5. Tail elements must preserve their previous destination elements independently of mask values.
6. Tail lanes must not generate vector memory accesses.

Masking and tail handling are separate architectural mechanisms.

A mask-disabled active lane is not a tail element.

A tail element remains outside the active vector range even when its corresponding mask bit is set.

The combined behavior must preserve the TAIL UNDISTURBED policy.

Instruction-specific exceptions require explicit architectural definition and approval.

--- 

## 16.5 Vector Arithmetic Operations

The initial mandatory vector arithmetic operation inventory was established by SV-032 and subsequently amended by SV-036 and SV-037. The current mandatory inventory is authoritative as listed below.

### 16.5.1 Mandatory Operations

The following operations constitute the mandatory initial vector arithmetic inventory:

| Operation | Description | Status |
|---|---|---|
| VADD | Element-wise addition | Required |
| VSUB | Element-wise subtraction | Required |
| VMUL | Element-wise multiplication | Required |
| VMAC | Multiply-accumulate | Required |
| VDIV | Element-wise division | Required |
| VNEG | Element-wise negation | Required |
| VABS | Element-wise absolute value | Required |

The mandatory classification of VDIV was established by SV-036. The mandatory classification of VNEG and VABS was established by SV-037. Their complete operation semantics are defined in Sections 16.24 and 16.25, respectively.

VMAC is retained as an independent architectural operation capability. Its architectural identity shall not be treated as implicitly equivalent to a sequence consisting of VMUL followed by VADD.

The final semantics of VMAC, including its accumulation behavior and applicable numerical requirements, shall be established through the relevant architectural and Numeric Operation Profile decisions.

### 16.5.2 Deferred Candidate Operations

The following operations are not part of the mandatory initial vector arithmetic inventory:

| Operation | Description | Status |
|---|---|---|
| VMIN | Element-wise minimum | Deferred candidate |
| VMAX | Element-wise maximum | Deferred candidate |
| VFMA | Fused multiply-add | Deferred candidate |

Their deferred status does not prohibit their consideration in a future architectural extension or subsequent ISA revision.

No implementation or compatibility requirement shall be inferred for these candidates from their presence in this table.

### 16.5.3 Numeric Format and Operation Profile Authority

The inclusion of an operation in the mandatory inventory does not automatically establish support for every numeric format.

Supported numeric formats and source/destination format combinations for each vector operation remain subject to SV-008.

Vector floating-point operation profiles, including precision, intermediate representation, accumulation, rounding, exceptional values and numerical exception behavior, remain subject to SV-009 and the applicable Numeric Architecture authority.

No universal numerical behavior shall be inferred solely from an operation's inclusion in the inventory.

### 16.5.4 Architectural Scope and Approval Boundary

SV-032 closes the initial mandatory vector arithmetic operation inventory.

This decision establishes operation classification only. It does not independently define:

- Numeric format compatibility.
- Integer overflow or saturation behavior.
- Floating-point precision or rounding behavior.
- Accumulation precision or intermediate representation.
- Numerical exception behavior.
- Opcode allocation or binary encoding.
- RTL implementation or qualification.
- Physical implementation or synthesis authorization.

All applicable architectural state, VLEN, mask, tail, dependency and exception requirements remain governed by their respective approved decisions.

SV-032 establishes semantic inventory approval only and does not authorize implementation.

## 16.6 Vector Integer Arithmetic Semantics

Integer vector arithmetic operations include ADD, SUB, and MUL, subject to the approved instruction inventory and numeric operation profiles.

No universal modular overflow behavior is currently approved for all integer vector operations.

Each applicable numeric operation profile must explicitly define:

1. Element operand width.
2. Operand signedness.
3. Arithmetic evaluation width.
4. Product width, where applicable.
5. Result element width.
6. Result interpretation.
7. Overflow behavior.
8. Saturation behavior, where applicable.
9. Exception behavior, where applicable.
10. Destination writeback semantics.

Modular wraparound may be selected for a specific operation profile, but it shall not be inferred from the inclusion of an instruction in the ISA.

The numeric profile must define the exact arithmetic width and modulus whenever modular behavior is selected.

The final numeric specification must define the applicable element width and result interpretation for every approved operation.

An implementation shall not assume modular overflow behavior for an integer vector operation unless its applicable numeric operation profile has been fully specified and formally approved.

## 16.7 Vector Floating-Point Semantics

Vector floating-point operations must reference the approved numeric architecture profiles.

The evaluation formats are:

- FP8 E4M3FN.
- FP8 E5M2.
- FP16.
- BF16.
- FP32.

Every approved floating-point operation must define:

1. Input representation.
2. Product precision, where applicable.
3. Intermediate precision.
4. Accumulator precision, where applicable.
5. Result representation.
6. Rounding mode.
7. Overflow behavior.
8. Underflow behavior.
9. NaN handling.
10. Infinity handling.
11. Subnormal handling.
12. Exception behavior.

The ISA must not silently substitute one floating-point format for another.

## 16.8 Vector Comparison Operations

The vector comparison operation inventory includes:

| Operation | Description |
|---|---|
| VCMPEQ | Element-wise equality |
| VCMPNE | Element-wise inequality |
| VCMPLT | Element-wise less than |
| VCMPLE | Element-wise less than or equal |
| VCMPGT | Element-wise greater than |
| VCMPGE | Element-wise greater than or equal |

### 16.8.1 Comparison Result Destination

Vector comparison instructions write their results to an explicitly selected architectural mask register M0–M7.

The destination mask register must be identified explicitly by each comparison instruction.

For each evaluated element:

- A true comparison result writes 1 to the corresponding destination mask bit.
- A false comparison result writes 0 to the corresponding destination mask bit.

The mapping follows the architectural mask bit-to-lane mapping defined in Section 16.4.1.

Comparison results must not be written to vector registers.

### 16.8.2 Integer Comparison Interpretation

Integer comparison instructions must explicitly define the interpretation of their source elements.

For ordered comparisons:

- Signed comparison interprets operands as signed integers of the selected element width.
- Unsigned comparison interprets operands as unsigned integers of the selected element width.

No implicit signedness interpretation is permitted.

Equality and inequality compare the element bit-value representations according to the selected numeric operation semantics.

### 16.8.3 Floating-Point Comparison Semantics

Floating-point comparisons must use the selected floating-point format and its applicable numeric architecture profile.

The comparison behavior for NaN operands is:

| Operation | Result when either operand is NaN |
|---|---:|
| VCMPEQ | 0 |
| VCMPNE | 1 |
| VCMPLT | 0 |
| VCMPLE | 0 |
| VCMPGT | 0 |
| VCMPGE | 0 |

These comparison results define unordered comparison behavior.

Signaling-NaN exception generation and other floating-point exception effects remain subject to the applicable numeric and vector exception specifications.

The ISA must not silently substitute one floating-point format or comparison interpretation for another.

### 16.8.4 Predication and Source Mask

Comparison instructions must declare predication support according to SV-010.

When predication is used:

- The source mask register must be explicitly selected.
- A source mask bit equal to 1 enables evaluation of its corresponding active lane.
- A source mask bit equal to 0 disables evaluation of its corresponding active lane.
- Disabled active lanes must preserve the corresponding destination mask bit.

When predication is not used, all active lanes within the valid VLEN range are evaluated.

The source mask register and destination mask register serve independent architectural roles.

The same physical mask register may be selected as both source and destination.

When source and destination mask registers are identical, the source mask operand must be observed as its pre-instruction architectural value. The implementation must not allow destination updates to alter the source mask values used by that instruction.

### 16.8.5 Inactive, Tail, and Out-of-Capacity Bits

For a valid VLEN value and selected element capacity C:

- Active and enabled lanes update their corresponding destination mask bits.
- Active and disabled lanes preserve their previous destination mask bits.
- Tail lanes preserve their previous destination mask bits.
- Destination mask bits corresponding to positions at or above C preserve their previous values.

Tail preservation follows the approved TAIL UNDISTURBED policy.

Mask-disabled active lanes and tail lanes are distinct architectural conditions.

Comparison instructions must not modify mask bits outside the elements evaluated by the instruction.

### 16.8.6 Architectural State Integrity

A vector comparison instruction:

- Must write comparison results only to its explicitly selected destination mask register.
- Must not modify vector registers.
- Must not modify VLEN.
- Must not modify unrelated mask registers.
- Must preserve inactive, tail, and out-of-capacity destination mask bits.
- Must preserve unrelated architectural state.

Invalid VLEN handling remains governed by SV-012.

Floating-point exception details and precise exception behavior remain subject to their respective architectural specifications.

### 16.8.7 Encoding Restrictions

This section defines architectural comparison semantics only.

It does not allocate opcodes, binary encodings, operand field positions, or instruction widths.

Those decisions remain subject to ISA encoding closure.

## 16.9 Vector Logical and Bitwise Operations

The N200 vector architecture provides element-wise logical and bitwise operations over the architectural 512-bit Vector Register File.

The initial semantic closure established by SV-025 includes:

- VAND — Element-wise bitwise AND.
- VOR — Element-wise bitwise OR.
- VXOR — Element-wise bitwise XOR.
- VNOT — Element-wise bitwise inversion.

These operations execute independently on each active logical vector element.

They do not define a full-register 512-bit logical operation class.

### 16.9.1 Architectural Operation Model

Each operation uses the architectural vector register model:

- 32 vector registers, V0–V31.
- 512 bits per vector register.
- Shared architectural VLEN.
- Eight architectural mask registers, M0–M7.
- Explicit element format and corresponding element width.

For a selected element width W, the architectural element capacity is:

`C = 512 / W`

The selected element format determines the logical element width and lane organization.

All source and destination operands participating in one operation must use the same element width and element organization.

SV-025 does not independently approve every possible element format or numeric format combination. Format support remains subject to the applicable architectural format inventory.

### 16.9.2 VAND Semantics

VAND performs bitwise AND independently on each active and enabled logical element.

For every evaluated logical lane i:

`VD[i] = VA[i] AND VB[i]`

Each result element has the same width as its corresponding source elements.

No arithmetic interpretation is performed.

### 16.9.3 VOR Semantics

VOR performs bitwise OR independently on each active and enabled logical element.

For every evaluated logical lane i:

`VD[i] = VA[i] OR VB[i]`

Each result element has the same width as its corresponding source elements.

No arithmetic interpretation is performed.

### 16.9.4 VXOR Semantics

VXOR performs bitwise exclusive OR independently on each active and enabled logical element.

For every evaluated logical lane i:

`VD[i] = VA[i] XOR VB[i]`

Each result element has the same width as its corresponding source elements.

No arithmetic interpretation is performed.

### 16.9.5 VNOT Semantics

VNOT performs bitwise inversion independently on each active and enabled logical element.

For every evaluated logical lane i:

`VD[i] = NOT VA[i]`

The inversion applies to every bit within the selected element width.

VNOT uses one vector source register and one vector destination register.

### 16.9.6 Bit-Level Interpretation

The four operations are defined exclusively by their bit-level behavior.

They shall not perform:

- Integer arithmetic.
- Floating-point arithmetic.
- Numeric conversion.
- Rounding.
- Saturation.
- Sign extension.
- Zero extension.
- NaN canonicalization.
- Signed-zero normalization.
- Numeric comparison or interpretation.

All output bits shall be determined exclusively by the corresponding source bit patterns and the selected logical operation.

The architecture shall not introduce format-dependent changes to the bitwise result.

### 16.9.7 VLEN, Predication and Tail Behavior

VAND, VOR, VXOR and VNOT shall operate only within the active vector length established by VLEN.

Each instruction supports optional explicit predication according to SV-010.

When predication is selected:

- The execution mask register must be explicitly selected from M0–M7.
- A mask bit equal to 1 enables its corresponding active lane.
- A mask bit equal to 0 disables its corresponding active lane.
- Disabled active destination elements must preserve their pre-instruction values.

When predication is not selected, all active lanes within the valid VLEN range are enabled.

Tail elements shall follow the approved TAIL UNDISTURBED policy.

No tail element may be modified.

No operation may access or modify elements outside its valid architectural element capacity.

A VLEN value of zero produces a valid no-op without destination modification.

Invalid VLEN values shall be handled according to SV-012 before destination modification.

### 16.9.8 Register Aliasing and Source Preservation

Source and destination vector register aliasing is permitted.

For VAND, VOR and VXOR, both source operands shall be interpreted using their pre-instruction architectural values.

For VNOT, its source operand shall be interpreted using its pre-instruction architectural value.

The architectural result must be identical whether source and destination register identifiers are equal or different.

An implementation shall not expose intermediate destination updates as source values during the same instruction.

### 16.9.9 Architectural State and Destination Commitment

A successful operation shall update only the explicitly designated destination vector register.

The operation shall not modify:

- Source vector registers, except where a source aliases the destination and the final result is architecturally committed to that register.
- Mask registers.
- VLEN.
- Scalar registers.
- Unrelated vector registers.
- Unrelated architectural state.

Destination commitment shall be atomic at the architectural level.

If an architectural exception prevents successful completion, the destination shall retain its pre-instruction architectural value.

Precise exception and recovery behavior shall follow SV-019.

Dependency ordering shall follow SV-020.

### 16.9.10 Determinism and Execution Independence

The four operations shall produce deterministic results for identical pre-instruction source state, VLEN, element width and execution-mask configuration.

Results shall not depend on:

- Physical lane scheduling.
- Internal datapath width.
- Execution segmentation.
- Pipeline organization.
- Physical execution parallelism.

An implementation may internally divide a 512-bit vector into smaller physical segments, provided that the complete architectural behavior is preserved.

### 16.9.11 Semantic Approval Boundary

SV-025 establishes the initial semantic closure of:

- VAND.
- VOR.
- VXOR.
- VNOT.

SV-025 does not establish:

- VSHL semantics.
- VSHR semantics.
- VSAR semantics.
- Full-register 512-bit logical operation classes.
- Opcode allocation.
- Binary instruction encoding.
- Encoding field positions or widths.
- RTL implementation.
- RTL qualification.
- Physical implementation.
- Synthesis authorization.

Any additional operation class or alternative logical behavior requires a separate architectural review and explicit approval.

## 16.10 Vector Permutation and Rearrangement

The N200 vector architecture provides vector permutation and rearrangement capabilities for changing the arrangement of vector elements without implicitly accessing memory.

These capabilities are architecturally distinct from:

- Masked execution, which determines whether an active destination lane is updated.
- Vector selection, which selects between vector source values according to Section 16.15.
- Vector memory operations, which access architectural memory.

The initial permutation and rearrangement operation classes are:

| Operation | Description | Initial architectural status |
|---|---|---|
| VPERM | General indexed permutation | Required capability |
| VGATHER | Indexed collection from one vector source | Required capability |
| VSLIDEUP | Move source elements toward higher lane indices | Required capability |
| VSLIDEDOWN | Move source elements toward lower lane indices | Required capability |
| VCOMPRESS | Compact selected source elements in lane order | Required capability |
| VEXPAND | Expand compacted source elements into selected lanes | Required capability |
| VSHUFFLE | Fixed-pattern element rearrangement | APPROVED — SV-024 |

The VSHUFFLE initial approved pattern inventory consists of:

- INTERLEAVE
- DEINTERLEAVE
- REVERSE

The operation inventory does not allocate opcodes or establish binary instruction encodings.

### 16.10.1 Common Architectural Constraints

All permutation and rearrangement operations must obey:

1. The active vector length defined by the architectural VLEN.
2. The element capacity of the selected numeric format.
3. The approved TAIL UNDISTURBED policy.
4. The approved mask-selection rules in Section 16.4.
5. Architectural source-before-destination writeback behavior.
6. Architectural register aliasing rules.
7. Precise exception requirements.
8. Preservation of unrelated architectural state.

An operation must not access inactive lanes or tail elements as implicit source or destination elements, except where an explicitly approved operation definition specifies the use of an active source element independently of destination predication.

If VLEN exceeds the capacity of the selected element format, the operation must follow SV-012.

No operation may silently truncate VLEN or reinterpret an invalid vector configuration.

Each operation must explicitly define its source operands, destination behavior, selection rules, predication support, and exception behavior.

### 16.10.2 Source Register and Aliasing Model

The initial VPERM and VGATHER operations use exactly one architectural data vector source register.

They must not implicitly read additional vector registers.

Their index or selector operand is separate from the data vector source and does not constitute an additional data vector source.

The initial operation model does not support multi-register data-source permutation or gathering.

Any future extension to multiple data vector sources requires explicit architectural review and approval.

For all permutation and rearrangement operations:

- Source operands must be read using their pre-instruction values.
- Destination writeback must not alter values still required from source operands.
- Source and destination register aliasing is permitted where the operation semantics allow it.
- Implementations must preserve identical architectural results whether or not source and destination registers alias.

Physical crossbars, lane networks, pipeline stages and internal register structures are implementation choices and do not alter the architectural contract.

### 16.10.3 VPERM — General Indexed Permutation

VPERM performs an indexed rearrangement of elements from one architectural vector source register.

Each evaluated destination lane obtains its value from the source lane identified by its corresponding index operand.

The source index is interpreted as an unsigned lane index.

A valid source index must identify an active source lane in the range:

`0 <= index < VLEN`

VPERM must not implicitly obtain elements from another vector register, memory, or a tail lane.

If an evaluated index is outside the valid active source range, the instruction must generate a precise vector index exception.

The exception must be detected before any destination vector write or other operation side effect occurs.

The exact exception encoding and priority remain governed by the exception architecture and SV-019.

### 16.10.4 VGATHER — Indexed Vector Collection

VGATHER collects elements from one architectural vector source register using an explicit vector index operand.

Each evaluated destination lane obtains the source element identified by its corresponding unsigned index value.

A valid index must satisfy:

`0 <= index < VLEN`

VGATHER is an intra-vector operation in its initial architectural form.

It does not perform memory gathering and does not issue implicit memory reads.

It does not access additional vector source registers.

An evaluated out-of-range index must generate a precise vector index exception before destination writeback or other operation side effects.

The instruction must not silently wrap, clamp, substitute zero, or use an implementation-defined value for an invalid index.

### 16.10.5 VSLIDEUP and VSLIDEDOWN

VSLIDEUP and VSLIDEDOWN move elements within the active vector range according to an explicit non-negative displacement.

For VSLIDEUP, an active destination lane `i` receives the pre-instruction source element at:

`i - displacement`

when `i >= displacement`.

Destination lanes for which no valid source lane exists preserve their previous destination values.

For VSLIDEDOWN, an active destination lane `i` receives the pre-instruction source element at:

`i + displacement`

when that source index is less than VLEN.

Destination lanes for which no valid source lane exists preserve their previous destination values.

The displacement does not authorize access to tail lanes, inactive lanes, or additional vector registers.

No zero-fill, wraparound, or implementation-defined substitution is implied for destination positions without a valid source.

Source-before-destination semantics apply when source and destination registers alias.

**Normative semantic closure:** The complete and controlling architectural contract for VSLIDEUP and VSLIDEDOWN is established by SV-030 in Section 16.10.20. Where this general description is less detailed than Section 16.10.20, the SV-030 contract governs displacement interpretation, no-op priority, predication, selective operand reads, destination preservation, dependencies, snapshots, atomic commitment, concurrency, exceptions, and completion behavior.

### 16.10.6 VCOMPRESS — Ordered Vector Compaction

VCOMPRESS compacts selected active elements from one vector source into consecutive destination lanes.

The instruction uses an explicitly selected architectural mask register as its selection operand.

The selection mask is interpreted according to the approved mask-to-lane mapping:

- A mask bit equal to 1 selects the corresponding active source lane.
- A mask bit equal to 0 excludes the corresponding active source lane.

Selected source elements must be written in ascending source lane order.

The first selected element is written to destination lane 0.

Each subsequent selected element is written to the next consecutive destination lane.

The destination lanes not written by the compacted result must preserve their previous values.

Tail lanes must preserve their previous values under TAIL UNDISTURBED.

The selection mask is an explicit operation operand. Its use does not modify the mask register.

VCOMPRESS selection semantics are distinct from optional instruction predication under SV-010.

Normative semantic closure: The complete and controlling architectural contract for VCOMPRESS is established by SV-031 in Section 16.10.21. Where this general description is less detailed than Section 16.10.21, the SV-031 contract governs selection cardinality, source ordering, destination mapping, mask interpretation, VLEN interaction, selective operand reads, destination preservation, dependencies, aliasing, snapshots, atomic commitment, concurrency, exceptions, and completion behavior.

### 16.10.7 VEXPAND — Ordered Vector Expansion

VEXPAND distributes compacted elements from one vector source into destination positions selected by an explicitly selected architectural mask register.

The instruction scans active destination lanes in ascending lane order.

For each selected destination lane, it consumes the next consecutive source element, beginning with source lane 0.

Selected destination lanes receive source elements in that same ascending order.

Destination lanes not selected by the mask preserve their previous values.

Tail lanes preserve their previous values under TAIL UNDISTURBED.

The selection mask is an explicit operation operand and is not modified by the operation.

VEXPAND selection semantics are distinct from optional instruction predication under SV-010.

Normative semantic closure: The complete and controlling architectural contract for VEXPAND is established by SV-031 in Section 16.10.21. Where this general description is less detailed than Section 16.10.21, the SV-031 contract governs selection cardinality, destination ordering, source consumption, mask interpretation, VLEN interaction, selective operand reads, destination preservation, dependencies, aliasing, snapshots, atomic commitment, concurrency, exceptions, and completion behavior.

### 16.10.8 Mask, VLEN and Tail Interaction

Permutation and rearrangement operations must respect the approved mask and tail rules.

The following requirements apply:

- Only active lanes within the valid VLEN range may be evaluated.
- Mask-disabled active destination lanes must preserve their previous values when the operation supports predication.
- Tail destination lanes must preserve their previous values.
- Tail lanes must not be read as implicit source elements.
- Tail lanes must not be written as destination elements.
- Mask bits outside the active vector range must not extend the active vector range.
- Selection masks used by VCOMPRESS and VEXPAND do not implicitly authorize tail access.
- A selection operand must not be confused with an execution-predication operand.

The exact predication support classification of each final instruction form must be stated explicitly in its instruction definition.

VSHUFFLE predication follows the specific rules in Section 16.10.15.2.

### 16.10.9 Invalid Indices and Precise Failure

For index-based permutation operations, an evaluated index outside the valid active source range must cause a precise vector index exception.

The instruction must not partially update its destination.

Before reporting the exception, the implementation must not perform:

- Partial destination vector writes.
- Mask register modifications.
- Memory reads or writes.
- Other externally visible operation side effects.

Exception state required to report the fault may be updated according to the applicable exception architecture.

Index values belonging exclusively to masked-disabled active lanes or tail lanes must not be evaluated as source indices.

The exact exception cause encoding and cross-class priority remain subject to DC-017 and the system exception architecture.

Vector lane-level exception selection and recovery behavior are defined in Section 16.18 (SV-019).

### 16.10.10 SV-024 — VSHUFFLE Semantic Definition

**Decision ID:** SV-024  
**Status:** APPROVED — SEMANTIC CLOSURE  
**Instruction:** VSHUFFLE

VSHUFFLE provides deterministic, fixed-pattern element rearrangement within a single 512-bit architectural vector register.

The initial approved semantic scope includes exactly three patterns:

- INTERLEAVE
- DEINTERLEAVE
- REVERSE

VSHUFFLE operates on one source vector register and produces one destination vector register.

The operation does not combine multiple source registers and does not access memory.

The source register is read from the architectural state existing before instruction execution.

Source/destination aliasing is permitted.

The destination update is atomic. No partial destination writeback is architecturally visible.

VSHUFFLE transfers element bit patterns without performing numeric arithmetic or conversion.

### 16.10.11 VSHUFFLE Explicit Control Parameters

Every VSHUFFLE operation requires two explicit parameters:

1. PATTERN
2. GROUP_SIZE

PATTERN must explicitly identify one of:

- INTERLEAVE
- DEINTERLEAVE
- REVERSE

GROUP_SIZE must explicitly identify one of:

- 2
- 4
- 8
- 16
- 32

Neither parameter may be inferred from the numeric element format or from unrelated global architectural state.

GROUP_SIZE is expressed in elements, not bits or bytes.

The selected PATTERN and GROUP_SIZE define the complete element rearrangement operation.

Any unsupported or invalid PATTERN or GROUP_SIZE must be rejected according to the exception rules in Section 16.10.15.

The binary encoding and field allocation remain pending encoding closure. This semantic definition does not allocate opcode values or encoding positions.

### 16.10.12 VSHUFFLE Group and Block Semantics

Let:

- `G` represent GROUP_SIZE.
- `VLEN` represent the active vector length.
- `src` represent the pre-instruction source vector.
- `dest` represent the destination vector.
- `b` represent the first logical lane of an independent block.
- `j` represent a local lane index within that block.

INTERLEAVE and DEINTERLEAVE operate on independent blocks containing `2G` elements.

REVERSE operates on independent blocks containing `G` elements.

All blocks begin at logical lane zero and are consecutive, complete, and non-overlapping.

No element may cross an independent block boundary.

For INTERLEAVE and DEINTERLEAVE, the active vector length must be divisible by `2G`.

For REVERSE, the active vector length must be divisible by `G`.

The required divisibility is evaluated against VLEN, not against the physical register width alone.

When `VLEN = 0`, VSHUFFLE is a valid no-op. No destination element is modified.

When VLEN is nonzero and does not contain a complete sequence of the required blocks, the instruction must raise a Vector Configuration Exception before destination modification.

The implementation must not silently discard incomplete elements, access elements beyond VLEN, or process a partial block.

### 16.10.13 INTERLEAVE Semantics

INTERLEAVE combines two consecutive groups of `G` elements within each independent block of `2G` elements.

For each block beginning at logical lane `b`, and for:

`0 <= j < G`

the resulting destination elements are defined as:

```text
dest[b + 2*j]     = src[b + j]
dest[b + 2*j + 1] = src[b + G + j]
```

The first source group occupies source lanes:

`b` through `b + G - 1`

The second source group occupies source lanes:

`b + G` through `b + 2G - 1`

The destination alternates elements from the first and second source groups.

The operation is independently repeated for every complete block of `2G` elements.

No element from one block may be interleaved with an element from another block.

### 16.10.14 DEINTERLEAVE and REVERSE Semantics

#### 16.10.14.1 DEINTERLEAVE

DEINTERLEAVE separates alternating elements of each independent block of `2G` elements into two consecutive destination groups of `G` elements.

For each block beginning at logical lane `b`, and for:

`0 <= j < G`

the resulting destination elements are defined as:

```text
dest[b + j]     = src[b + 2*j]
dest[b + G + j] = src[b + 2*j + 1]
```

The first destination group receives the even-positioned elements of the source block, using block-relative indices.

The second destination group receives the odd-positioned elements of the source block, using block-relative indices.

The operation is independently repeated for every complete block of `2G` elements.

No element from one block may be transferred into another block.

#### 16.10.14.2 REVERSE

REVERSE reverses the element order independently within each block of `G` elements.

For each block beginning at logical lane `b`, and for:

`0 <= j < G`

the resulting destination elements are defined as:

```text
dest[b + j] = src[b + G - 1 - j]
```

The operation is independently repeated for every complete block of `G` elements.

REVERSE does not reverse the entire vector as one implicit global operation unless the selected GROUP_SIZE and VLEN make the complete active vector exactly one block.

No element may cross an independent block boundary.

### 16.10.15 VSHUFFLE Configuration, Predication and Exception Semantics

#### 16.10.15.1 Configuration Validation

Before destination modification, VSHUFFLE must validate:

1. PATTERN identifies one of the three approved patterns.
2. GROUP_SIZE belongs to the approved set `{2, 4, 8, 16, 32}`.
3. VLEN is valid for the selected vector element format under SV-012.
4. VLEN satisfies the block divisibility requirement for the selected PATTERN and GROUP_SIZE.

The required block size is:

| PATTERN | Required block size | VLEN requirement |
|---|---:|---|
| INTERLEAVE | `2G` elements | `VLEN mod (2G) = 0` |
| DEINTERLEAVE | `2G` elements | `VLEN mod (2G) = 0` |
| REVERSE | `G` elements | `VLEN mod G = 0` |

A zero VLEN is valid and produces a no-op without destination modification.

#### 16.10.15.2 Explicit Predication

VSHUFFLE supports optional explicit instruction predication according to SV-010.

An instruction may execute:

- Without an execution mask; or
- With an explicitly selected architectural mask register M0–M7.

When an execution mask is selected, its bits control destination element writes.

A destination element whose corresponding execution-mask bit is zero must preserve its pre-instruction value.

A destination element whose corresponding execution-mask bit is one receives the result defined by the selected VSHUFFLE pattern.

Mask selection does not change the transformation equations or the source element mapping.

Source elements required by the selected transformation are read according to the pattern independently of whether the corresponding destination write is enabled.

The execution mask does not extend VLEN, authorize tail access, or permit incomplete blocks.

Tail elements remain undisturbed.

The execution mask register itself is not modified by VSHUFFLE.

#### 16.10.15.3 Bit-Preserving Element Transfer

VSHUFFLE performs element rearrangement only.

The source and destination use the same element format for a given operation.

Each transferred element preserves its complete bit representation.

VSHUFFLE does not perform:

- Numeric conversion.
- Floating-point arithmetic.
- Integer arithmetic.
- Rounding.
- Saturation.
- NaN canonicalization.
- Signed-zero normalization.
- Numeric interpretation or reinterpretation.

All element bit patterns, including special floating-point encodings, must be preserved exactly.

GROUP_SIZE is independent of the numeric element format.

#### 16.10.15.4 Source and Destination Aliasing

Source/destination register aliasing is permitted.

All source elements must be interpreted using the pre-instruction source register state.

The architectural result must be identical whether the source and destination register identifiers are equal or different.

An implementation must not expose intermediate rearrangement results through partial destination writes.

#### 16.10.15.5 Exception Conditions

The following conditions must be handled as specified:

| Condition | Required architectural exception or behavior |
|---|---|
| Unsupported PATTERN value | Illegal Instruction Exception |
| GROUP_SIZE outside the approved set | Vector Configuration Exception |
| Invalid VLEN under SV-012 | Vector Configuration Exception according to SV-012 |
| VLEN not divisible by the required block size | Vector Configuration Exception |
| VLEN equal to zero | Valid no-op; no exception |

All configuration validation must occur before destination modification.

If an exception occurs, no destination vector writeback may be committed.

Exception state and recovery behavior must follow the architectural rules established by SV-019.

The exact binary exception encoding remains subject to the system exception architecture.

### 16.10.16 VSHUFFLE Determinism and Architectural Commit

VSHUFFLE must produce deterministic architectural results for the same:

- Pre-instruction source vector state.
- VLEN.
- PATTERN.
- GROUP_SIZE.
- Execution-mask configuration, when present.

The result must not depend on physical lane scheduling, execution width, pipeline organization, or internal parallelism.

Each block is transformed independently according to the normative equations in Sections 16.10.13 and 16.10.14.

The complete destination result must be committed atomically after successful validation and execution.

Masked-disabled destination elements and tail elements must retain their pre-instruction values.

If validation or execution raises an architectural exception, the destination must remain architecturally unchanged.

No implementation may expose partially rearranged destination state.

### 16.10.17 VSHUFFLE Approval Boundary

SV-024 establishes semantic closure for the initial VSHUFFLE operation inventory and its three approved patterns:

- INTERLEAVE.
- DEINTERLEAVE.
- REVERSE.

The approval establishes the architectural behavior defined in Sections 16.10.10 through 16.10.16.

It does not establish:

- Opcode allocation.
- Binary instruction encoding.
- Encoding field positions or widths.
- RTL implementation.
- RTL qualification.
- Implementation verification.
- Physical implementation.
- Synthesis authorization.

Any additional VSHUFFLE pattern, multi-register source behavior, memory interaction, or alternative transformation mode requires a separate architectural review and explicit approval.

The initial SV-024 semantic scope must not be silently expanded by implementation choices.

### 16.10.18 SV-028 — VPERM Indexed Vector Permutation Semantics

**Decision ID:** SV-028  
**Decision:** VPERM Indexed Vector Permutation Semantics  
**Status:** APPROVED — SEMANTIC APPROVAL ONLY  
**Instruction:** VPERM

SV-028 establishes the complete initial architectural semantics of VPERM as an indexed permutation operation operating on one 512-bit architectural vector source register.

VPERM selects source elements through an explicit vector of unsigned indices and writes the selected elements into corresponding destination lanes.

The operation is an intra-vector permutation. It does not access memory and does not implicitly obtain elements from additional vector registers.

#### 16.10.18.1 Architectural Operand Model

VPERM uses three architectural vector register operands:

| Operand | Architectural role |
|---|---|
| VA | Source data vector |
| VB | Unsigned index vector |
| VD | Destination vector |

The architectural element organization is:

- VA contains the source data elements.
- VB contains one unsigned 8-bit index for each logical destination lane.
- VD receives the selected source data elements.

The index width is fixed at 8 bits and is independent of the data element width used by VA and VD.

The 8-bit index representation is an architectural operand interpretation, not a requirement to use an arithmetic Numeric Operation Profile.

VA and VD must use the same selected data element format and compatible element organization.

VB uses an 8-bit index organization and does not need to use the same element width as VA and VD.

The operation must not implicitly read another vector data source, access memory, or obtain source elements from tail lanes.

#### 16.10.18.2 Indexed Selection Semantics

For every active, execution-enabled destination lane `i`, VPERM obtains the unsigned index value from `VB[i]`.

The destination element is defined as:

`VD[i] = VA[unsigned(VB[i])]`

The selected source element is transferred without modification.

Each destination lane is evaluated independently using its corresponding index element.

The same source lane may be selected by multiple destination lanes.

Source lanes may be omitted from the result.

The operation does not require indices to be unique, sequential, monotonic, or ordered.

The operation must preserve the exact bit pattern of every selected source element.

No arithmetic, numeric conversion, rounding, saturation, normalization, sign extension, or floating-point interpretation is performed by the permutation itself.

#### 16.10.18.3 Index Width and Interpretation

Every index element in VB must be interpreted as an unsigned 8-bit integer.

The interpretation is independent of:

- The signedness of the source data format.
- The numerical interpretation of VA elements.
- The numerical interpretation of VD elements.
- The physical datapath width.
- Internal execution segmentation.

No sign extension is permitted when interpreting an index.

No modulo reduction, index wrapping, clamping, or implicit masking of index bits is permitted.

#### 16.10.18.4 Valid Index Range

An evaluated index must identify an active source lane within the valid architectural range:

`0 <= unsigned(VB[i]) < VLEN`

The source data element capacity is determined by the selected data element format.

The index vector uses its independent 8-bit element organization.

The operation must satisfy the architectural VLEN and capacity requirements established by SV-011 and SV-012.

An index identifying a lane outside the active source range is invalid even when that lane physically exists within the 512-bit vector register.

Tail elements, inactive lanes, and elements outside the active VLEN range must never be treated as valid source elements.

#### 16.10.18.5 Invalid Index and Exception Semantics

An evaluated index outside the valid active source range must generate a precise Vector Index Exception.

The operation must not silently:

- Wrap the index.
- Clamp the index to the last valid lane.
- Substitute zero.
- Substitute another source element.
- Read a tail element.
- Read an inactive lane.
- Use an implementation-defined value.

All evaluated indices must be validated before destination commitment.

If any evaluated index is invalid, the complete VPERM destination update must be suppressed.

The exact exception cause encoding and cross-class exception priority remain governed by the system exception architecture.

Lane-level exception selection and recovery must follow SV-019.

#### 16.10.18.6 Predication and Mask Selection

VPERM supports explicit instruction predication according to SV-010.

The instruction must explicitly identify the selected architectural mask register M0–M7.

The approved mask polarity applies:

- Mask bit equal to 1 enables execution for the corresponding destination lane.
- Mask bit equal to 0 disables execution for the corresponding destination lane.

A mask-disabled destination lane must preserve its pre-instruction value.

An index belonging exclusively to a mask-disabled destination lane must not be evaluated and must not generate an index exception.

Execution predication controls destination-lane evaluation and write permission.

It does not modify the selected mask register.

The selected mask register must remain architecturally unchanged by VPERM.

#### 16.10.18.7 VLEN and Element Capacity

VPERM must use the architectural VLEN state.

VLEN validation must follow SV-011 and SV-012.

The selected data element format determines the source and destination data-lane capacity.

The 8-bit index organization determines the index-vector capacity.

The effective operation must satisfy the capacity requirements of both operand organizations.

An invalid VLEN configuration must generate the applicable Vector Configuration Exception before destination modification.

VLEN equal to zero is a valid no-op.

For VLEN equal to zero:

- No index is evaluated.
- No source element is read.
- No destination element is modified.
- No index exception is generated.

VPERM must not silently truncate VLEN or reinterpret an invalid vector configuration.

#### 16.10.18.8 Tail and Inactive Element Preservation

VPERM must follow the approved TAIL UNDISTURBED policy established by SV-013.

Tail destination elements must preserve their pre-instruction values.

Tail elements must not be evaluated as source elements.

Mask-disabled active destination lanes must preserve their previous values.

Index values outside the active destination range must not be evaluated.

The operation must not extend the active vector range through index selection.

#### 16.10.18.9 Source Snapshot and Register Aliasing

Register aliasing is permitted among VA, VB, and VD.

The following configurations are valid:

- VA and VD are the same register.
- VB and VD are the same register.
- VA and VB are the same register.
- VA, VB, and VD are all the same register.

All source operands must be interpreted using their complete pre-instruction architectural register values.

When VA and VB alias, the same pre-instruction register bit pattern must be interpreted independently according to the respective data-source and 8-bit index operand organizations.

When VD aliases either source operand, destination writeback must not alter source values still required by the operation.

The architectural result must be identical whether the register identifiers alias or differ.

#### 16.10.18.10 Atomic Destination Commitment

VPERM must provide atomic architectural destination commitment.

The complete destination update must become architecturally visible only after:

1. VLEN and operand-capacity validation.
2. Predication determination.
3. Evaluation of all required source indices.
4. Validation of every evaluated index.
5. Successful completion of the permutation.

If an architectural exception occurs, VD must retain its complete pre-instruction architectural value.

No partially permuted destination state may become architecturally visible.

The selected mask register and all unrelated architectural state must remain unchanged.

Exception reporting and recovery must follow SV-019.

#### 16.10.18.11 Determinism and Execution Independence

VPERM must produce identical architectural results for identical:

- Pre-instruction VA state.
- Pre-instruction VB state.
- Pre-instruction VD state.
- VLEN value.
- Selected data element format.
- Explicit execution mask configuration.

The result must not depend on:

- Physical lane scheduling.
- Datapath width.
- Internal vector segmentation.
- Pipeline organization.
- Execution parallelism.
- Backpressure.
- Internal register-file organization.
- Implementation-specific permutation networks.

An implementation may use any internal permutation network or execution organization, provided that all architectural results, exceptions, and commitment behavior remain identical.

#### 16.10.18.12 Architectural Dependencies

SV-028 depends on the following approved architectural decisions:

| Decision | Dependency |
|---|---|
| SV-010 | Explicit per-instruction predication and mask selection |
| SV-011 | VLEN modification mechanism |
| SV-012 | VLEN range and capacity exception behavior |
| SV-013 | Vector tail preservation |
| SV-019 | Precise vector exceptions, destination preservation and recovery |
| SV-020 | Dependency, ordering and architectural commitment |
| SV-024 | Existing vector rearrangement and architectural preservation conventions |

These dependencies must be preserved.

SV-028 does not modify, supersede, or reopen any of these approved decisions.

#### 16.10.18.13 Verification Requirements

Architectural verification of VPERM must cover, at minimum:

- Unsigned 8-bit index interpretation.
- Valid indices at the first and last active source lanes.
- Invalid indices below and above the valid active source range.
- Repeated source indices.
- Omitted source lanes.
- Non-monotonic index sequences.
- Independent data and index element organizations.
- VLEN equal to zero.
- Maximum valid VLEN for each supported data element organization.
- Invalid VLEN and capacity configurations.
- Explicit predication using M0–M7.
- Mask-disabled lanes containing invalid index values.
- Tail preservation.
- VA/VD aliasing.
- VB/VD aliasing.
- VA/VB aliasing.
- Complete three-register aliasing.
- Atomic destination preservation after an invalid index.
- Precise exception reporting and recovery.
- Determinism across physical segmentation and execution scheduling.

Verification must establish architectural results and state transitions, not merely internal completion signals or exception indicators.

#### 16.10.18.14 SV-028 Approval Boundary

SV-028 has received explicit architectural approval and is closed at the semantic specification level.

The approval establishes semantic closure exclusively for VPERM as an indexed, intra-vector permutation operation using one data source vector, one unsigned 8-bit index vector, and one destination vector.

The approval establishes:

- Unsigned 8-bit index representation.
- Independent index and data element organizations.
- Per-destination-lane indexed selection.
- Duplicate and non-monotonic index support.
- Active source-range validation.
- Precise invalid-index exception behavior.
- Explicit predication under SV-010.
- VLEN and capacity behavior under SV-011 and SV-012.
- Tail preservation under SV-013.
- Source snapshots and register aliasing.
- Atomic destination commitment.
- Exception recovery under SV-019.
- Dependency and ordering compatibility under SV-020.
- Deterministic architectural behavior independent of implementation.

SV-028 does not establish:

- VGATHER semantic closure.
- VSLIDEUP or VSLIDEDOWN semantic closure.
- VCOMPRESS or VEXPAND semantic closure.
- Multi-register source permutation.
- Memory gathering or memory access.
- Additional index widths.
- Additional data element formats.
- Scalar permutation operations.
- Opcode allocation.
- Binary instruction encoding.
- Encoding field positions or widths.
- RTL implementation.
- RTL qualification.
- Implementation verification.
- Physical implementation.
- Synthesis authorization.

Any extension to these excluded operation classes or behaviors requires separate architectural review and explicit approval.

The approval of SV-028 establishes semantic approval only. It does not authorize RTL implementation, RTL qualification, physical implementation, or synthesis.

### 16.10.19 SV-029 — VGATHER Global Indexed Multi-Register Gather Semantics

**Decision ID:** SV-029  
**Decision:** VGATHER Global Indexed Multi-Register Gather Semantics  
**Status:** APPROVED — SEMANTIC APPROVAL ONLY  
**Instruction:** VGATHER

SV-029 establishes the architectural semantics of VGATHER as a global indexed, multi-register vector gather operation.

VGATHER selects data elements from any architectural vector register V0–V31 through two independent selector vectors. The selected elements are transferred into corresponding destination lanes without arithmetic or numeric conversion.

VGATHER is a register-to-register operation. It does not perform memory gathering, generate memory transactions, or implicitly access memory.

SV-029 explicitly extends the initial VGATHER requirements identified by SV-015. This extension does not modify or expand the single-source architectural scope of VPERM established by SV-028.

#### 16.10.19.1 Architectural Operand Model

VGATHER uses the following architectural operands:

| Operand | Architectural role |
|---|---|
| VR | Register selector vector |
| VL | Lane selector vector |
| VD | Destination vector |
| M0–M7 | Optional explicit execution mask |

VR and VL are independent 512-bit architectural vector registers.

Each selector vector contains 64 unsigned 8-bit selector elements.

For every logical destination lane `i`:

- `VR[i]` identifies the architectural source vector register.
- `VL[i]` identifies the logical source lane within that register.
- `VD[i]` receives the selected source element.

The two selector vectors use one byte per logical selector position, independently of the selected data element width.

The selector byte at position `i` in VR and the selector byte at position `i` in VL jointly identify the source element for destination lane `i`.

Selector positions are interpreted using the architectural little-endian vector element ordering.

Selector bytes above the active VLEN range are not evaluated.

The operation may obtain source elements from any architectural vector register V0–V31.

The destination may also be any architectural vector register V0–V31.

#### 16.10.19.2 Global Register Selection Semantics

The register selector identifies one architectural vector register from the complete VRF:

`0 <= register_index <= 31`

The selected source register is:

`SourceRegister(i) = VR[unsigned(i)]`

where `i` identifies the corresponding logical selector position and `VR[i]` is interpreted as an unsigned 8-bit value.

The lane selector identifies the source element within the selected register:

`0 <= lane_index < VLEN`

The selected source element is:

`SourceElement(i) = V[SourceRegister(i)][unsigned(VL[i])]`

For every participating destination lane, VGATHER transfers the selected source element into the corresponding destination lane.

The source register may differ independently for every destination lane.

The operation permits:

- Multiple destination lanes selecting the same source register.
- Multiple destination lanes selecting the same source lane.
- Multiple destination lanes selecting the same register/lane combination.
- Arbitrary ordering of selected registers.
- Arbitrary ordering of selected lanes.
- Omission of any source register or source lane.
- Selection from any valid architectural vector register V0–V31.

No sequential, monotonic, unique, or contiguous selection pattern is required.

The operation shall not implicitly read all 32 vector registers. Only registers selected by participating destination lanes constitute data sources.

#### 16.10.19.3 Selector Representation and Interpretation

Both selector vectors use an independent unsigned 8-bit element organization.

The register selector byte identifies a vector register in the range V0–V31.

The lane selector byte identifies a logical source lane in the range `0` through `VLEN-1`.

Selector interpretation shall not depend on:

- The signedness of the selected data format.
- The selected data element width.
- The numeric interpretation of source elements.
- The physical datapath width.
- Internal vector segmentation.
- The physical organization of the register file.

No sign extension, modulo reduction, index wrapping, clamping, or implicit masking of selector values is permitted.

Selector values are evaluated only for participating destination lanes.

A selector associated with a mask-disabled lane or a tail lane shall not be evaluated.

#### 16.10.19.4 Element Organization and Format Selection

VGATHER shall use an explicit instruction-selected element organization or format.

This selection determines:

- The selected data element representation.
- The element width.
- The logical lane organization.
- The maximum physical element capacity within a 512-bit vector register.

The same selected element organization applies to all source data registers and the destination for a given VGATHER instruction.

The architecture does not assign permanent format metadata to individual vector registers.

The element organization selector is independent of the two 8-bit selector-vector organizations.

VGATHER performs bit-preserving data transport only. It does not perform arithmetic, floating-point operations, numeric conversion, rounding, saturation, normalization, sign extension, or zero extension.

Consequently, VGATHER does not require an arithmetic Numeric Operation Profile.

The selected element organization must have an authoritative architectural representation and must be explicitly authorized for VGATHER. Inclusion in a global format evaluation set does not by itself authorize its use.

An unsupported or invalid element organization shall generate the applicable precise Vector Configuration Exception before destination modification.

The exact set of formats authorized for VGATHER remains subject to the authoritative numeric-format inventory and applicable architectural approval.

#### 16.10.19.5 VLEN and Physical Capacity Validation

VGATHER shall use the architectural VLEN value applicable to the instruction under SV-011 and SV-020.

For a selected element width `W`, the physical data-element capacity is:

`Capacity = 512 / W`

The instruction shall satisfy:

`0 <= VLEN <= Capacity`

The selector vectors retain their independent 64-element byte organization. Their physical selector capacity does not increase the data-element capacity of the selected source registers.

The selected element organization and VLEN shall be validated before selector evaluation or destination modification.

An invalid element organization or VLEN/capacity configuration shall generate the applicable precise Vector Configuration Exception.

The instruction shall not silently truncate VLEN, wrap selector values, clamp the active range, or access elements beyond the valid capacity.

VLEN equal to zero is a valid no-op, subject to the global element-organization and capacity validation requirements.

#### 16.10.19.6 Optional Predication and Mask Selection

VGATHER supports optional explicit instruction predication.

The instruction may execute:

1. Without a selected mask, in which case all destination lanes within VLEN are enabled.
2. With an explicitly selected architectural mask register M0–M7.

When predication is selected, the instruction must identify the exact mask register.

Mask polarity follows SV-010:

- Mask bit equal to 1 enables the corresponding destination lane.
- Mask bit equal to 0 disables the corresponding destination lane.

The selected mask controls destination-lane participation only.

A mask-disabled destination lane shall preserve its pre-instruction value.

A selector associated with a disabled destination lane shall not be evaluated and shall not generate a selector exception.

The mask does not implicitly filter or predicate the selected source register or source lane. Once a valid source element is selected for an enabled destination lane, the complete selected element is read.

When predication is selected and VLEN is greater than zero, the selected mask register is an architectural read dependency, including when all active destination lanes are disabled.

When VLEN is zero, no destination lane participates. No mask data read is required to determine lane participation, and no selector or data-source dependency is generated. Global element-organization and capacity validation remains mandatory.

The selected mask register is never modified by VGATHER.

#### 16.10.19.7 Tail and Disabled-Lane Preservation

VGATHER shall preserve the TAIL UNDISTURBED behavior established by SV-013.

The following destination state must remain unchanged:

- Active destination lanes disabled by the selected execution mask.
- Tail elements outside VLEN.
- Elements outside the selected element capacity.

The operation shall not extend the active destination range through selector values.

A selected source lane must be within the valid active source range. Tail or inactive source elements shall not be treated as valid source elements.

When VGATHER performs a partial destination update, the preserved destination elements must retain their correct pre-instruction architectural values.

#### 16.10.19.8 Selector Validation and Precise Exception Semantics

Only participating destination lanes shall undergo selector validation.

For each participating lane `i`, the architecture shall validate:

1. The register selector `VR[i]`.
2. The lane selector `VL[i]`.

A register selector outside V0–V31 is invalid.

A lane selector outside `0 <= lane_index < VLEN` is invalid.

Invalid selectors shall generate the applicable precise operand/index exception under the existing vector and system exception architecture.

No new exception class or exception cause encoding is established by SV-029.

The operation shall use the following deterministic validation priority:

1. Validate the selected element organization.
2. Validate VLEN and physical element capacity.
3. Traverse participating destination lanes in ascending logical lane order.
4. For each participating lane, validate its register selector first.
5. If the register selector is valid, validate its lane selector.
6. Report the first exception encountered under this ordering.

This lane-major priority is instruction-specific and does not redefine the global priority between exception classes established by the system exception architecture.

A selector belonging to a disabled lane or tail lane shall not generate an exception.

VGATHER shall not silently:

- Wrap an invalid register selector.
- Clamp an invalid register selector.
- Wrap an invalid lane selector.
- Clamp an invalid lane selector.
- Substitute zero.
- Substitute another source register or lane.
- Read a tail element.
- Use an implementation-defined source value.

If an exception occurs, the destination shall retain its complete pre-instruction architectural value.

No partial destination update is permitted.

#### 16.10.19.9 VLEN Zero and No-Operation Cases

When VLEN equals zero:

- No destination lane participates.
- No selector byte is evaluated.
- No source data register is read.
- No mask data read is required.
- No selector or data-source dependency is generated.
- No selector exception is generated.
- No destination read or write dependency is required.
- No destination element is modified.

The global element-organization and capacity validations remain applicable.

When VLEN is greater than zero but the selected mask disables every active destination lane:

- No destination lane participates in data selection.
- No selector byte is evaluated.
- No source data register is read.
- No selector exception is generated.
- The selected mask register remains an architectural read dependency.
- No destination update occurs.
- No destination read or write dependency is required.

Both cases are architecturally defined no-operations after the required global configuration validation.

#### 16.10.19.10 Dynamic Source Dependencies

VGATHER has dynamic vector data-source dependencies.

The effective source-register set is determined by the register selectors of participating destination lanes.

Only vector registers selected by at least one participating lane are data-source dependencies.

Registers not selected by any participating lane:

- Do not generate data-source read dependencies.
- Do not participate in source-element validation.
- Do not require source snapshots.
- Do not block otherwise independent operations.
- Cannot generate exceptions from their contents.

When multiple participating lanes select the same source register, the dependency on that register is consolidated.

When multiple participating lanes select the same source element, the selected value must be identical for all such lanes under the instruction's consistent architectural source view.

The selected mask register, when predication is enabled and VLEN is greater than zero, is a separate architectural read dependency.

The register selector and lane selector vectors are also architectural read dependencies whenever at least one destination lane participates.

VGATHER shall respect the RAW, WAR and WAW dependency rules established by SV-020.

#### 16.10.19.11 Selector Capture, Source Snapshots and Aliasing

VGATHER shall behave as if it uses one consistent pre-instruction architectural view of all operands required by the operation.

The architecture requires the following logical guarantees:

1. The applicable VLEN and selected execution-mask state are stable for the instruction.
2. The register-selector and lane-selector values used by the instruction are captured consistently.
3. The effective source-register set is determined from those selector values.
4. The selected source-register values are obtained from the correct architecturally preceding state.
5. Every selected source element is interpreted using the selected element organization.
6. The complete destination result is prepared before architectural commitment.

The architecture does not mandate a particular physical capture pipeline, snapshot buffer, scoreboard, dependency table, or register-renaming mechanism.

Register aliasing is permitted among:

- VR and VL.
- VR and VD.
- VL and VD.
- Any selected source register and VD.
- Any selected source register and either selector register.
- Registers serving more than one of these architectural roles.

When one architectural vector register serves simultaneously as a selector vector and as a selected data source, all uses shall observe the same consistent pre-instruction architectural bit pattern, interpreted independently according to each operand role.

When VD aliases a selector or selected source register, destination commitment shall not alter any operand value still required by the instruction.

Repeated selections shall use the same captured architectural source value.

Aliasing shall not change the defined result.

#### 16.10.19.12 Destination Dependencies and Atomic Commitment

VGATHER shall provide atomic architectural destination commitment consistent with SV-019 and SV-020.

A destination write dependency exists when VGATHER performs an effective destination update.

A destination read dependency is required when the operation must preserve existing destination elements during a partial update, including:

- Mask-disabled active destination lanes.
- Tail elements outside VLEN.
- Elements outside the selected physical element capacity.

When every destination element within the selected capacity is replaced and no tail or other destination element must be preserved, a destination read dependency is not required solely for preservation.

When VLEN equals zero or all active lanes are disabled, no destination update occurs and no destination read or write dependency is required.

The destination read dependency, when required, is distinct from source-data dependencies. It exists to preserve the correct pre-instruction destination state.

The complete architectural destination update shall become visible only after:

1. Global element-organization validation.
2. VLEN and capacity validation.
3. Determination of the participating destination lanes.
4. Validation of every evaluated selector.
5. Consistent capture of all required source values.
6. Preparation of the complete destination result.
7. Successful completion of the operation.

If any exception occurs before commitment, VD shall retain its complete pre-instruction architectural value.

No partially gathered destination state may become architecturally visible.

The operation is architecturally atomic even if its internal physical execution spans multiple cycles or segments.

#### 16.10.19.13 Concurrency and Dependency Transition Guarantees

VGATHER shall preserve correct architectural dependencies while dynamically determining its source-register set.

The architecture requires the following observable guarantees:

- Selector values cannot be changed by a conflicting instruction in a manner that alters the source-register set after the instruction has established its selector view.
- A selected source value cannot be replaced by a conflicting write before VGATHER obtains the architecturally correct source value.
- Required source dependencies shall be established before protection associated with selector capture is released.
- Duplicate source-register dependencies shall be consolidated.
- Dependencies required for destination preservation shall remain valid until the destination update is safely committed or the instruction aborts.
- Independent instructions may execute concurrently when no architectural dependency or commitment constraint prevents it.
- Dependency handling shall not introduce architectural deadlock.

These requirements define the architectural result and dependency-transition guarantees. They do not prescribe a physical two-phase pipeline or any specific microarchitectural structure.

All dependency behavior shall remain consistent with SV-020.

#### 16.10.19.14 VLEN Stability

VGATHER shall use the VLEN value architecturally applicable to its position in the ordered instruction stream.

The selected VLEN interpretation shall remain stable for the complete logical operation, including:

- Element-capacity validation.
- Destination-lane participation.
- Selector evaluation.
- Source-lane validation.
- Source dependency determination.
- Destination preservation.
- Architectural commitment.

A later VLEN modification shall not retroactively alter the meaning of an already ordered VGATHER instruction.

VLEN dependency and ordering behavior shall follow SV-020.

This requirement defines architectural stability and does not mandate physical capture or storage of VLEN in a particular implementation structure.

#### 16.10.19.15 Determinism and Physical Implementation Independence

VGATHER shall produce identical architectural results and exception outcomes for identical:

- Pre-instruction selector-vector states.
- Pre-instruction selected source-register states.
- Pre-instruction destination state.
- VLEN value.
- Selected element organization.
- Predication configuration.
- Architectural dependency and ordering conditions.

The result shall not depend on:

- Physical lane scheduling.
- Execution-unit count.
- Datapath width.
- Internal vector segmentation.
- Pipeline depth.
- Source-register file banking.
- Physical register-file organization.
- Internal gather-network topology.
- Backpressure or execution latency.
- The order in which independent physical reads complete.

An implementation may use any internal gather network, buffering, forwarding, register renaming, or execution organization, provided that all architectural results, exceptions, dependencies, and commitment behavior remain identical.

#### 16.10.19.16 Explicit Separation from Memory Gathering and VPERM

VGATHER is a register-to-register operation.

It shall not:

- Generate memory reads.
- Generate memory writes.
- Generate memory transactions.
- Interpret selectors as memory addresses.
- Implicitly access memory.
- Depend on memory transaction completion.
- Modify memory state.

Memory gathering and memory scatter behavior remain governed by SV-018 and the applicable memory architecture.

VGATHER is also distinct from VPERM:

- VPERM selects elements from one vector data source register.
- VGATHER selects elements from a dynamically determined set of vector data source registers.
- VPERM uses one index vector.
- VGATHER uses independent register-selector and lane-selector vectors.
- VPERM remains limited to its approved intra-vector permutation semantics.

SV-029 does not modify, supersede, or expand the VPERM semantics established by SV-028.

#### 16.10.19.17 Mandatory Architectural Verification Requirements

Architectural conformance verification for VGATHER shall include, at minimum:

1. Selection from V0 and V31.
2. Selection from every valid architectural source register V0–V31.
3. Invalid register selector values below and above the valid range.
4. Valid lane selector values at lane zero and the last active lane.
5. Invalid lane selectors below and above the valid active range.
6. Independent register-selector and lane-selector interpretation.
7. Unsigned 8-bit selector interpretation.
8. Selector organization independent of data element width.
9. Every element organization explicitly authorized for VGATHER.
10. Unsupported and invalid element organization handling.
11. Maximum valid VLEN for every authorized element width.
12. Invalid VLEN/capacity configurations.
13. VLEN equal to zero.
14. VLEN equal to one.
15. VLEN equal to the maximum valid capacity.
16. Optional predication without a selected mask.
17. Optional predication using every valid mask register M0–M7.
18. Mask-disabled lanes containing invalid register selectors.
19. Mask-disabled lanes containing invalid lane selectors.
20. All-active-lanes-disabled behavior.
21. Tail preservation.
22. Destination preservation during partial updates.
23. Destination read dependency when preservation is required.
24. Absence of unnecessary destination dependencies for no-operation cases.
25. Repeated selection of the same source register.
26. Repeated selection of the same source lane.
27. Repeated selection of the same register/lane combination.
28. Selection from multiple source registers in one operation.
29. Dynamic source dependency tracking.
30. No dependency on unselected source registers.
31. Duplicate dependency consolidation.
32. VR/VL aliasing.
33. VR/VD aliasing.
34. VL/VD aliasing.
35. Selected-source/VD aliasing.
36. A register serving simultaneously as selector and source.
37. Complete pre-instruction source snapshot behavior.
38. Atomic destination commitment.
39. Destination preservation after invalid selectors.
40. Deterministic lane-major exception selection.
41. Register-selector-before-lane-selector priority within each lane.
42. Precise exception reporting and recovery under SV-019.
43. RAW, WAR and WAW dependency behavior under SV-020.
44. VLEN ordering and stability under SV-020.
45. Concurrent execution of independent operations.
46. Correct behavior under conflicting selector and source writes.
47. Bit-preserving transfer for every authorized element width.
48. No arithmetic conversion, rounding, saturation, or normalization.
49. No memory transactions or memory side effects.
50. Determinism across physical segmentation, execution scheduling, and implementation latency.

Verification shall use an independent architectural reference model and shall establish complete architectural results and state transitions. Internal completion signals alone are insufficient evidence of conformance.

These requirements define future conformance obligations. They do not establish that an RTL implementation has already passed verification.

#### 16.10.19.18 SV-029 Approval Boundary

SV-029 has received explicit architectural approval and is closed at the semantic decision level.

The approval establishes:

- Global indexed selection across architectural vector registers V0–V31.
- Two independent 512-bit selector vectors.
- Unsigned 8-bit register and lane selectors.
- Explicit element organization and format selection.
- Separation of element organization from arithmetic Numeric Operation Profiles.
- Bit-preserving register-to-register element transfer.
- Optional explicit predication using M0–M7.
- VLEN and physical-capacity validation.
- Tail and mask-disabled destination preservation.
- Deterministic selector validation and precise exception behavior.
- Dynamic source-register dependencies.
- Selector and source snapshots.
- Register aliasing.
- Conditional destination read dependencies for preservation.
- Atomic architectural destination commitment.
- VLEN stability.
- Concurrency and dependency-transition guarantees.
- Implementation-independent architectural behavior.
- Explicit separation from memory gathering and VPERM.

SV-029 does not establish:

- Memory gather or scatter semantics.
- Memory addressing or memory transactions.
- Arithmetic or numeric conversion semantics.
- Approval of every evaluated numeric format.
- New architectural vector registers.
- New mask registers.
- New exception classes or cause encodings.
- Opcode allocation.
- Binary instruction encoding.
- Instruction field positions or widths.
- RTL implementation.
- RTL qualification.
- Implementation verification.
- Physical implementation.
- Synthesis authorization.

The approval extends the initial VGATHER requirements of SV-015 but does not modify the approved VPERM semantics of SV-028.

SV-029 establishes semantic approval only. It does not authorize RTL implementation, RTL qualification, physical implementation, or synthesis.

### 16.10.20 SV-030 — VSLIDEUP and VSLIDEDOWN Semantic Closure

**Decision ID:** SV-030  
**Decision:** VSLIDEUP and VSLIDEDOWN Semantic Closure  
**Status:** APPROVED — SEMANTIC APPROVAL ONLY  
**Instructions:** VSLIDEUP, VSLIDEDOWN

#### 16.10.20.1 Architectural Scope

SV-030 establishes the complete architectural semantics of VSLIDEUP and VSLIDEDOWN.

Both instructions perform register-to-register vector element movement within the active vector range.

They do not perform arithmetic, numeric conversion, memory access, tensor operations, or DMA operations.

The instructions operate on:

- One architectural vector source register.
- One architectural vector destination register.
- One scalar displacement register selected from R0–R31.
- One explicit element-organization parameter.
- An optional explicitly selected execution mask M0–M7, when predication is enabled.

The source and destination may identify the same architectural vector register.

The instructions preserve the exact bits of every transferred element.

#### 16.10.20.2 Element Organization

Both instructions require an explicit element-organization selector.

The selected organization determines:

- Logical element width.
- Number of elements available in the 512-bit architectural vector register.
- Mapping between logical element indices and physical bit positions.
- Applicable vector capacity validation.

Only element organizations admitted by the N200 architecture are permitted.

The source and destination shall use exactly the same element organization.

The selected organization and VLEN must satisfy the capacity constraints established by SV-012.

An incompatible organization or invalid capacity configuration shall generate the applicable architectural exception before execution side effects.

The organization selector is independent of Numeric Operation Profiles.

A Numeric Operation Profile shall not be inferred to select or modify the element organization.

SV-030 does not introduce additional numeric formats or approve new numeric format combinations.

Element movement is bit-preserving and performs no numeric conversion, extension, truncation, rounding, saturation, or normalization.

The selector's binary representation and encoding remain subject to the later ISA encoding closure process.

#### 16.10.20.3 Displacement Operand

The displacement is obtained from one explicitly selected scalar architectural register R0–R31.

The displacement is interpreted as an unsigned 32-bit integer.

The complete 32-bit value shall be used.

The architecture shall not:

- Truncate the displacement.
- Reduce the displacement modulo VLEN.
- Reduce the displacement modulo the element width.
- Interpret the displacement as a byte offset.
- Apply implementation-defined displacement transformations.

The displacement is measured exclusively in logical elements.

Its meaning remains independent of the selected element width.

The displacement value shall be captured before instruction execution and remain stable throughout the operation.

A RAW dependency shall be established on the selected scalar register whenever its value is required.

The instruction does not modify the scalar displacement register.

#### 16.10.20.4 VSLIDEUP Source Mapping

For each logical destination lane i within VLEN:

If:

`i >= displacement`

the destination receives the pre-instruction source element at:

`SourceIndex(i) = i - displacement`

If:

`i < displacement`

no valid source element exists for that destination position.

The destination position shall preserve its previous architectural value.

No zero-fill, wraparound, repeat-last-element behavior, or implementation-defined substitution is permitted.

#### 16.10.20.5 VSLIDEDOWN Source Mapping

For each logical destination lane i within VLEN:

A source element exists only when:

`i < VLEN - displacement`

When this condition is satisfied, the source index is:

`SourceIndex(i) = i + displacement`

The calculation shall use non-modular mathematical index semantics.

No unsigned index overflow or wraparound is permitted.

When no valid source element exists, the destination position shall preserve its previous architectural value.

No zero-fill, wraparound, repeat-last-element behavior, or implementation-defined substitution is permitted.

#### 16.10.20.6 Predication and Mask Interaction

Optional explicit predication shall follow SV-010.

When predication is enabled, exactly the explicitly selected architectural mask register M0–M7 shall be used.

The mask controls destination-lane updates only.

Mask interpretation shall be restricted to logical positions within VLEN.

The mask shall not:

- Modify displacement.
- Modify source index calculation.
- Select source registers.
- Authorize access outside VLEN.
- Modify mask register contents.

A source element may be read even when the mask bit corresponding to that source lane is disabled, provided that the source element contributes to an enabled destination update.

Mask bits are evaluated according to destination positions, not source positions.

When predication is disabled, no mask register is read and no mask dependency is generated.

When predication is enabled, only the selected mask register is read.

#### 16.10.20.7 Selective Source Access

Source reads shall be limited to elements that can contribute to an effective destination update.

The following rules apply:

| Destination condition | Source read | Destination update |
|---|---|---|
| Mask-disabled destination | No | No |
| Mask-enabled destination with valid source | Yes | Yes |
| Mask-enabled destination without valid source | No | No |
| Position outside VLEN | No | No |

A mask-disabled destination shall preserve its previous value.

A destination position without a valid source shall preserve its previous value.

The source mask bit at the corresponding source index shall not suppress a source read required by an enabled destination.

No source element outside VLEN or outside the selected element organization's valid capacity may be accessed.

No architecturally observable speculative source read is permitted.

#### 16.10.20.8 Tail Preservation

Both instructions shall comply with SV-013.

Tail elements outside VLEN shall remain undisturbed.

The instructions shall not:

- Read source tail elements.
- Write destination tail elements.
- Extend VLEN implicitly.
- Modify tail values through zero-fill or other substitution.

Tail preservation is mandatory independently of predication.

Preserving tail elements does not create an additional architectural RAW dependency on the destination.

An implementation may use internal physical mechanisms to preserve tail bits, provided that no additional architectural dependency is exposed and the complete architectural value remains correct.

#### 16.10.20.9 No-Operation Conditions and Evaluation Priority

The instructions shall perform global configuration validation before evaluating no-operation conditions.

Global validation includes:

- Element-organization validity.
- Source and destination organization compatibility.
- VLEN architectural validity.
- Element-capacity validation under SV-012.

An invalid configuration shall generate the applicable precise architectural exception.

A no-operation condition shall not suppress a required configuration exception.

After successful global validation, the following priority applies:

**Case 1 — VLEN equals zero**

The instruction completes as a valid no-op.

No displacement register is read.

No mask register is read.

No vector source or destination register is read.

No vector register is modified.

No corresponding operand dependency is generated.

**Case 2 — VLEN greater than zero**

The selected scalar displacement register is read and its value is captured.

A RAW dependency is established on that register.

**Case 3 — Displacement greater than or equal to VLEN**

The instruction completes as a valid no-op.

No mask register is read.

No vector source or destination register is read.

No vector register is modified.

No displacement exception is generated.

**Case 4 — Displacement equals zero**

The instruction completes as a valid no-op.

No mask register is read.

No vector source or destination register is read.

No vector register is modified.

The displacement scalar RAW dependency remains applicable.

**Case 5 — Zero less than displacement and displacement less than VLEN**

The instruction evaluates its optional execution mask and performs the required selective source reads and destination updates.

#### 16.10.20.10 Fully Disabled Execution Mask

When explicit predication is enabled and every mask bit corresponding to a destination position within VLEN is disabled:

- The instruction is valid.
- The selected mask register is read.
- No vector source elements are read.
- The destination is not read.
- The destination is not modified.
- No vector RAW, WAR, or WAW dependency is generated by the instruction.
- No exception is generated merely because no destination lane is enabled.

#### 16.10.20.11 Architectural Dependency Rules

All dependencies shall comply with SV-020.

The following dependency rules apply:

| Condition | Displacement RAW | Mask RAW | Source RAW | Destination RAW | Destination WAW |
|---|---|---|---|---|---|
| VLEN = 0 | No | No | No | No | No |
| Displacement >= VLEN | Yes | No | No | No | No |
| Displacement = 0 | Yes | No | No | No | No |
| All mask bits disabled within VLEN | Yes | Yes | No | No | No |
| No enabled destination has a valid source | Yes | If predicated | No | No | No |
| Effective destination updates | Yes | If predicated | If source elements are required | If active destination positions must be preserved | Yes |

The destination RAW dependency is required when an effective operation must preserve one or more destination positions within the active vector range.

Tail preservation does not independently generate an architectural destination RAW dependency.

A destination WAW dependency is required whenever at least one destination element is effectively updated.

Source RAW dependencies shall identify the source register and source values actually required by the operation.

WAR and WAW dependencies involving other architectural resources remain governed by SV-020.

No dependency shall be generated for an architectural operand that the applicable no-op condition makes unnecessary to read.

#### 16.10.20.12 Aliasing and Snapshot Semantics

Source/destination register aliasing is permitted.

All required source values shall represent the architectural state preceding the instruction.

The displacement value, applicable VLEN, selected mask state, element organization, and required source values shall remain logically stable throughout execution.

Destination updates shall not alter source values still required by the operation.

When source and destination alias, all source reads shall use the pre-instruction architectural snapshot.

The operation shall not observe a mixture of incompatible architectural versions of its operands.

#### 16.10.20.13 Validation and Exception Behavior

Configuration and capacity validation shall follow SV-012.

Precise exception and recovery behavior shall follow SV-019.

An invalid configuration shall be reported before destination commitment.

Absence of a valid source lane is not an exception.

A displacement greater than or equal to VLEN is not an exception.

A zero displacement is not an exception.

An exception before commitment shall prevent all destination updates.

No partial destination state may become architecturally visible.

Recovery and restart behavior shall follow the applicable SV-019 mechanisms.

#### 16.10.20.14 Atomic Destination Commitment

Both instructions require atomic architectural destination commitment.

All effective destination updates shall become architecturally visible as one operation.

The commit shall preserve every destination element that is not authorized for modification.

If an exception occurs before successful commitment, the complete pre-instruction destination value shall remain architecturally preserved.

Internal execution may span multiple cycles, segments, lanes, or physical processing units.

Internal partial execution shall not authorize partial architectural destination writeback.

#### 16.10.20.15 Concurrency and Architectural Isolation

Concurrent VSLIDEUP and VSLIDEDOWN operations shall comply with SV-020.

Each operation shall use a coherent architectural snapshot of its required operands.

The architecture shall prohibit combining operand versions from incompatible architectural states.

Concurrent operations shall not observe each other's partially committed destination state.

RAW, WAR, and WAW dependencies shall preserve the correct source values and architectural write ordering.

The order of physical completion shall not independently determine architectural commitment order.

Each instruction retains its own atomicity and precise exception boundary.

Snapshot and dependency mechanisms shall not prescribe a specific physical implementation.

#### 16.10.20.16 Determinism and Implementation Independence

The architectural result shall be deterministic.

Equivalent instructions operating on equivalent initial architectural states shall produce identical architectural results.

The result shall not depend on:

- Number of physical vector execution units.
- Physical VRF organization.
- Internal lane distribution.
- Datapath width.
- Pipeline depth.
- Scheduling strategy.
- Internal memory architecture.
- Compiler or microarchitectural optimization.

Implementations may use different execution mechanisms only when they preserve the complete architectural contract.

#### 16.10.20.17 Architectural State Preservation

VSLIDEUP and VSLIDEDOWN shall not modify:

- Scalar registers.
- VLEN.
- Mask registers.
- Arithmetic flags.
- Numeric architectural state.
- Vector registers other than the explicitly selected destination.
- Memory.
- Tensor architectural state.
- DMA architectural state.

The instructions do not initiate memory transactions or tensor/DMA operations.

Only the architectural reads, dependencies, exception state when applicable, and destination updates explicitly defined by SV-030 are permitted.

#### 16.10.20.18 Architectural Completion

An instruction is architecturally completed only after:

1. Required global validation succeeds.
2. Required operand snapshots are coherent and valid.
3. All effective source mappings have been evaluated.
4. All effective destination updates have been prepared.
5. The atomic destination commit has completed, when updates exist.

A valid no-op may complete without vector destination commitment.

An exception shall terminate the operation through the applicable exception mechanism and shall not be reported as successful completion.

Physical execution completion alone does not establish architectural completion.

#### 16.10.20.19 Approval Boundary

SV-030 establishes semantic approval for VSLIDEUP and VSLIDEDOWN.

It does not establish:

- Opcode allocation.
- Binary instruction encoding.
- Encoding field positions or widths.
- RTL implementation.
- RTL qualification.
- Implementation verification.
- Physical implementation.
- Synthesis authorization.
- Achievement of the 300 MHz target.

All such activities remain subject to their independent architectural, implementation, verification, and authorization gates.

**SV-030 Status:** APPROVED — SEMANTIC APPROVAL ONLY.

**Synthesis authorization:** NOT APPROVED.

### 16.10.21 SV-031 — VCOMPRESS and VEXPAND Semantic Closure

**Decision ID:** SV-031  
**Decision:** VCOMPRESS and VEXPAND Semantic Closure  
**Status:** APPROVED — SEMANTIC APPROVAL ONLY  
**Instructions:** VCOMPRESS, VEXPAND

#### 16.10.21.1 Architectural Scope

SV-031 establishes the complete architectural semantics of VCOMPRESS and VEXPAND.

Both instructions perform ordered, register-to-register vector element rearrangement within the active vector range.

They do not perform arithmetic, numeric conversion, memory access, tensor operations, or DMA operations.

Both instructions operate on:

- One architectural vector source register.
- One architectural vector destination register.
- One explicitly selected architectural mask register M0–M7.
- One explicit element-organization parameter.
- The architectural VLEN state.

The source and destination registers may identify the same architectural vector register.

Both instructions preserve the exact bits of every transferred element.

The selected mask register is an operation-selection operand. It is not an independent execution-predication mechanism.

SV-031 does not define an additional execution-predication operand for either instruction.

#### 16.10.21.2 Element Organization

Both instructions require an explicit element-organization selector.

The selected organization determines:

- Logical element width.
- Number of elements available in the 512-bit architectural vector register.
- Mapping between logical element indices and physical bit positions.
- Applicable vector capacity validation.

Only element organizations admitted by the N200 architecture are permitted.

The source and destination shall use exactly the same element organization.

The selected organization and VLEN must satisfy the capacity constraints established by SV-012.

An incompatible organization or invalid capacity configuration shall generate the applicable architectural exception before execution side effects.

The organization selector is independent of Numeric Operation Profiles.

A Numeric Operation Profile shall not be inferred to select or modify the element organization.

SV-031 does not introduce additional numeric formats or approve new numeric format combinations.

Element movement is bit-preserving and performs no numeric conversion, extension, truncation, rounding, saturation, or normalization.

The selector's binary representation and encoding remain subject to the later ISA encoding closure process.

#### 16.10.21.3 Selection Mask

Both instructions require exactly one explicitly selected architectural mask register M0–M7.

The mask is evaluated only for logical positions within VLEN.

A mask bit equal to 1 identifies a selected position.

A mask bit equal to 0 identifies an unselected position.

Mask bits outside VLEN shall not participate in the operation and shall not extend the active vector range.

The selected mask register is read-only for both instructions.

Neither instruction modifies the mask register.

The mask has different architectural roles:

- VCOMPRESS interprets the mask as a source-element selection map.
- VEXPAND interprets the mask as a destination-position selection map.

The mask must not be interpreted as an additional execution-predication operand.

No second mask or independent predication mechanism is defined in the initial instruction forms.

#### 16.10.21.4 VCOMPRESS — Ordered Vector Compaction

VCOMPRESS compacts selected elements from one architectural vector source register into consecutive destination positions beginning at logical destination lane zero.

The instruction evaluates the selected mask bits in ascending logical source-lane order.

For each source lane i within VLEN:

- If the corresponding mask bit is 1, the source element is selected.
- If the corresponding mask bit is 0, the source element is excluded.

Let K be the number of selected source elements within VLEN.

The selected elements shall be transferred in ascending source-lane order.

The first selected source element shall be written to destination lane zero.

Each subsequent selected source element shall be written to the next consecutive destination lane.

The effective destination range is:

`0 <= destination_index < K`

The mapping is defined by the ordered sequence of selected source lanes. If the selected source lanes are:

`S0, S1, ..., S(K-1)`

then the destination mapping is:

`VD[j] = VA[Sj]`, for `0 <= j < K`.

No selected source element may be reordered, duplicated, omitted, or substituted.

Destination positions from K through VLEN-1 shall preserve their pre-instruction architectural values.

Destination tail elements outside VLEN shall remain undisturbed.

VCOMPRESS shall not zero-fill the unused destination positions.

VCOMPRESS shall not wrap, repeat, or substitute source elements.

Only selected source elements that contribute to the compacted result may be read.

No source element outside VLEN may be accessed.

#### 16.10.21.5 VEXPAND — Ordered Vector Expansion

VEXPAND distributes consecutive source elements into destination positions selected by the explicitly selected architectural mask register.

The instruction evaluates destination mask bits in ascending logical destination-lane order.

Let K be the number of selected destination positions within VLEN.

The instruction consumes source elements beginning at logical source lane zero.

For each selected destination position, the next consecutive source element shall be transferred.

If the selected destination positions are:

`D0, D1, ..., D(K-1)`

then the destination mapping is:

`VD[Dj] = VA[j]`, for `0 <= j < K`.

Selected destination positions shall receive source elements in ascending source-lane order.

The instruction shall not reorder, duplicate, omit, or substitute the consumed source elements.

Destination positions whose corresponding mask bit is zero shall preserve their pre-instruction architectural values.

Destination tail elements outside VLEN shall remain undisturbed.

VEXPAND shall not zero-fill unselected destination positions.

VEXPAND shall not read source elements beyond the K elements required by the selected destination positions.

The maximum required source index is K-1 when K is greater than zero.

Because K cannot exceed VLEN, every required source element must be within the active vector range after successful global validation.

#### 16.10.21.6 Selection Cardinality and Boundary Conditions

The selection cardinality K is the number of mask bits equal to 1 within VLEN.

The following conditions apply:

- `0 <= K <= VLEN`.
- VCOMPRESS writes exactly K consecutive destination elements beginning at lane zero.
- VEXPAND writes exactly K destination elements selected by the mask.
- Both operations preserve the relative logical order of transferred elements.
- Neither operation accesses inactive lanes or tail elements.

When K equals zero:

- The instruction is a valid no-op after successful global validation.
- The selected mask register has been read to establish K.
- No vector source element is read.
- No destination vector element is read.
- No destination vector element is written.
- No vector source or destination dependency is generated.
- No exception is generated merely because the mask selects no elements.

When K equals VLEN:

- Every active source position is selected by VCOMPRESS.
- Every active destination position is selected by VEXPAND.
- Both operations transfer exactly VLEN elements.
- The logical element order remains unchanged.
- No active destination position requires preservation.

A zero-length VLEN is handled separately under the no-operation priority established in Section 16.10.21.10.

#### 16.10.21.7 Mask, VLEN and Tail Interaction

Both instructions shall comply with SV-010, SV-011, SV-012 and SV-013.

Only mask bits corresponding to logical positions within VLEN may be evaluated.

Mask bits outside VLEN shall not:

- Select additional source elements.
- Select additional destination positions.
- Increase K.
- Extend VLEN.
- Authorize access to tail elements.

VCOMPRESS selection is based on source positions.

VEXPAND selection is based on destination positions.

The two interpretations shall remain architecturally distinct.

Neither instruction supports an additional independent execution-predication mask.

Unselected destination positions shall preserve their previous architectural values.

Tail elements outside VLEN shall remain undisturbed independently of mask contents.

Tail preservation does not create an additional architectural RAW dependency on the destination.

An implementation may use internal physical mechanisms to preserve tail bits, provided that no additional architectural dependency is exposed and the complete architectural value remains correct.

#### 16.10.21.8 Selective Operand Access

Operand reads shall be limited to values required to produce the effective architectural result.

For VCOMPRESS:

| Condition | Mask read | Source read | Destination update |
|---|---|---|---|
| VLEN = 0 | No | No | No |
| K = 0 | Yes | No | No |
| Selected source lane | Yes | Yes | Corresponding compacted destination |
| Unselected source lane | Yes | No | No source contribution |
| Position outside VLEN | No evaluation | No | No |

For VEXPAND:

| Condition | Mask read | Source read | Destination update |
|---|---|---|---|
| VLEN = 0 | No | No | No |
| K = 0 | Yes | No | No |
| Selected destination lane | Yes | Corresponding consecutive source lane | Yes |
| Unselected destination lane | Yes | No additional source element | No |
| Position outside VLEN | No evaluation | No | No |

For both instructions:

- The selected mask register is read only when VLEN is greater than zero and global validation succeeds.
- Source elements are read only when they contribute to effective destination updates.
- No architecturally observable speculative source read is permitted.
- No source tail element may be read.
- No destination tail element may be written.
- No additional vector source register may be accessed.

#### 16.10.21.9 Global Configuration Validation

Both instructions shall perform global configuration validation before evaluating no-operation conditions.

Global validation includes:

- Element-organization validity.
- Source and destination organization compatibility.
- VLEN architectural validity.
- Element-capacity validation under SV-012.
- Valid selection-mask register identification.

An invalid configuration shall generate the applicable precise architectural exception.

A no-operation condition shall not suppress a required configuration exception.

The number of selected mask bits shall be calculated only after successful global configuration validation.

No invalid configuration may be silently accepted because the selected mask happens to contain zero bits.

#### 16.10.21.10 No-Operation Conditions and Evaluation Priority

The following evaluation priority applies after successful global configuration validation.

**Case 1 — VLEN equals zero**

The instruction completes as a valid no-op.

No mask register is read.

No vector source or destination register is read.

No vector register is modified.

No mask, source, or destination dependency is generated.

**Case 2 — VLEN greater than zero**

The explicitly selected mask register is read.

Only mask bits corresponding to positions within VLEN are evaluated.

K is determined from those bits.

A RAW dependency is established on the selected mask register.

**Case 3 — K equals zero**

The instruction completes as a valid no-op.

No vector source elements are read.

No destination vector elements are read.

No destination vector elements are written.

No vector source or destination dependency is generated.

The mask RAW dependency remains applicable.

**Case 4 — K greater than zero**

The instruction prepares the ordered source-to-destination mapping defined by the applicable VCOMPRESS or VEXPAND semantics.

Only required source elements and destination preservation state may be accessed.

The instruction proceeds to atomic destination commitment after successful preparation and validation.

#### 16.10.21.11 Architectural Dependency Rules

All dependencies shall comply with SV-020.

The following dependency rules apply:

| Condition | Mask RAW | Source RAW | Destination RAW | Destination WAW |
|---|---|---|---|---|
| VLEN = 0 | No | No | No | No |
| K = 0 | Yes | No | No | No |
| VCOMPRESS, 0 < K < VLEN | Yes | Selected source elements | Yes, for active destination positions K through VLEN-1 | Yes |
| VCOMPRESS, K = VLEN | Yes | All active source elements | No | Yes |
| VEXPAND, 0 < K < VLEN | Yes | Source elements 0 through K-1 | Yes, for unselected active destination positions | Yes |
| VEXPAND, K = VLEN | Yes | All active source elements | No | Yes |

The destination RAW dependency is required when one or more active destination positions must preserve their previous architectural values.

Tail preservation does not independently generate an architectural destination RAW dependency.

A destination WAW dependency is required whenever at least one destination element is effectively updated.

Source RAW dependencies shall identify the source values actually required by the operation.

The selected mask register shall generate a RAW dependency whenever it is read.

No dependency shall be generated for an architectural operand that the applicable no-op condition makes unnecessary to read.

WAR and WAW dependencies involving other architectural resources remain governed by SV-020.

#### 16.10.21.12 Aliasing and Snapshot Semantics

Source/destination register aliasing is permitted.

All required source values shall represent the architectural state preceding the instruction.

The following architectural state shall remain logically stable throughout execution:

- VLEN.
- Selected mask state.
- Element organization.
- Required source values.
- Pre-instruction destination values required for preservation.

When source and destination alias, all source reads shall use the pre-instruction architectural snapshot.

Destination updates shall not alter source values still required by the operation.

The operation shall not observe a mixture of incompatible architectural versions of its operands.

Snapshot and dependency mechanisms shall comply with SV-020.

#### 16.10.21.13 Atomic Destination Commitment

Both instructions require atomic architectural destination commitment.

All effective destination updates shall become architecturally visible as one operation.

The commit shall preserve every destination element that is not authorized for modification.

For VCOMPRESS, all destination elements from K through VLEN-1 shall preserve their pre-instruction values.

For VEXPAND, all unselected destination elements within VLEN shall preserve their pre-instruction values.

All destination tail elements shall preserve their pre-instruction values.

If an exception occurs before successful commitment, the complete pre-instruction destination value shall remain architecturally preserved.

Internal execution may span multiple cycles, segments, lanes, or physical processing units.

Internal partial execution shall not authorize partial architectural destination writeback.

#### 16.10.21.14 Exception and Recovery Behavior

Configuration and capacity validation shall follow SV-012.

Precise exception and recovery behavior shall follow SV-019.

Invalid organization, incompatible source/destination organization, or invalid VLEN/capacity configuration shall be reported before destination commitment.

A zero selection cardinality is not an exception.

No valid selection pattern shall generate an exception merely because some active destination positions remain unchanged.

An exception before commitment shall prevent all destination updates.

No partial destination state may become architecturally visible.

Recovery and restart behavior shall follow the applicable SV-019 mechanisms.

#### 16.10.21.15 Concurrency and Architectural Isolation

Concurrent VCOMPRESS and VEXPAND operations shall comply with SV-020.

Each operation shall use a coherent architectural snapshot of its required operands.

The architecture shall prohibit combining operand versions from incompatible architectural states.

Concurrent operations shall not observe each other's partially committed destination state.

RAW, WAR, and WAW dependencies shall preserve the correct source values and architectural write ordering.

The order of physical completion shall not independently determine architectural commitment order.

Each instruction retains its own atomicity and precise exception boundary.

Snapshot and dependency mechanisms shall not prescribe a specific physical implementation.

#### 16.10.21.16 Determinism and Implementation Independence

The architectural result shall be deterministic.

Equivalent instructions operating on equivalent initial architectural states shall produce identical architectural results.

The result shall not depend on:

- Number of physical vector execution units.
- Physical VRF organization.
- Internal lane distribution.
- Datapath width.
- Pipeline depth.
- Scheduling strategy.
- Internal memory architecture.
- Compiler or microarchitectural optimization.

Implementations may use different execution mechanisms only when they preserve the complete architectural contract.

#### 16.10.21.17 Architectural State Preservation

VCOMPRESS and VEXPAND shall not modify:

- Scalar registers.
- VLEN.
- Mask registers.
- Arithmetic flags.
- Numeric architectural state.
- Vector registers other than the explicitly selected destination.
- Memory.
- Tensor architectural state.
- DMA architectural state.

The instructions do not initiate memory transactions or tensor/DMA operations.

Only the architectural reads, dependencies, exception state when applicable, and destination updates explicitly defined by SV-031 are permitted.

#### 16.10.21.18 Architectural Completion

An instruction is architecturally completed only after:

1. Required global validation succeeds.
2. Required operand snapshots are coherent and valid.
3. The selected mask has been evaluated when required.
4. The ordered source-to-destination mapping has been evaluated.
5. All effective destination updates have been prepared.
6. The atomic destination commit has completed, when updates exist.

A valid no-op may complete without vector destination commitment.

An exception shall terminate the operation through the applicable exception mechanism and shall not be reported as successful completion.

Physical execution completion alone does not establish architectural completion.

#### 16.10.21.19 Approval Boundary

SV-031 establishes semantic approval for VCOMPRESS and VEXPAND.

It does not establish:

- Opcode allocation.
- Binary instruction encoding.
- Encoding field positions or widths.
- RTL implementation.
- RTL qualification.
- Implementation verification.
- Physical implementation.
- Synthesis authorization.
- Achievement of the 300 MHz target.

All such activities remain subject to their independent architectural, implementation, verification, and authorization gates.

**SV-031 Status:** APPROVED — SEMANTIC APPROVAL ONLY.

**Synthesis authorization:** NOT APPROVED.

## 16.11 Vector Reduction Operations

### 16.11.1 Operation Inventory

The initial vector reduction operation inventory is:

| Operation | Description |
|---|---|
| VREDUCE_ADD | Sum participating elements |
| VREDUCE_MUL | Product of participating elements |
| VREDUCE_MIN | Minimum participating element |
| VREDUCE_MAX | Maximum participating element |
| VREDUCE_AND | Bitwise AND reduction |
| VREDUCE_OR | Bitwise OR reduction |
| VREDUCE_XOR | Bitwise XOR reduction |

These operations initially consume one architectural vector source register.

Multi-source reduction operations are outside the scope of this decision and require separate architectural review and approval.

### 16.11.2 Architectural Reduction Order

A reduction shall evaluate participating elements in ascending architectural lane order:

`lane 0, lane 1, ..., lane (VLEN - 1)`

Only lanes within the active VLEN range and enabled by the explicitly selected instruction mask participate.

For floating-point reductions, the architectural result shall be equivalent to a sequential left-to-right reduction in ascending lane order, using the precision and rounding points defined by the applicable numeric operation profile.

An implementation MAY use parallel execution, reduction trees, pipelining, multiple execution units or other physical optimizations.

Such implementation techniques MUST preserve the exact architectural result defined by the sequential lane-order contract and the applicable numeric operation profile.

An implementation MUST NOT change the architectural result by freely reassociating or reordering floating-point reduction operations.

### 16.11.3 Numeric Precision and Operation Profiles

The applicable numeric operation profile is authoritative for:

- Operand representation and precision.
- Intermediate operation precision.
- Accumulator precision.
- Result representation and precision.
- Rounding mode.
- Rounding points.
- Overflow and underflow behavior.
- NaN and infinity behavior.
- Subnormal handling.
- Numeric exception behavior.

No universal accumulator precision or global rounding rule is established by this section.

No universal modular integer overflow behavior is established by this section.

Each supported operation and numeric format combination MUST reference an applicable numeric operation profile before its numeric behavior can be considered fully specified.

The ISA MUST NOT silently substitute implementation-defined precision, rounding or exceptional-value behavior.

### 16.11.4 Destination and Architectural State

A reduction instruction shall identify an explicit scalar architectural destination register.

The instruction produces one architectural scalar result.

The result representation and numeric interpretation shall be defined by the applicable operation and numeric profile.

The instruction MUST preserve:

- Its source vector register.
- All vector mask registers.
- The architectural VLEN state.
- All unrelated scalar and vector registers.
- Unrelated architectural state.

The scalar destination MUST be updated only after successful completion of the reduction.

If the instruction raises an exception, the previous destination value MUST remain unchanged.

### 16.11.5 VLEN, Mask and Tail Interaction

Reduction participation is restricted to architectural lanes in the interval:

`[0, VLEN - 1]`

A lane participates only when its corresponding bit in the explicitly selected mask register is enabled.

The following rules apply:

- Mask-disabled lanes do not participate.
- Lanes outside VLEN do not participate.
- Tail elements do not participate.
- The selected mask register is read but not modified.
- VLEN is read but not modified.
- Source vector elements are not modified.

These rules preserve the approved architectural behavior established by SV-010, SV-012 and SV-013.

If VLEN is invalid for the selected element format, the instruction shall follow the Vector Configuration Exception behavior established by SV-012.

### 16.11.6 Empty Reduction Behavior

An empty reduction occurs when no lane participates.

This includes:

- VLEN equal to zero.
- All lanes within VLEN disabled by the selected mask.

The following identity behavior is established:

| Operation | Empty reduction result |
|---|---|
| VREDUCE_ADD | Additive identity, positive zero for floating-point profiles |
| VREDUCE_MUL | Multiplicative identity, one |
| VREDUCE_AND | All bits set to one across the operation element width |
| VREDUCE_OR | All bits set to zero |
| VREDUCE_XOR | All bits set to zero |
| VREDUCE_MIN | Empty Reduction Exception |
| VREDUCE_MAX | Empty Reduction Exception |

Identity values MUST be represented according to the operation's applicable numeric format and profile.

For VREDUCE_MIN and VREDUCE_MAX, an empty reduction MUST raise an Empty Reduction Exception.

For an empty-reduction exception:

- The scalar destination MUST remain unchanged.
- No partial result may become architecturally visible.
- The source vector and mask registers MUST remain unchanged.
- VLEN MUST remain unchanged.
- Unrelated architectural state MUST remain unchanged, except for the exception state required to report the fault.

Exception encoding, priority and reporting fields remain subject to the applicable exception architecture specification.

### 16.11.7 Floating-Point Exceptional Values

Floating-point reductions shall follow the applicable numeric operation profile for:

- NaN values.
- Signaling NaNs.
- Positive and negative infinity.
- Positive and negative zero.
- Subnormal values.
- Overflow and underflow.
- Floating-point exception conditions.

This section does not independently define universal MIN/MAX NaN behavior or override numeric exception rules.

The prescribed ascending architectural lane order remains mandatory even when the implementation executes the operation using physically parallel resources.

### 16.11.8 Bitwise Reduction Domain

VREDUCE_AND, VREDUCE_OR and VREDUCE_XOR operate bitwise on integer elements.

These operations MUST NOT be applied to floating-point element formats under this initial architectural definition.

Their element width and result interpretation shall be determined by the instruction's declared numeric format and applicable operation definition.

### 16.11.9 Precise Completion and Exceptions

A reduction instruction shall have precise architectural completion behavior.

If an exception occurs:

- No partial reduction result may be committed.
- The scalar destination MUST retain its previous value.
- The source vector MUST remain unchanged.
- Mask registers MUST remain unchanged.
- VLEN MUST remain unchanged.
- Unrelated architectural state MUST remain unchanged, except for the exception state required to report the fault.

Exception classification, encoding, priority and reporting are delegated to the applicable exception architecture specification.

### 16.11.10 Architectural Decision Status

The requirements defined in Sections 16.11.1 through 16.11.9 are approved under decision SV-016.

Approval establishes architectural semantics only.

It does not establish:

- Opcode allocation.
- Binary instruction encoding.
- RTL implementation.
- Implementation verification.
- Performance qualification.
- Synthesis authorization.

## 16.12 Vector Widening and Narrowing Conversions

### 16.12.1 Purpose and Scope

This section defines the architectural semantics for vector element-width conversion operations.

It covers:

- Integer widening conversions.
- Integer narrowing conversions.
- Floating-point widening and narrowing conversions.
- Explicit conversion segment selection.
- Integer narrowing modes.
- Masked conversion execution.
- VLEN and tail interaction.
- Precise exception behavior.
- Atomic destination updates.
- Source and destination register aliasing.

This section defines conversion semantics only.

Widening arithmetic operations, including widening addition and widening multiplication, are outside the scope of this section. Their semantics belong to the vector arithmetic operation inventory and the applicable Numeric Operation Profiles.

Conversion semantics MUST NOT be interpreted as arithmetic result-width semantics.

No opcode assignment, instruction encoding, binary field position, or RTL implementation is defined here.

### 16.12.2 Architectural Register Width

The architectural vector register width is 512 bits.

Each conversion instruction operates on one 512-bit architectural source register and produces at most one 512-bit architectural destination register.

A conversion instruction MUST NOT produce an architectural result wider than 512 bits.

Results requiring 1024 bits or more, including multi-register results and register groups, are outside the current SV-017 scope.

Any future extension supporting wider architectural conversion results requires a separate architectural review and explicit approval.

### 16.12.3 Supported Conversion Ratios

SV-017 defines two conversion-width ratios:

- 2× conversion.
- 4× conversion.

For 2× conversion, source and destination element widths differ by a factor of two.

For 4× conversion, source and destination element widths differ by a factor of four.

Other conversion ratios are not established by this decision.

The legality of a specific source/destination format combination MUST be established by an explicitly approved Numeric Operation Profile.

### 16.12.4 Conversion Capacity

The maximum number of logical conversion elements is determined by the wider element width.

The conversion capacity is:

`Cconv = 512 / max(SourceElementWidth, DestinationElementWidth)`

Where:

- `SourceElementWidth` is the source element width in bits.
- `DestinationElementWidth` is the destination element width in bits.
- `Cconv` is the maximum number of logical conversion elements.

The instruction MUST NOT evaluate more than `Cconv` logical elements.

The architectural VLEN MUST satisfy:

`0 <= VLEN <= Cconv`

If VLEN exceeds Cconv, the instruction MUST generate a Vector Configuration Exception according to SV-012.

The exception MUST occur before architectural destination modification or memory side effects.

### 16.12.5 Explicit Segment Selection

Conversion segment selection MUST be explicit.

No implicit segment selection is permitted.

For widening conversions:

**2× widening**

- The 512-bit source register is divided into two 256-bit segments.
- The segment selector range is 0–1.
- The selected 256-bit source segment is converted.
- The resulting elements are written into the destination register starting at logical lane zero.
- The unselected source segment is not evaluated.

**4× widening**

- The 512-bit source register is divided into four 128-bit segments.
- The segment selector range is 0–3.
- The selected 128-bit source segment is converted.
- The resulting elements are written into the destination register starting at logical lane zero.
- The unselected source segments are not evaluated.

For narrowing conversions:

**2× narrowing**

- The complete 512-bit source register is the conversion source.
- The conversion result is written into one explicitly selected 256-bit destination segment.
- The destination segment selector range is 0–1.
- The unselected destination segment remains unchanged.

**4× narrowing**

- The complete 512-bit source register is the conversion source.
- The conversion result is written into one explicitly selected 128-bit destination segment.
- The destination segment selector range is 0–3.
- The unselected destination segments remain unchanged.

No implicit segment selection, destination compaction, or modification of unselected segments is permitted.

### 16.12.6 Logical and Physical Lane Mapping

Mask and VLEN indexing MUST use logical conversion lane indices.

The mask bit corresponding to logical conversion lane `i` is mask bit `i`.

Mask indexing MUST NOT depend on the physical offset of the selected register segment.

For widening conversions:

`SourcePhysicalLane(i) = SegmentIndex * Cconv + i`

`DestinationPhysicalLane(i) = i`

For narrowing conversions:

`SourcePhysicalLane(i) = i`

`DestinationPhysicalLane(i) = SegmentIndex * Cconv + i`

These mappings define the architectural relationship between logical conversion lanes and physical vector-register lanes.

Implementations MUST preserve these mappings regardless of internal datapath organization.

### 16.12.7 Integer Widening Semantics

Integer widening MUST use an explicitly defined source signedness.

For signed integer sources:

- Widening MUST use sign extension.
- The source sign bit MUST be replicated into the additional destination bits.

For unsigned integer sources:

- Widening MUST use zero extension.
- Additional destination bits MUST be zero.

Source signedness MUST NOT be inferred from the destination format.

Destination signedness and numeric interpretation MUST be explicitly defined.

When source and destination numeric interpretations differ, the applicable Numeric Operation Profile MUST define the conversion behavior.

When the source value is representable in the destination format under the approved conversion profile, widening MUST preserve its numeric value exactly.

No undocumented intermediate conversion or precision stage is permitted.

The source register MUST remain unchanged.

### 16.12.8 Integer Narrowing Modes

Integer narrowing MUST identify one of the following explicit conversion modes.

#### Ordinary Narrowing

Ordinary narrowing preserves the numeric value when representable in the destination format.

When the source value is not representable, the behavior MUST be defined by an explicitly approved Numeric Operation Profile.

The architecture MUST NOT assume implicit:

- Modular wraparound.
- Truncation.
- Saturation.
- Clamping.

If no approved Numeric Operation Profile defines the applicable conversion, the combination is not authorized for execution.

#### Saturating Narrowing

Saturating narrowing clamps values outside the destination representable range.

For an n-bit signed destination:

`Minimum = -2^(n-1)`

`Maximum = 2^(n-1) - 1`

For an n-bit unsigned destination:

`Minimum = 0`

`Maximum = 2^n - 1`

Values below the destination minimum MUST produce the minimum representable destination value.

Values above the destination maximum MUST produce the maximum representable destination value.

For signed-to-unsigned conversion, negative values MUST clamp to zero.

Saturation MUST be explicitly selected.

No conversion may silently apply saturation.

#### Exception Narrowing

Exception narrowing generates an architectural exception when a source value is not representable in the destination format.

On exception:

- The destination MUST remain unchanged.
- No partial destination write is permitted.
- Source registers MUST remain unchanged.
- Mask registers MUST remain unchanged.
- VLEN MUST remain unchanged.
- Exception reporting MUST follow the exception architecture.

### 16.12.9 Floating-Point Conversion Semantics

Floating-point conversion semantics are governed exclusively by the N200 Numeric Architecture Specification and the applicable approved Numeric Operation Profile.

The Numeric Architecture Specification is authoritative for:

- Source and destination floating-point formats.
- Source precision.
- Destination precision.
- Intermediate precision.
- Rounding modes.
- Rounding points.
- Overflow.
- Underflow.
- NaN behavior.
- Signaling NaN behavior.
- Infinity handling.
- Subnormal handling.
- Exceptional values.
- Floating-point exception behavior.

SV-017 MUST NOT establish a universal floating-point conversion rule.

Floating-point widening MUST NOT be assumed to preserve the value exactly in every format combination.

Floating-point narrowing MUST NOT introduce undocumented precision or rounding stages.

Implicit floating-point saturation is prohibited unless an explicitly approved Numeric Operation Profile permits it.

Integer-to-floating-point and floating-point-to-integer conversions MUST use explicitly approved Numeric Operation Profiles.

### 16.12.10 Masked Conversion Execution

Conversion instructions supporting predication MUST identify the mask register explicitly according to SV-010.

The selected mask is interpreted using logical conversion lane indices.

For each logical conversion lane:

- Mask bit `1` enables conversion.
- Mask bit `0` disables conversion.

A masked-off lane MUST preserve its previous destination value.

A masked-off lane MUST NOT generate conversion side effects or conversion exceptions.

Masked-off source elements MUST NOT be evaluated for conversion purposes.

Mask registers MUST remain unchanged unless an explicitly defined instruction independently specifies a mask-result operation.

SV-017 conversion instructions do not modify mask registers.

### 16.12.11 VLEN and Tail Semantics

Conversion instructions MUST obey the architectural VLEN rules defined by SV-011, SV-012, and SV-013.

Only logical conversion lanes in the range:

`0 <= i < VLEN`

may participate in conversion.

Lanes outside VLEN MUST remain undisturbed.

For widening:

- Only the selected source segment and active logical lanes may be evaluated.
- Destination lanes outside the active conversion range MUST remain unchanged.

For narrowing:

- Only active logical source lanes may be evaluated.
- Destination lanes outside the selected segment's active conversion range MUST remain unchanged.
- Unselected destination segments MUST remain unchanged.

Tail handling MUST NOT be interpreted as implicit zeroing, compaction, or destination initialization.

### 16.12.12 Source and Destination Aliasing

Source and destination vector registers MAY identify the same architectural register.

When aliasing occurs:

- All source operands MUST be read from their pre-instruction architectural values.
- Source values MUST be captured before any architectural destination update.
- Destination modifications MUST be committed atomically.
- Unselected destination segments MUST preserve their previous values.

An implementation MUST NOT allow an early destination write to alter source values required by the same instruction.

### 16.12.13 Atomicity and Destination Commit

A conversion instruction MUST provide an architecturally atomic destination update.

The destination MUST be updated only after all participating conversion lanes have completed successfully.

If an architectural exception occurs in any participating lane:

- No partial conversion result may be committed.
- The destination register MUST retain its pre-instruction architectural value.
- Source registers MUST remain unchanged.
- Mask registers MUST remain unchanged.
- VLEN MUST remain unchanged.

The implementation MAY use internal parallel or staged execution, provided the architectural result satisfies these atomicity requirements.

### 16.12.14 Precise Conversion Exceptions

Conversion exceptions MUST be precise.

A conversion instruction MUST NOT expose partially completed architectural results.

The following rules apply:

1. Invalid VLEN MUST generate the Vector Configuration Exception defined by SV-012.
2. Integer exception narrowing MUST preserve the destination when a participating value is not representable.
3. Floating-point exceptions MUST follow the applicable approved Numeric Operation Profile.
4. Masked-off lanes MUST NOT generate conversion exceptions.
5. Lanes outside VLEN MUST NOT be evaluated.
6. An exception MUST prevent destination commit.
7. Source registers, mask registers, and VLEN MUST remain unchanged.

Exception identifiers, priorities, reporting state, and architectural delivery mechanisms are defined by the N200 Exception and Interrupt Architecture.

SV-017 does not independently assign exception codes or priorities.

### 16.12.15 Conversion Legality

A conversion operation is architecturally legal only when all applicable requirements are satisfied:

- The conversion ratio is supported by SV-017.
- Source and destination formats are explicitly identified.
- Source and destination element widths are compatible with the selected ratio.
- Segment selection is explicit and within range.
- VLEN does not exceed the conversion capacity.
- The operation is compatible with the selected mask behavior.
- Numeric semantics are defined by an explicitly approved Numeric Operation Profile.
- Required exception behavior is defined by the exception architecture.

A format combination MUST NOT become legal merely because its source and destination widths are physically compatible.

If the required Numeric Operation Profile does not exist or has not been approved, the conversion combination remains unsupported.

SV-017 approval does not constitute approval of every possible format combination.

### 16.12.16 Separation from Widening Arithmetic

SV-017 defines widening and narrowing conversions.

It does not define widening arithmetic operations.

The following operations are outside this section:

- Widening addition.
- Widening subtraction.
- Widening multiplication.
- Widening multiply-accumulate.
- Arithmetic operations producing extended-width results.
- Arithmetic operations requiring multiple destination registers.

Their semantics MUST be defined through the vector arithmetic operation inventory and applicable Numeric Operation Profiles.

Conversion width and arithmetic result width MUST remain separate architectural concepts.

No widening arithmetic operation may inherit SV-017 conversion semantics without an explicit architectural decision.

### 16.12.17 Architectural Decision Record

SV-017 — Vector Widening and Narrowing Conversion Semantics

Status: APPROVED

The approved architectural decisions establish:

1. Support for 2× and 4× conversion ratios.
2. Explicit source and destination segment selection.
3. A maximum architectural conversion result width of 512 bits per instruction.
4. Integer widening using explicit sign or zero extension.
5. Three explicit integer narrowing modes:
   - Ordinary narrowing.
   - Saturating narrowing.
   - Exception narrowing.
6. Floating-point conversion governed exclusively by approved Numeric Operation Profiles.
7. Explicit logical-to-physical lane mapping.
8. Masked conversion behavior.
9. VLEN and tail-undisturbed behavior.
10. Source/destination aliasing support.
11. Atomic destination commit.
12. Precise exception behavior.
13. Separation of conversion semantics from widening arithmetic.

SV-017 approval does not authorize:

- New opcode assignments.
- Binary encoding assignments.
- RTL implementation approval.
- Verification completion.
- Performance qualification.
- Synthesis execution.
- Physical-design qualification.
- Claims of achieved 300 MHz operation.

These activities remain subject to their respective architectural governance and authorization requirements.

## 16.13 Vector Memory Interaction

The N200 vector instruction set defines a unified architectural memory interaction model for vector memory operations.

This section establishes the semantic contract for contiguous, strided, indexed, gather, and scatter memory operations. It defines address calculation, element boundaries, lane behavior, validation, transaction identity, fault reporting, and architectural completion requirements.

The rules in this section apply independently of the physical memory implementation, transaction width, cache organization, memory controller, DMA architecture, or execution scheduling.

The existence of these architectural definitions does not establish that the current RTL memory subsystem implements them.

### 16.13.1 Supported Vector Memory Operation Classes

The architectural vector memory operation classes are:

1. Contiguous vector loads.
2. Contiguous vector stores.
3. Masked vector loads.
4. Masked vector stores.
5. Strided vector loads.
6. Strided vector stores.
7. Indexed vector loads.
8. Indexed vector stores.
9. Gather operations.
10. Scatter operations.

The following semantic equivalences apply:

- Indexed vector loads and gather operations use the same indexed-addressing semantics.
- Indexed vector stores and scatter operations use the same indexed-addressing semantics and collision rules.
- Masked execution applies to the corresponding operation without changing its addressing model.

No opcode or binary encoding is established by this section.

### 16.13.2 Unified Addressing Model

All vector memory operations shall use the following unified architectural addressing model:

\[
A(i) = B + D(i)
\]

Where:

- `A(i)` is the starting byte address of logical lane `i`.
- `B` is the base byte address.
- `D(i)` is the operation-specific byte displacement.
- `i` is the logical lane index.

The displacement function is defined as follows:

| Operation | Displacement |
|---|---|
| Contiguous | `D(i) = i * ElementSize` |
| Strided | `D(i) = i * Stride` |
| Indexed / Gather | `D(i) = Index(i)` |
| Indexed Store / Scatter | `D(i) = Index(i)` |

For indexed operations, index values represent byte offsets relative to the base address.

All calculations shall use exact mathematical semantics for architectural validation.

An implementation may use any internal arithmetic representation provided that it preserves the defined architectural results and detects invalid address calculations.

### 16.13.3 Element Width and Operation Capacity

The architectural vector memory element widths are:

- 8 bits.
- 16 bits.
- 32 bits.
- 64 bits.

The maximum architectural data capacity of a single vector memory operation is 512 bits, equivalent to 64 bytes.

For a selected element width:

\[
C_{data} = \frac{512}{ElementWidth}
\]

The active vector length shall satisfy:

\[
0 \leq VLEN \leq C_{data}
\]

This capacity rule applies to contiguous, strided, indexed, gather, and scatter operations.

For indexed, gather, and scatter operations, index capacity must also be validated:

\[
C_{index} = \frac{512}{IndexWidth}
\]

Where `IndexWidth` is either 32 or 64 bits.

The maximum number of index elements in one 512-bit index register is therefore:

- 16 indices for 32-bit index elements.
- 8 indices for 64-bit index elements.

For indexed, gather, and scatter operations:

\[
VLEN \leq \min(C_{data}, C_{index})
\]

The capacity constraints must be validated before any memory request is issued.

A violation shall generate a Vector Configuration Exception before architectural memory effects occur.

### 16.13.4 Logical Lane and Element Ordering

Vector memory operations shall use ascending logical lane order.

Logical lane 0 corresponds to the first architectural element of the operation.

Physical execution may be parallel, segmented, reordered internally, or distributed across multiple memory channels, provided that the architectural behavior remains equivalent to the defined logical ordering.

Physical execution order must never change the architectural result.

Disabled lanes and lanes outside the active VLEN range shall not generate memory accesses.

### 16.13.5 Contiguous Addressing

Contiguous vector memory operations shall calculate element addresses according to:

\[
A(i) = B + (i \times ElementSize)
\]

Where:

- `B` is the base byte address.
- `i` is the logical lane index.
- `ElementSize` is the selected element size in bytes.

Each active lane accesses exactly one complete element.

The implementation may combine, split, or optimize physical transactions as long as the architectural element boundaries and results are preserved.

### 16.13.6 Strided Addressing

Strided vector memory operations shall calculate element addresses according to:

\[
A(i) = B + (i \times Stride)
\]

Stride is expressed in bytes.

The architecture shall support positive, zero, and negative stride values when the selected stride representation permits them.

Negative strides require an explicitly signed stride representation.

Strided loads may access overlapping memory ranges.

Overlapping strided loads are permitted. Each active logical lane must receive its complete element value.

The implementation may reuse physical reads or memory transactions when doing so preserves the independent architectural result of every lane.

Strided stores are subject to the complete-range collision rules defined in Section 16.13.10.

### 16.13.7 Indexed Addressing, Gather, and Scatter

Indexed operations shall use an explicit vector source register as the index source.

The index source shall be selected from the architectural vector register file VRF, registers V0–V31.

The instruction shall explicitly select an index width of either:

- 32 bits.
- 64 bits.

Index values represent byte offsets relative to the base address.

The address calculation is:

\[
A(i) = B + Index(i)
\]

Index extension shall follow the selected signedness:

- Signed indices shall use sign extension.
- Unsigned indices shall use zero extension.

Index signedness must be explicitly defined by the instruction semantics.

Index capacity and data capacity shall both be validated before memory requests are issued.

Gather operations permit multiple active lanes to reference identical addresses or overlapping byte ranges. Each lane must receive its complete element value.

Scatter operations use the same indexed-addressing representation but are subject to the store collision rules defined in Section 16.13.10.

### 16.13.8 Address Arithmetic and Range Validation

Address calculations shall not silently wrap around.

The architectural address width is represented by the parameter `W`, whose concrete value remains subject to the N200 Memory Architecture Specification.

Every active lane shall undergo complete address-range validation.

For an element of size `ElementSize` bytes, the following conditions must both hold:

\[
0 \leq A(i) \leq 2^W - 1
\]

\[
A(i) + ElementSize - 1 \leq 2^W - 1
\]

Validation shall cover the entire byte range of each element, not merely its starting address.

The implementation must detect:

- Arithmetic overflow during address calculation.
- Negative resulting addresses.
- Element ranges extending beyond the architectural address space.
- Invalid memory ranges.
- Invalid permissions.

An invalid address calculation shall not be converted into a valid address through silent wraparound.

The complete address width, physical address mapping, and memory-region definitions remain subject to the Memory Architecture Specification.

### 16.13.9 Alignment and Memory Element Boundaries

Vector memory accesses may be unaligned.

Misalignment alone shall not generate an architectural exception.

Each logical element remains the complete architectural unit of access.

The implementation may internally split an unaligned access into multiple physical transactions, provided that:

1. The complete element value is preserved.
2. No architecturally partial element is exposed.
3. The defined fault and completion semantics are respected.
4. Memory permissions and address boundaries are validated.

Physical transaction splitting must not change the architectural meaning of an element access.

### 16.13.10 Store Collision and Overlapping Ranges

Vector stores shall validate the complete byte ranges of all active lanes before beginning architectural writes.

Two active store lanes collide if their complete byte ranges overlap.

For lanes `i` and `j`, their ranges overlap when:

\[
[A(i), A(i)+ElementSize-1]
\cap
[A(j), A(j)+ElementSize-1]
\neq \varnothing
\]

Any overlap between active store lanes shall generate a Memory Collision Exception before any store write is initiated.

This rule applies to:

- Contiguous stores.
- Strided stores.
- Indexed stores.
- Scatter stores.

No lane receives priority over another lane.

The architecture does not permit the final memory value to depend on physical execution order when store ranges collide.

Masked-off lanes and lanes outside VLEN are excluded from collision detection because they do not generate memory accesses.

### 16.13.11 Mask and Tail Interaction

Vector memory operations shall respect the architectural mask state and VLEN.

The following rules apply:

1. Only lanes within the active VLEN range may generate memory accesses.
2. A lane disabled by the applicable mask shall not generate a memory access.
3. Disabled lanes shall not participate in store collision detection.
4. Disabled lanes shall not participate in memory fault selection.
5. Tail lanes outside VLEN shall not generate memory accesses.
6. Masked-off destination elements shall preserve their architectural values where the operation's destination semantics require preservation.
7. Memory requests must not be issued speculatively for disabled or tail lanes in a way that creates architectural memory effects.

Mask and tail validation must occur before memory requests are generated.

### 16.13.12 Fault Detection, Prevalidation, and Priority

Before initiating vector store writes, the architecture shall validate the relevant active-lane addresses, complete element ranges, memory permissions, and store collision conditions.

If prevalidation fails, no store write shall be initiated.

If a fault occurs after writing has begun, the architecture does not guarantee rollback of writes that have already been confirmed.

The architecture shall report the fault associated with the lowest logical lane index when multiple active lanes independently produce reportable lane faults.

This priority rule is based on logical lane index and must not depend on physical execution order.

Vector exception, restart, and partial-completion behavior is defined in §16.18 (SV-019).

### 16.13.13 Transaction Identity, Retry, and Completion

Every outstanding logical memory access shall retain a stable transaction identity throughout its lifetime.

The following rules apply:

1. A retry shall preserve the identity of the original logical request.
2. A delayed response shall remain associated with its original request.
3. Duplicate responses shall not cause duplicate architectural writes or duplicate completion.
4. An access with an uncertain result shall not be treated as safely completed.
5. An instruction shall not complete while required logical memory accesses remain outstanding.
6. A transaction response must be interpreted according to its original logical request.
7. Physical transaction splitting or aggregation must preserve the logical identity and architectural result of each element.

The implementation may use any physical transaction identifier, queue, retry mechanism, or deduplication structure, provided that these architectural requirements are preserved.

The detailed physical transaction protocol and canonical transaction descriptor remain subject to the Memory Architecture Specification and TM-014.

### 16.13.14 Element Atomicity and Architectural Visibility

Each vector memory element shall be treated as one complete logical access unit.

A store element must not become architecturally observable as a partially written or torn element.

A load element must not be committed to its architectural destination as a partial value.

The architecture does not guarantee global atomicity for an entire vector memory instruction.

Consequently:

- Individual elements must preserve complete-element atomicity.
- Different elements of one vector operation may have independently observable completion.
- The complete vector operation is not automatically one globally atomic memory transaction.
- Physical coherence and arbitration mechanisms must preserve the defined element-level requirements.

An acknowledgment of a memory transaction does not, by itself, establish global memory visibility.

The global memory consistency model, inter-agent visibility, synchronization operations, and ordering guarantees remain pending architectural definition.

### 16.13.15 Load Destination Commit

A vector load shall update its architectural destination only after all required logical reads for that instruction have completed successfully.

The implementation may perform physical reads in parallel or in any internal order, provided that:

1. Every required active lane receives its complete element value.
2. Disabled lanes and tail lanes do not generate memory accesses.
3. The destination is not architecturally committed as a partially completed vector result.
4. Fault behavior follows the rules defined in §16.18 (SV-019) and the applicable system exception architecture.

The physical implementation may use temporary buffers or internal staging registers to preserve the architectural commit requirement.

### 16.13.16 Architectural Independence

The behavior defined in this section shall remain independent of:

- Physical memory bus width.
- Cache-line width.
- Memory controller organization.
- Number of memory channels.
- Number of physical vector lanes.
- Internal vector segmentation.
- Transaction aggregation.
- Transaction splitting.
- Physical request scheduling.
- Backpressure implementation.
- Retry implementation.

Any compliant implementation must preserve the same architectural results and fault behavior.

### 16.13.17 Verification Requirements

The following verification categories are required before implementation compliance can be claimed:

1. Contiguous load and store address calculations.
2. Positive, zero, and negative stride behavior.
3. Signed and unsigned indexed addressing.
4. 32-bit and 64-bit index representation.
5. Data and index capacity validation.
6. VLEN boundary validation.
7. Masked and tail-lane suppression.
8. Unaligned element accesses.
9. Address arithmetic overflow detection.
10. Complete element-range boundary validation.
11. Gather with identical and overlapping addresses.
12. Scatter collision detection.
13. Strided store collision detection.
14. Lowest-logical-lane fault priority.
15. Prevalidation before store writes.
16. Element-level atomicity.
17. Stable transaction identity across retries.
18. Delayed and duplicate response handling.
19. Load destination commit after successful completion.
20. Backpressure and outstanding transaction behavior.
21. Full 512-bit architectural data-path preservation.

Verification must demonstrate architectural behavior, not merely request acceptance, bus activity, or completion signaling.

### 16.13.18 Scope Boundaries and Pending Decisions

This section establishes the approved SV-018 vector memory operation semantics.

It does not close the following architectural subjects:

- SV-019: APPROVED — vector exception, recovery, and partial-completion semantics are defined in Section 16.18.
- TM-013: memory fault recovery and partial completion.
- TM-014: canonical memory transaction contract.
- Global memory ordering and consistency.
- Global visibility and synchronization.
- Physical coherence and arbitration mechanisms.
- Concrete architectural address width `W`.
- Physical memory transaction formats and identifiers.

These subjects shall remain pending until their respective architectural decisions and specifications are completed.

Approval of SV-018 does not authorize RTL implementation or synthesis.

**Synthesis authorization:** NOT APPROVED.

## 16.14 Vector Instruction Semantic Contract

Every approved vector instruction must define:

1. Instruction identity.
2. Source register count.
3. Destination register or mask.
4. Element format.
5. Element width.
6. Active lane count.
7. VLEN interaction.
8. Mask interaction.
9. Tail handling.
10. Arithmetic or logical semantics.
11. Numeric profile reference.
12. Result writeback behavior.
13. Exception behavior.
14. Memory interaction, where applicable.
15. Execution and dependency requirements.
16. Conformance tests.

An instruction without a complete contract is not approved for implementation.

## 16.15 Vector Selection Operations

Vector selection is a required architectural capability of the
N200 vector subsystem.

This section establishes the SV-021 architectural semantics
for selecting individual elements between two vector source
registers.

### 16.15.1 Architectural Operation

The architecture shall provide an explicit vector selection
operation.

The operation shall:

1. Read two architectural vector source registers.
2. Read one explicitly selected architectural mask register
   as the element selector.
3. Select one source element for each active logical lane.
4. Write the selected elements to one destination vector register.
5. Preserve all destination elements outside the active
   VLEN range.
6. Preserve the source vector registers and selector mask register.

The proposed architectural mnemonic is:

`VSEL`

The mnemonic identifies the proposed operation only.
It does not establish an opcode, binary encoding, instruction
format, or field allocation.

### 16.15.2 Operand Model

The operation shall contain the following architectural operands:

- Destination vector register: VD.
- First source vector register: VA.
- Second source vector register: VB.
- Explicit selector mask register: MS.
- Explicit element format.

The destination and source vector registers belong to the
architectural VRF.

The selector belongs to the architectural MRF.

The selector mask register must be explicitly identified
from M0–M7.

No implicit selector register is permitted.

### 16.15.3 Selector Source

The initial SV-021 architecture approves the architectural
mask register file as the selector source.

The operation shall use exactly one explicitly selected
mask register.

The following selector mechanisms are not part of the
initial approved operation:

- Scalar-register selectors.
- Immediate selectors.
- Implicit global selectors.
- Multiple independent selector registers.
- Implementation-defined selector sources.

Future selector mechanisms require separate architectural
approval.

### 16.15.4 Selector Polarity

The selector polarity is defined as follows:

| Selector bit | Selected source |
|---|---|
| 0 | First source vector VA |
| 1 | Second source vector VB |

The selector bit associated with logical lane i determines
the source element written to destination lane i.

The selector polarity is architectural and must not vary
between implementations.

### 16.15.5 Element-Level Selection

For every active logical lane i:

- If MS[i] equals 0, VD[i] receives VA[i].
- If MS[i] equals 1, VD[i] receives VB[i].

Selection shall preserve the complete source element
representation.

No arithmetic operation is performed.

No interpolation, blending, averaging, comparison,
conversion, or numeric transformation is implied.

The selected element must be copied without modification.

### 16.15.6 Element Format and Bit Preservation

The operation shall use one explicitly defined element format.

VA, VB, and VD shall use the same element format for
the operation.

The selected format determines:

- Element width.
- Logical lane organization.
- Maximum element capacity.
- Mapping between logical lanes and the 512-bit registers.

The operation shall preserve the complete bit representation
of each selected element.

This includes floating-point bit patterns, including
NaN payloads, signed zeros, infinities, and subnormal
representations.

VSEL does not perform numeric conversion.

VSEL does not require an arithmetic Numeric Operation Profile
because it performs architectural element selection and
bit-preserving transfer only.

The operation remains subject to the approved architectural
element-format definitions and format-capacity restrictions.

### 16.15.7 VLEN Interaction

The operation shall use the current architectural VLEN.

Only logical lanes in the active range:

`[0, VLEN - 1]`

may participate.

Each active lane shall use its corresponding selector bit.

Selector bits outside the active VLEN range must not
cause additional lane execution.

The operation must validate VLEN against the capacity
of the selected element format.

If VLEN exceeds the selected format capacity, the operation
shall generate the Vector Configuration Exception defined
by SV-012.

The previous architectural destination state must remain
unchanged when this exception occurs.

### 16.15.8 Tail and Out-of-Range Preservation

Destination elements outside the active VLEN range
shall preserve their previous architectural values.

VSEL shall follow the approved TAIL UNDISTURBED policy.

Selector bits outside VLEN shall be ignored.

The operation shall not read or write architectural
vector elements outside the valid active range.

No implicit tail selection or tail extension is permitted.

### 16.15.9 Predication and Selection Distinction

VSEL uses its explicitly selected mask register as a
data selector, not as an execution predicate.

For VSEL:

- A selector bit equal to 0 selects VA.
- A selector bit equal to 1 selects VB.
- Neither selector value disables the corresponding active lane.

The initial VSEL operation form does not support an
independent predication mask.

Its predication classification is:

`NOT SUPPORTED`

This restriction prevents ambiguity between selecting
a source value and suppressing destination modification.

A future operation combining independent selection
and predication mechanisms requires separate approval.

### 16.15.10 Register Aliasing and Operand Dependencies

VSEL shall follow the architectural source-before-destination
read and writeback rules.

The following aliasing cases are permitted:

- VD equals VA.
- VD equals VB.
- VA equals VB.
- VD equals VA and VB.

All source elements required by the instruction must be
observed from the pre-instruction architectural state.

Destination writeback must not alter source values
that remain necessary for the same instruction.

The selector mask register is read as an architectural
operand and must not be modified by VSEL.

The SRF, VRF, and MRF remain independent architectural
register namespaces.

Dependency and ordering behavior shall conform to SV-020.

### 16.15.11 Destination Commitment and Exceptions

VSEL shall comply with the precise architectural
destination-commit requirements established by SV-019.

The destination vector register shall become architecturally
updated only after successful completion of the operation.

No partial architectural destination update is permitted.

If an applicable instruction validation or configuration
exception occurs:

- The destination vector register must remain unchanged.
- Both source vector registers must remain unchanged.
- The selector mask register must remain unchanged.
- VLEN must remain unchanged.
- No memory side effect may occur.
- Precise exception state shall be preserved according
  to the approved exception architecture.

VSEL performs no arithmetic and no memory access.

It does not generate arithmetic overflow, underflow,
division, or floating-point arithmetic exceptions.

### 16.15.12 Architectural State Preservation

VSEL may modify only the active destination vector elements
as defined by this section.

It must preserve:

- Both source vector registers.
- The selector mask register.
- All unrelated vector registers.
- All unrelated mask registers.
- Scalar registers.
- Shared VLEN state.
- Architectural memory.
- Unrelated architectural control state.

Destination elements outside VLEN must remain unchanged.

### 16.15.13 Concurrency and Implementation Independence

VSEL may execute concurrently with independent instructions
when architectural dependencies and resource constraints
permit.

An implementation may use:

- Parallel lane selection.
- Segmented 512-bit execution.
- Internal multiplexers.
- Pipelined selection units.
- Register forwarding.
- Physical register renaming.
- Internal buffering and backpressure.

These mechanisms must preserve the architectural
selection result and destination-commit behavior.

Physical lane scheduling and execution-unit organization
must not change selector polarity, lane correspondence,
source values, or destination results.

### 16.15.14 Verification Requirements

The following verification cases are mandatory:

1. Selector bit 0 selects VA.
2. Selector bit 1 selects VB.
3. Alternating selector bits across active lanes.
4. All selector bits equal to zero.
5. All selector bits equal to one.
6. Independent selection of every active lane.
7. Correct logical lane-to-selector-bit mapping.
8. Correct INT8 element selection.
9. Correct INT16 element selection.
10. Correct FP8 E4M3FN bit-preserving selection.
11. Correct FP8 E5M2 bit-preserving selection.
12. Correct FP16 bit-preserving selection.
13. Correct BF16 bit-preserving selection.
14. Correct FP32 bit-preserving selection.
15. Preservation of NaN payloads.
16. Preservation of positive and negative zero.
17. Preservation of infinity and subnormal bit patterns.
18. VLEN equal to zero.
19. VLEN equal to one.
20. Maximum valid VLEN for each supported element format.
21. Invalid VLEN and destination preservation.
22. Preservation of destination tail elements.
23. Ignoring selector bits outside VLEN.
24. VD equal to VA.
25. VD equal to VB.
26. VA equal to VB.
27. VD, VA, and VB all identical.
28. Preservation of the selector mask register.
29. Preservation of unrelated architectural state.
30. Correct behavior under concurrent independent execution.
31. Correct behavior under segmented 512-bit execution.
32. Correct behavior under variable execution latency.
33. Correct behavior under backpressure.
34. Correct destination commitment under precise exception handling.
35. Identical architectural results across different physical
    execution-unit counts.
36. Identical architectural results across different
    physical vector segmentations.
37. Verification of the distinction between selector
    semantics and execution predication.
38. Combined verification of selector, VLEN, element format,
    register aliasing, and destination preservation.

### 16.15.15 Scope Boundaries and Approval Restrictions

SV-021 establishes the initial architectural semantics
for vector selection using one explicitly selected
architectural mask register.

It does not establish:

- Scalar-register selector mechanisms.
- Immediate selector mechanisms.
- Multiple selector operands.
- Independent predication combined with selection.
- Arbitrary cross-register permutation.
- Multi-register data-source selection.
- Memory-based selection.
- Tensor selection semantics.
- Opcode allocation.
- Binary instruction encoding.
- RTL implementation.
- RTL qualification.
- Synthesis authorization.
- Physical-design authorization.

Any extension to the approved selector model requires
a separate architectural decision.

Approval of SV-021 establishes semantic approval only.
Implementation and verification remain separate
qualification activities.

**Synthesis authorization:** NOT APPROVED.

## 16.16 Vector Activation Functions

### 16.16.1 Architectural Scope

Vector activation functions are an approved architectural capability
of the N200 AI-NATIVE vector subsystem.

SV-022 establishes the initial architectural activation function
inventory and its numerical semantics.

The initial approved activation function inventory consists of:

1. Rectified Linear Unit (ReLU).
2. ReLU6.
3. Sigmoid.
4. Hyperbolic tangent (Tanh).
5. Gaussian Error Linear Unit (GELU).

The following functions are not included in the initial approved
inventory and remain candidates for future architectural extensions:

- SiLU / Swish.
- Mish.
- Softplus.
- ELU.
- Leaky ReLU.

Future activation functions require separate semantic review
and explicit architectural approval.

### 16.16.2 Common Execution Model

Each activation operation is element-wise.

The initial architectural execution model uses:

- One 512-bit vector source register.
- One 512-bit vector destination register.
- The active shared architectural VLEN.
- The applicable vector mask register selected by the instruction.
- The same input and output element format.

An activation operation shall process each architecturally active
element independently.

The operation shall not introduce implicit cross-lane dependencies.

The physical implementation may execute multiple elements
in parallel, sequentially, or through segmented execution.

Physical execution organization must not alter the architectural
result.

### 16.16.3 Approved Input and Output Formats

The initial activation operations may use the following
architectural element formats, subject to an explicitly approved
Numeric Operation Profile for each operation and format:

- FP8 E4M3FN.
- FP8 E5M2.
- FP16.
- BF16.
- FP32.

Integer activation formats are not included in the initial
SV-022 approval.

The initial execution model requires the output element format
to be identical to the input element format.

Implicit widening, narrowing, or conversion is prohibited.

A future operation supporting different input and output formats
requires a separate architectural decision.

No format combination shall be considered approved merely because
the format appears in the architectural numeric format inventory.

### 16.16.4 ReLU Semantics

ReLU is defined by the mathematical reference function:

    f(x) = max(0, x)

For each active element, the operation shall produce the
architecturally defined ReLU result under the applicable
Numeric Operation Profile.

The profile must explicitly define:

- NaN behavior.
- Positive and negative infinity behavior.
- Positive and negative zero behavior.
- Subnormal handling.
- Output rounding.
- Exceptional-value propagation.

The operation shall not use an undocumented comparison,
minimum, maximum, or floating-point implementation convention
to determine architecturally observable results.

### 16.16.5 ReLU6 Semantics

ReLU6 is defined by:

    f(x) = min(max(0, x), 6)

The lower clipping bound is exactly zero.

The upper clipping bound is exactly the mathematical value six.

The implementation shall not substitute an implementation-specific
clipping threshold.

The numeric profile must define how the value six is represented
and evaluated in each approved element format.

The profile must also define:

- NaN behavior.
- Positive and negative infinity behavior.
- Positive and negative zero behavior.
- Subnormal handling.
- Output rounding.
- Exceptional-value propagation.

ReLU6 is a distinct approved activation operation and shall not
be treated as an unspecified parameterized ReLU operation.

### 16.16.6 Sigmoid Semantics

Sigmoid is defined by the mathematical reference function:

    f(x) = 1 / (1 + exp(-x))

The mathematical reference defines the intended function.

An implementation may use a numerically stable approximation
or an alternative evaluation algorithm only when that method
conforms to the applicable approved Numeric Operation Profile.

The implementation must not rely on an unstable intermediate
calculation that introduces an architectural result outside
the permitted error bounds.

The numeric profile must define:

- Internal evaluation precision.
- Output rounding.
- Maximum permitted approximation error.
- NaN behavior.
- Positive and negative infinity behavior.
- Subnormal handling.
- Overflow and underflow behavior.
- Positive and negative zero behavior.
- Reproducibility requirements.

The mathematical limiting behavior for positive and negative
infinity must be preserved according to the approved numeric
profile.

### 16.16.7 Tanh Semantics

Tanh is defined by the mathematical reference function:

    f(x) = (exp(x) - exp(-x)) /
           (exp(x) + exp(-x))

The mathematical reference defines the intended function.

An implementation may use a numerically stable approximation
or an alternative evaluation algorithm only when that method
conforms to the applicable approved Numeric Operation Profile.

The implementation must not rely on an unstable intermediate
calculation that introduces an architectural result outside
the permitted error bounds.

The numeric profile must define:

- Internal evaluation precision.
- Output rounding.
- Maximum permitted approximation error.
- NaN behavior.
- Positive and negative infinity behavior.
- Subnormal handling.
- Overflow and underflow behavior.
- Positive and negative zero behavior.
- Reproducibility requirements.

The mathematical limiting behavior for positive and negative
infinity must be preserved according to the approved numeric
profile.

### 16.16.8 GELU Semantics

GELU is defined by the exact mathematical reference:

    f(x) = x * Phi(x)

Where Phi(x) is the cumulative distribution function
of the standard normal distribution.

Equivalently:

    Phi(x) = 0.5 * (1 + erf(x / sqrt(2)))

The exact mathematical reference defines the intended function.

Implementations may use an approximation, including polynomial,
rational, piecewise, or other numerical methods, only when
the approximation is explicitly permitted by the applicable
Numeric Operation Profile.

An approximation must not be treated as the exact mathematical
function.

The numeric profile must define:

- The approved mathematical reference.
- The permitted approximation method or reproducible method class.
- Internal evaluation precision.
- Output rounding.
- Maximum permitted approximation error.
- NaN behavior.
- Positive and negative infinity behavior.
- Subnormal handling.
- Overflow and underflow behavior.
- Positive and negative zero behavior.
- Reproducibility requirements.

The approximation error must be measured against the exact
mathematical reference over the explicitly specified input domain.

The input domain and error metric must be defined by the
applicable Numeric Operation Profile.

### 16.16.9 Numeric Operation Profile Requirements

Every approved activation operation and element format
combination must reference an approved Numeric Operation Profile.

The profile must explicitly define:

1. Input format.
2. Output format.
3. Internal evaluation precision.
4. Mathematical reference function.
5. Permitted evaluation or approximation method.
6. Approximation error metric, where applicable.
7. Maximum permitted error.
8. Output rounding mode.
9. Overflow behavior.
10. Underflow behavior.
11. NaN handling.
12. Positive infinity handling.
13. Negative infinity handling.
14. Subnormal handling.
15. Positive zero behavior.
16. Negative zero behavior.
17. Exceptional-value behavior.
18. Cross-implementation reproducibility.

No universal ULP tolerance is implied across different
activation functions or numeric formats.

The permitted error must be explicitly established for
each approved operation and format combination.

An operation and format combination without an approved
Numeric Operation Profile is not an approved executable
architectural combination.

### 16.16.10 VLEN and Element Capacity

Activation operations shall use the shared architectural VLEN.

The operation must validate VLEN against the element capacity
of the selected input format before execution.

The architectural capacity is determined by the 512-bit
vector register width and the selected element width.

An invalid VLEN configuration shall generate the applicable
Vector Configuration Exception.

No destination writeback or partial vector result is permitted
when the configuration is invalid.

### 16.16.11 Mask Semantics

Activation operations shall respect the mask selection
and polarity rules established by SV-010.

For every active lane:

- The activation function is evaluated.
- The resulting element is eligible for destination writeback.

For every masked-off lane:

- The destination element must remain unchanged.
- The activation function must not cause an architecturally
  visible modification to that lane.

Masked-off elements must not introduce architectural
exceptions attributable to activation evaluation.

Mask behavior must remain consistent across all approved
activation functions.

### 16.16.12 Tail Semantics

Activation operations shall follow the vector tail semantics
approved by SV-013.

Elements outside the active VLEN range must remain undisturbed.

The operation must not modify tail elements.

Tail preservation applies independently of the selected
activation function and numeric format.

### 16.16.13 Register Aliasing and Source Preservation

Source and destination register aliasing is permitted.

When source and destination identify the same architectural
vector register, all source elements must be read from the
pre-instruction architectural state.

The implementation must preserve the semantics of an
independent source and destination operation.

No element may observe a partially written destination
as an input to another element of the same instruction.

### 16.16.14 Exceptions and Atomic Destination Commitment

Activation operations shall conform to the precise exception
and architectural state rules established by SV-019.

The implementation must validate the operation configuration
and applicable numeric profile before committing the result.

The destination vector register must be updated only after
successful completion of the instruction.

If the instruction generates an architecturally defined
exception that prevents successful completion:

- The destination register must preserve its pre-instruction
  architectural value.
- Unrelated architectural state must remain unchanged,
  except for the state required to report the exception.
- No partially committed destination result is permitted.

Numeric exceptional values that are valid results under
the approved Numeric Operation Profile must not automatically
be treated as instruction faults.

The distinction between numeric exceptional values and
architectural execution exceptions must be preserved.

### 16.16.15 Concurrency and Determinism

Implementations may use:

- Parallel activation execution.
- Segmented vector execution.
- Multiple execution units.
- Pipelined execution.
- Variable internal latency.

These implementation choices must preserve the same
architecturally defined result.

The result must not depend on:

- Physical execution-unit count.
- Lane scheduling order.
- Internal pipeline depth.
- Backpressure.
- Segmentation strategy.
- Internal resource arbitration.

For a given approved operation, numeric profile and
architectural input state, conforming implementations
must produce results satisfying the same defined
numerical contract.

### 16.16.16 Independent Reference Model

Every approved activation operation and format combination
must have an independent reference model.

The reference model must implement the mathematical
reference and the applicable Numeric Operation Profile.

The reference model must not simply reproduce the same
implementation algorithm being tested.

Conformance testing must evaluate both ordinary inputs
and boundary conditions.

The verification environment must record:

- Operation identity.
- Element format.
- Numeric profile revision.
- Input values.
- Expected results.
- Actual results.
- Error metric.
- Observed error.
- Exception status.
- Architectural destination state.

### 16.16.17 Mandatory Verification Requirements

The following requirements are mandatory for future
implementation qualification.

1. Verify ReLU against its mathematical reference.
2. Verify ReLU6 against its mathematical reference.
3. Verify Sigmoid against its mathematical reference.
4. Verify Tanh against its mathematical reference.
5. Verify GELU against its exact mathematical reference.
6. Verify every explicitly approved operation and format pair.
7. Verify that unsupported format combinations are rejected.
8. Verify the configured internal evaluation precision.
9. Verify output rounding behavior.
10. Verify maximum permitted approximation error.
11. Verify positive and negative input values.
12. Verify zero input.
13. Verify positive zero and negative zero.
14. Verify values immediately below and above zero.
15. Verify values at and around the ReLU6 clipping boundaries.
16. Verify large positive finite inputs.
17. Verify large negative finite inputs.
18. Verify positive infinity.
19. Verify negative infinity.
20. Verify NaN inputs.
21. Verify subnormal inputs where supported.
22. Verify overflow and underflow behavior.
23. Verify mathematical limiting behavior.
24. Verify VLEN equal to zero.
25. Verify minimum nonzero VLEN.
26. Verify maximum valid VLEN for each format.
27. Verify invalid VLEN configurations.
28. Verify mask polarity and selection behavior.
29. Verify preservation of masked-off destination elements.
30. Verify tail preservation.
31. Verify source/destination register aliasing.
32. Verify source preservation when destination is separate.
33. Verify atomic destination commitment.
34. Verify destination preservation on instruction exceptions.
35. Verify absence of unrelated architectural state modifications.
36. Verify parallel and segmented execution equivalence.
37. Verify deterministic results under backpressure.
38. Verify deterministic results under variable execution latency.
39. Verify independence from physical execution-unit count.
40. Verify the independent reference model.
41. Verify all applicable Numeric Operation Profile requirements.
42. Verify reproducibility across conforming implementations.
43. Verify that undocumented approximation behavior cannot
    alter the architectural result beyond the approved contract.

Passing these verification requirements must be demonstrated
through reproducible implementation evidence.

Architectural approval alone does not establish that any
activation operation has been implemented or verified.

### 16.16.18 Explicit Exclusions

SV-022 does not authorize or establish:

- Opcode allocation.
- Binary instruction encoding.
- Instruction field allocation.
- RTL implementation.
- Synthesis.
- Physical design.
- Timing closure.
- Demonstrated 300 MHz operation.
- Approval of every possible numeric format combination.
- Approval of activation functions outside the initial
  approved inventory.

Future extensions require explicit architectural review.

### 16.16.19 Architectural Decision

SV-022 — Vector activation function inventory and numerical
semantics — is APPROVED.

The initial approved activation inventory consists of:

- ReLU.
- ReLU6.
- Sigmoid.
- Tanh.
- GELU.

The architectural semantics are governed by this section
and the applicable approved Numeric Operation Profiles.

This approval establishes semantic approval only.

It does not establish implementation, RTL qualification,
verification completion, encoding closure or synthesis
authorization.

No opcode or binary encoding is assigned by SV-022.

## 16.17 Vector Mask Manipulation Operations

This section establishes the approved SV-023 architectural semantics for mask manipulation instructions.

Architectural mask manipulation provides explicit operations over the eight architectural mask registers M0–M7.

Each architectural mask register contains exactly 64 bits. Mask manipulation instructions operate on the complete 64-bit architectural representation, independently of the current vector length.

### 16.17.1 Architectural Operation Inventory

The initial mask manipulation instruction capability consists of:

1. MASK AND.
2. MASK OR.
3. MASK XOR.
4. MASK NOT.
5. MASK COPY.

The operations are defined as follows:

- MASK AND: `MD = MA AND MB`
- MASK OR: `MD = MA OR MB`
- MASK XOR: `MD = MA XOR MB`
- MASK NOT: `MD = NOT MA`
- MASK COPY: `MD = MA`

Where:

- `MD` is the explicit destination mask register.
- `MA` and `MB` are explicit source mask registers.
- All selectors identify one of the architectural mask registers M0–M7.

Every operation produces exactly 64 result bits.

### 16.17.2 Bit-Level Semantics

Mask manipulation operates independently on each corresponding bit position.

For MASK AND, MASK OR and MASK XOR, the result bit at position i is computed from the corresponding source bits at position i.

For MASK NOT, every bit of the selected source mask is inverted.

For MASK COPY, all 64 source bits are transferred without modification.

No operation may reorder, truncate, normalize, reinterpret or otherwise modify the bit positions.

The architectural bit ordering remains unchanged:

- Bit 0 corresponds to logical vector lane 0.
- Bit 1 corresponds to logical vector lane 1.
- This correspondence continues through bit 63 and logical vector lane 63.

### 16.17.3 VLEN Independence

Mask manipulation instructions operate on all 64 bits independently of VLEN.

The current VLEN value does not restrict the operation.

Consequently:

1. Bits below VLEN participate normally.
2. Bits at or above VLEN also participate normally.
3. Bits outside the currently active vector length are not cleared.
4. No bit is implicitly normalized or modified because of the current VLEN.
5. Mask manipulation may prepare mask state for subsequent vector configurations.

VLEN, element capacity and predication rules continue to determine how mask bits are interpreted during vector execution.

They do not modify the semantics of the mask manipulation operations themselves.

### 16.17.4 Source and Destination Register Aliasing

Source and destination mask register aliasing is permitted.

The destination may identify the same architectural mask register as either source.

All source operands shall be read from the pre-instruction architectural state.

The operation shall compute its complete result from those source values before committing the destination.

A destination write must not alter the source value observed by the same instruction.

This rule applies to all five operation classes.

### 16.17.5 Atomic Destination Writeback

Every mask manipulation instruction shall commit its complete 64-bit result atomically to the selected destination mask register.

The destination register is replaced by the complete operation result.

Partial destination updates are not architecturally visible.

The operation shall not modify any architectural state other than its explicitly selected destination mask register.

In particular, it shall not implicitly modify:

- Other mask registers.
- Scalar registers.
- Vector registers.
- VLEN.
- Architectural memory.
- Other architectural execution state.

If an exception prevents successful architectural commitment, the destination mask register shall retain its pre-instruction value.

### 16.17.6 Predication Independence

Mask manipulation instructions are not themselves predicated by M0–M7.

Their execution does not depend on the contents of another mask register as an execution-enable condition.

No implicit mask register is used.

This restriction prevents circular mask dependencies and keeps mask-state manipulation independent of vector execution predication.

Architectural dependency and ordering rules continue to apply.

### 16.17.7 Exception Semantics

Mask manipulation instructions shall use the existing architectural exception mechanisms.

Invalid mask register selectors or invalid instruction operands shall be handled according to the applicable architectural exception rules.

An exception before destination commitment shall preserve the complete pre-instruction destination value.

No partial mask result may become architecturally visible.

No unrelated architectural state may be modified as a consequence of the failed instruction.

SV-023 does not introduce new exception classes, exception codes or exception priority rules.

### 16.17.8 Dependency and Ordering Semantics

Mask manipulation instructions shall integrate with the architectural dependency and ordering model established by SV-020.

The implementation shall preserve:

- Read-after-write (RAW) dependencies.
- Write-after-read (WAR) dependencies.
- Write-after-write (WAW) dependencies.

Independent operations involving different mask registers may execute concurrently when their architectural dependencies permit it.

Operations targeting the same destination register shall preserve the required architectural ordering.

Physical execution latency, scheduling and implementation parallelism shall not change the architectural result.

### 16.17.9 Determinism

The architectural result of each mask manipulation operation shall be deterministic.

Equivalent initial architectural states and equivalent instruction operands shall produce identical results, independently of:

- Physical execution latency.
- Pipeline depth.
- Internal scheduling.
- Execution-unit count.
- Concurrent execution of independent operations.

### 16.17.10 Mandatory Verification Requirements

The following requirements are mandatory for future architectural conformance verification.

1. Verify MASK AND using all-zero operands.
2. Verify MASK AND using all-one operands.
3. Verify MASK AND using complementary bit patterns.
4. Verify MASK OR using all-zero operands.
5. Verify MASK OR using all-one operands.
6. Verify MASK OR using complementary bit patterns.
7. Verify MASK XOR using identical operands.
8. Verify MASK XOR using different operands.
9. Verify MASK NOT applied to an all-zero mask.
10. Verify MASK NOT applied to an all-one mask.
11. Verify MASK NOT across mixed bit patterns.
12. Verify MASK COPY preserves all 64 source bits.
13. Verify MASK COPY between every valid source and destination register combination.
14. Verify self-copy behavior.
15. Verify source/destination aliasing for MASK AND.
16. Verify source/destination aliasing for MASK OR.
17. Verify source/destination aliasing for MASK XOR.
18. Verify source/destination aliasing for MASK NOT.
19. Verify operation results when VLEN is zero.
20. Verify operation results when VLEN is one.
21. Verify operation results when VLEN is 64.
22. Verify that bits at or above VLEN are preserved and processed according to the operation.
23. Verify that all 64 destination bits are committed atomically.
24. Verify that source registers remain unchanged unless explicitly selected as the destination.
25. Verify that unrelated mask registers remain unchanged.
26. Verify that scalar registers, vector registers, VLEN and memory remain unchanged.
27. Verify destination preservation when an exception prevents architectural commitment.
28. Verify RAW, WAR and WAW dependency behavior.
29. Verify permitted concurrency between independent mask operations.
30. Verify deterministic results under different physical execution latencies.
31. Verify complete 64-bit integrity without truncation or unintended normalization.
32. Verify all valid architectural mask selectors M0–M7.
33. Verify invalid selector handling through the existing exception architecture.
34. Verify that mask manipulation is independent of execution predication.
35. Verify that an independent reference model produces identical results for every operation.

These requirements define the architectural conformance obligations. They do not establish that an RTL implementation has already passed verification.

### 16.17.11 Explicit Scope Restrictions

SV-023 establishes semantic requirements only.

It does not authorize or establish:

- Opcode allocation.
- Binary instruction encoding.
- Instruction field allocation.
- RTL implementation.
- RTL qualification.
- Synthesis.
- Physical design.
- Changes to the number or width of architectural mask registers.
- Additional architectural state.
- New exception classes or codes.

The eight architectural mask registers remain M0–M7, each 64 bits wide.

No opcode or binary encoding is assigned by SV-023.

## 16.18 Vector Exception, Recovery and Partial-Completion Semantics

This section establishes the approved SV-019 architectural semantics for vector exceptions, recovery, restart, and partial completion.

The architecture shall provide deterministic exception reporting and recoverable execution without depending on physical lane scheduling, execution-unit count, pipeline depth, or vector segmentation.

The architectural behavior defined here applies to vector instructions unless an explicitly approved instruction-specific rule establishes a narrower behavior.

### 16.18.1 Exception Classification

Vector execution may generate the following exception classes:

1. Configuration exceptions.
2. Operand exceptions.
3. Arithmetic exceptions.
4. Floating-point exceptions.
5. Memory access exceptions.
6. Execution exceptions.

Configuration exceptions include invalid vector configuration and capacity violations.

Operand exceptions include invalid indices, selectors, or other instruction-defined operand conditions.

Arithmetic and floating-point exceptions follow the applicable numeric operation profile and instruction semantics.

Memory access exceptions include address-range violations, permission violations, and memory access failures.

Execution exceptions include instruction-defined failures detected during vector execution.

The exception architecture shall distinguish instruction-wide exceptions from exceptions attributable to individual logical lanes.

This section does not establish exception cause encoding or the complete priority ordering between different exception classes. Those subjects remain governed by the system exception architecture and the applicable pending decision registers.

### 16.18.2 Active-Lane Participation

Only lanes that are architecturally active and enabled for the instruction may participate in vector execution.

The following lanes shall not generate lane-level exceptions:

- Lanes disabled by the instruction's applicable mask.
- Tail lanes outside the valid VLEN range.
- Lanes outside the selected element capacity.
- Lanes excluded by an instruction-specific participation rule.

The participation set shall be determined from the instruction's architectural operands and configuration.

An implementation shall not generate an architectural lane exception from an operation that the architecture requires to be suppressed.

### 16.18.3 Deterministic Lane Exception Selection

When multiple active logical lanes independently produce reportable lane-level exceptions, the architecture shall select the exception associated with the lowest logical lane index.

The selection rule is:

`ReportedLane = min(FaultingActiveLaneIndices)`

This rule applies independently of:

- Physical execution order.
- Internal lane scheduling.
- Number of execution units.
- Physical vector segmentation.
- Pipeline organization.
- Completion order of independent lanes.

A physically earlier fault in a higher-index lane shall not override a reportable fault in a lower-index lane.

Exception selection shall remain deterministic for identical architectural inputs and execution conditions.

The priority between different exception classes remains subject to the system exception architecture.

### 16.18.4 Precise Architectural Exception State

A vector instruction that generates an exception shall not be reported as successfully completed.

The architecture shall preserve a precise boundary between instructions that have completed and the instruction that generated the exception.

The following requirements apply:

1. Older instructions that have completed architecturally retain their committed state.
2. The faulting vector instruction shall not be reported as successfully completed.
3. Younger instructions shall not commit architectural state in a manner that violates the precise exception boundary.
4. Exception-reporting state may be updated as required by the applicable exception architecture.
5. Architectural destination state shall follow the destination commit and partial-completion rules defined in this section.
6. Exception reporting shall identify the faulting instruction and provide sufficient information to support the applicable recovery mechanism.

Physical execution completion alone does not establish architectural completion.

### 16.18.5 Atomic Architectural Destination Commit

Except for explicitly permitted memory side effects defined by the vector memory architecture, vector instruction destinations shall be updated atomically at the architectural level.

For a vector instruction with an architectural register destination:

- All required participating lanes must complete successfully before destination commit.
- If the instruction generates an exception before successful completion, its destination shall retain its pre-instruction architectural value.
- No partially updated destination vector register may become architecturally visible.
- No partially updated destination mask register may become architecturally visible.
- A scalar destination produced by a vector reduction shall retain its pre-instruction value if the reduction does not complete successfully.
- Source/destination aliasing shall preserve the instruction's pre-instruction source values.

This rule applies independently of the number of physical execution stages or the order in which lanes produce internal results.

Temporary execution results may be retained internally, but they shall not be exposed as partially committed architectural destination state.

### 16.18.6 Vector Load Exception Behavior

Vector load instructions shall preserve the destination commit requirements established by SV-018.

A vector load shall update its architectural destination only after all required logical reads have completed successfully.

If a required read generates an exception:

1. The destination vector register shall retain its pre-instruction architectural value.
2. No partially completed vector load result shall be committed.
3. Successfully returned data may be retained in internal recovery state if required.
4. The instruction shall not be reported as successfully completed.
5. Recovery shall preserve the identity of outstanding logical memory requests.

A delayed or duplicate memory response shall not cause duplicate architectural destination updates.

### 16.18.7 Vector Store Partial Completion

Vector stores have distinct partial-completion behavior because successfully confirmed memory writes cannot generally be rolled back.

The following rules apply:

1. A vector store may have successfully completed element writes before a later lane generates an exception.
2. Every completed store element shall preserve the element-level atomicity established by SV-018.
3. No store element may be exposed as a partially written or torn element.
4. Successfully completed lanes shall be identified in the architectural recovery context.
5. Pending lanes shall not be reported as completed.
6. A lane with an uncertain transaction outcome shall not be marked completed.
7. Previously confirmed element writes shall not be implicitly rolled back when an exception occurs.
8. The instruction shall not be reported as successfully completed while required store elements remain unresolved.

If SV-018 prevalidation fails before store writes begin, no store write shall have been initiated and the completed-lane bitmap shall contain no completed store lanes.

If an exception occurs after writes have begun, the architecture shall preserve the confirmed completion state and provide sufficient information for safe recovery.

The physical execution of independent store lanes may occur in parallel.

Architectural completion tracking shall not impose a requirement for sequential physical execution.

### 16.18.8 Vector Restart Context

The architecture shall provide a logical Vector Restart Context sufficient to identify and recover an interrupted or faulting vector instruction.

The context shall preserve or make recoverable the architectural information required to resume the original instruction without silently changing its meaning.

The logical context shall include, at minimum:

1. Identity of the faulting instruction.
2. Sufficient instruction-location information for recovery.
3. Original source operand values or an equivalent preservation guarantee.
4. Original destination identity.
5. Original VLEN and applicable vector configuration.
6. Original mask selection and participation state.
7. Original addressing, index, stride, and base operands where applicable.
8. The logical lane associated with the reported exception, where applicable.
9. The exception classification and reporting information.
10. The set of participating logical lanes.
11. The completed-lane bitmap.
12. Sufficient transaction correlation information to preserve the identity of outstanding or uncertain memory requests.

The architecture defines the logical information that must be preserved, not its physical storage representation.

The exact register allocation, field layout, context storage mechanism, and exception-handler interface remain subject to the system control and exception architecture.

### 16.18.9 Completed-Lane Bitmap

The Vector Restart Context shall include a 64-bit completed-lane bitmap.

Bit `i` corresponds to logical vector lane `i`.

The bitmap shall obey the following rules:

- A bit equal to 1 identifies a participating lane whose required operation has completed successfully.
- A bit equal to 0 does not identify a completed lane.
- Mask-disabled lanes shall not be marked as completed participating lanes.
- Tail lanes shall not be marked as completed participating lanes.
- Lanes outside the instruction's element capacity shall not be marked as completed participating lanes.
- A lane with an uncertain operation outcome shall not be marked as completed.
- A lane shall be marked completed only after its required architectural completion condition has been satisfied.

The participation set shall be preserved separately or be unambiguously recoverable from the saved instruction state.

The completed-lane bitmap shall not be interpreted as a substitute for the original mask, VLEN, or instruction operands.

For vector memory stores, a lane may be marked completed only after its complete logical store element has reached the completion state required by the memory transaction architecture.

For vector operations with register destinations, the bitmap may support internal recovery, but it shall not authorize partial architectural destination writeback.

### 16.18.10 Recovery and Restart Actions

The architecture shall distinguish the following recovery outcomes:

**Resume**

Resume continues the original instruction after the reported exception condition has been resolved.

Previously completed lanes shall not be re-executed as new logical operations.

The faulting lane and remaining participating lanes may be processed according to the preserved instruction state and transaction identity rules.

**Retry**

Retry re-attempts an operation whose completion has not been established.

A retry shall preserve the logical identity of the original request whenever the request has an existing transaction identity.

A retry shall not create duplicate architectural effects.

**Abandon**

Abandon terminates the original vector instruction without requiring completion of its remaining lanes.

Previously confirmed memory side effects remain valid and are not implicitly rolled back.

Uncompleted lanes shall not be represented as successfully completed.

Outstanding or uncertain transactions shall be resolved, retained, or safely canceled according to the applicable memory transaction and system recovery contracts before the recovery context is released.

Abandoning an instruction shall not be represented as successful completion of that instruction.

### 16.18.11 Recovery Invariants

Every recovery implementation shall preserve the following invariants:

1. A successfully completed store element shall not be written again as a new logical operation during recovery.
2. A previously completed lane shall not be treated as pending.
3. An uncertain transaction shall not be treated as completed.
4. A retry shall preserve the original logical transaction identity where applicable.
5. Delayed responses shall remain associated with their original logical requests.
6. Duplicate responses shall not produce duplicate architectural effects.
7. The original instruction operands and participation state shall remain recoverable.
8. Recovery shall not silently change the original instruction's VLEN, mask, addressing, or numerical interpretation.
9. Architectural destination commit rules shall remain unchanged during recovery.
10. Recovery behavior shall remain independent of physical execution order.

The implementation shall not release recovery information while required transaction outcomes remain unresolved.

### 16.18.12 Physical Execution Independence

The architectural behavior defined in this section shall remain independent of:

- Number of physical vector lanes.
- Physical lane width.
- Internal vector segmentation.
- Number of execution units.
- Pipeline depth.
- Internal lane scheduling.
- Out-of-order internal execution.
- Internal result buffering.
- Memory request scheduling.
- Backpressure.
- Retry implementation.

Implementations may execute independent lanes concurrently.

They may use internal buffering, scoreboards, queues, transaction tracking, or other structures.

Such mechanisms shall preserve the architectural exception, completion, and recovery requirements.

### 16.18.13 Interaction with SV-018

SV-019 supplements and does not replace the approved SV-018 vector memory semantics.

The following SV-018 requirements remain unchanged:

- Unified vector memory addressing.
- Complete address-range validation.
- Mask and tail access suppression.
- Store collision detection before store writes.
- Lowest-logical-lane memory fault selection.
- Stable logical transaction identity.
- Element-level atomicity.
- No guaranteed rollback of already confirmed writes.
- Complete vector load destination commit.
- No automatic global atomicity for an entire vector memory instruction.

SV-019 defines the vector instruction exception and recovery behavior that operates consistently with these requirements.

### 16.18.14 Scope Boundaries and Related Decisions

SV-019 establishes the architectural vector exception, restart, recovery, and partial-completion semantics.

It does not independently close:

- TM-013: vector memory fault recovery and partial completion.
- TM-014: canonical memory transaction contract.
- DC-017: exception cause encoding and priority.
- DC-018: system-level precise vector exception semantics.
- DC-021: exception and interrupt return semantics.
- DC-022: recovery, retry, and cancellation rules.
- Global memory ordering and consistency.
- Global memory visibility and synchronization.
- Physical coherence and arbitration.
- The physical representation of the Vector Restart Context.
- The physical transaction protocol and identifier format.

Those subjects remain subject to their respective decision registers and subsystem specifications.

No opcode, function code, instruction bit layout, or register field position is established by this section.

Approval of SV-019 does not authorize RTL implementation or synthesis.

**Synthesis authorization:** NOT APPROVED.

### 16.18.15 Verification Requirements

Before implementation compliance can be claimed, verification shall demonstrate:

1. Exception generation in the first active lane.
2. Exception generation in the last active lane.
3. Multiple simultaneous lane-level exceptions.
4. Lowest-logical-lane exception selection.
5. Independence from physical execution order.
6. Suppression of exceptions in mask-disabled lanes.
7. Suppression of exceptions in tail lanes.
8. Precise architectural state at the exception boundary.
9. Preservation of vector register destinations after failure.
10. Preservation of mask register destinations after failure.
11. Preservation of scalar reduction destinations after failure.
12. Source/destination aliasing during exception handling.
13. Vector load destination preservation after a read fault.
14. Vector store completion tracking after partial writes.
15. Element-level atomicity during partial store completion.
16. Completed-lane bitmap correctness.
17. Participation-set preservation.
18. Resume without re-executing completed store lanes.
19. Retry without duplicate logical memory effects.
20. Stable transaction identity during recovery.
21. Delayed response handling.
22. Duplicate response suppression.
23. Abandon behavior with confirmed partial writes.
24. Safe handling of outstanding or uncertain transactions.
25. Preservation of original operands and vector configuration.
26. Recovery with different physical vector segmentations.
27. Recovery under backpressure and variable transaction latency.
28. Full 512-bit architectural vector-state preservation.

Verification shall establish architectural state transitions and externally observable effects, not merely exception signals, internal completion flags, or successful request acceptance.

# 16.19 Vector Shift Operation Semantics

## 16.19.1 SV-026 — Scope and Operation Inventory

**Decision ID:** SV-026  
**Decision:** Vector Shift Operation Semantics  
**Status:** APPROVED — SEMANTIC APPROVAL ONLY

SV-026 establishes the initial semantic definition of the following element-wise vector shift operations:

| Instruction | Operation |
|---|---|
| VSHL | Logical left shift |
| VSHR | Logical right shift |
| VSAR | Arithmetic right shift |

All three operations execute independently on corresponding logical elements within the architectural 512-bit Vector Register File.

These operations do not define full-register 512-bit shifts.

## 16.19.2 Architectural Operand Model

Each operation uses three architectural vector register operands:

- `VA`: Source data vector.
- `VB`: Per-element shift amount vector.
- `VD`: Destination vector.

For every participating logical lane `i`:

- `VA[i]` provides the data element.
- `VB[i]` provides the shift amount for that data element.
- `VD[i]` receives the resulting element.

The three operands shall use the same element width and compatible element organization.

The initial supported integer element formats are INT8 and INT16, subject to the applicable architectural format inventory and its formal approval.

Floating-point formats are outside the initial SV-026 scope.

## 16.19.3 Per-Element Shift Amount Interpretation

The shift amount is independently obtained from the corresponding element of `VB`.

The complete bit pattern of `VB[i]` shall be interpreted as an unsigned integer, independently of the signedness interpretation of `VA[i]`.

For an element width `W`, the shift amount is:

`k = unsigned(VB[i])`

No scalar or uniform shift amount is implied by these instructions.

No modulo reduction of the shift amount by `W` is permitted.

## 16.19.4 VSHL — Logical Left Shift

VSHL shifts each source element toward more significant bit positions.

For each logical lane `i`:

`VD[i] = (VA[i] << k) mod 2^W`, when `0 <= k < W`.

When `k >= W`:

`VD[i] = 0`

Bits shifted beyond the element's most significant bit are discarded.

Zero bits enter through the least significant positions.

The operation performs no signed arithmetic or numeric conversion.

## 16.19.5 VSHR — Logical Right Shift

VSHR shifts each source element toward less significant bit positions.

For each logical lane `i`:

`VD[i] = unsigned(VA[i]) >> k`, when `0 <= k < W`.

When `k >= W`:

`VD[i] = 0`

Zero bits enter through the most significant positions.

The operation does not replicate the source sign bit.

## 16.19.6 VSAR — Arithmetic Right Shift

VSAR shifts each source element toward less significant bit positions while replicating its most significant bit.

The source element is interpreted as a signed two's-complement bit pattern for this operation.

For each logical lane `i`, when `0 <= k < W`:

`VD[i] = signed(VA[i]) arithmetic-right-shifted by k`

When `k >= W`:

- If the most significant bit of `VA[i]` is zero, the result is zero.
- If the most significant bit of `VA[i]` is one, the result contains all ones.

VSAR does not perform rounding, saturation or numeric conversion.

## 16.19.7 Shift Boundary Semantics

For every supported element width `W`, the following rules are mandatory:

| Shift amount | VSHL | VSHR | VSAR |
|---|---|---|---|
| `k = 0` | Original element | Original element | Original element |
| `0 < k < W` | Logical left shift | Logical right shift | Arithmetic right shift |
| `k = W` | Zero | Zero | Sign fill |
| `k > W` | Zero | Zero | Sign fill |

All shift amounts are architecturally valid.

A shift amount equal to or greater than the element width does not independently raise an exception.

No implementation-specific shift convention is permitted.

No shift amount may be truncated or reduced modulo the element width to alter these results.

## 16.19.8 Element Width and Capacity

The selected element format determines:

- Element width `W`.
- Logical lane organization.
- Maximum architectural capacity.

For the initial integer formats:

| Format | Element width | Maximum capacity |
|---|---:|---:|
| INT8 | 8 bits | 64 lanes |
| INT16 | 16 bits | 32 lanes |

The architectural vector register width remains 512 bits.

All source and destination operands participating in an instruction shall use the same selected element width.

Unsupported element formats or incompatible operand configurations shall be rejected before destination commitment.

## 16.19.9 VLEN, Predication and Tail Semantics

VSHL, VSHR and VSAR shall respect the shared architectural VLEN.

The following rules apply:

1. Only active logical lanes within VLEN participate.
2. Optional predication follows SV-010.
3. When predication is selected, the mask register must be explicitly selected from M0–M7.
4. A mask bit equal to one enables its corresponding destination lane.
5. A mask bit equal to zero preserves its corresponding destination lane.
6. When predication is not selected, all valid active lanes are enabled.
7. Tail elements remain undisturbed according to SV-013.
8. No operation may access or modify lanes beyond the selected format's capacity.
9. VLEN equal to zero produces a valid no-op.
10. Invalid VLEN values follow SV-012 and must be rejected before destination modification.

## 16.19.10 Register Aliasing and Source Preservation

Source and destination vector register aliasing is permitted.

The following combinations are valid:

- `VD = VA`
- `VD = VB`
- `VA = VB`
- `VD = VA = VB`

All source operands shall be interpreted using their pre-instruction architectural values.

An implementation shall not expose intermediate destination updates as source values during the same instruction.

The architectural result shall be identical whether source and destination register identifiers are equal or different.

## 16.19.11 Arithmetic, Numeric and Exception Boundaries

VSHL, VSHR and VSAR are bit-vector shift operations.

They do not perform:

- Floating-point arithmetic.
- Numeric format conversion.
- Rounding.
- Saturation.
- Sign extension beyond the selected element width.
- Arithmetic overflow detection.
- Arithmetic overflow exceptions.

Bits discarded by a shift are not recoverable through the operation.

Shift amounts greater than or equal to the element width are valid and follow Section 16.19.7.

Architectural configuration exceptions, where applicable, shall follow the established exception architecture.

## 16.19.12 Architectural State and Destination Commitment

A successful operation shall update only the explicitly designated destination vector register.

The operation shall not modify:

- Unrelated vector registers.
- Mask registers.
- VLEN.
- Scalar registers.
- Unrelated architectural state.

Destination commitment shall be atomic at the architectural level.

If an architectural exception prevents successful completion, the destination shall retain its pre-instruction architectural value.

Precise exception and recovery behavior shall follow SV-019.

Dependency ordering shall follow SV-020.

## 16.19.13 Determinism and Execution Independence

The result of every active and enabled lane shall depend exclusively on:

- Its pre-instruction `VA[i]` value.
- Its pre-instruction `VB[i]` value.
- The selected operation.
- The selected element width.

Results shall not depend on:

- Physical lane scheduling.
- Internal datapath width.
- Execution segmentation.
- Pipeline organization.
- Physical execution parallelism.

An implementation may divide a 512-bit vector into smaller physical segments, provided the complete architectural result and commitment behavior remain unchanged.

## 16.19.14 SV-026 Approval Boundary
SV-026 has received explicit architectural approval and is closed at the semantic specification level.

The approval establishes semantic closure only for:

- VSHL — Element-wise logical left shift.
- VSHR — Element-wise logical right shift.
- VSAR — Element-wise arithmetic right shift.

The approved scope establishes per-element shift amounts using a second vector source, unsigned shift amount interpretation, deterministic boundary behavior, and the architectural state rules defined in this section.

The initial supported integer element formats are INT8 and INT16, subject to the applicable architectural format inventory and its formal approval.

SV-026 does not establish:

- Scalar shift semantics or approval of SV-004.
- Additional vector element formats.
- Floating-point shift operations.
- Rotate operations.
- Full-register 512-bit shift operations.
- Opcode allocation.
- Binary instruction encoding.
- Encoding field positions or widths.
- RTL implementation.
- RTL qualification.
- Physical implementation.
- Synthesis authorization.

All additional operation classes or format extensions require separate architectural review and explicit approval.

# 16.20 Vector Rotate Operation Semantics

## 16.20.1 SV-027 — Scope and Operation Inventory

**Decision ID:** SV-027  
**Decision:** Vector Rotate Operation Semantics  
**Status:** APPROVED — SEMANTIC APPROVAL ONLY

SV-027 establishes the initial semantic definition of the following element-wise vector rotate operations:

| Instruction | Operation |
|---|---|
| VROL | Rotate left |
| VROR | Rotate right |

Both operations execute independently on corresponding logical elements within the architectural 512-bit Vector Register File.

Each rotation is confined to its own logical element. No bit may cross an element boundary or move between vector elements.

The initial supported integer element formats are INT8 and INT16, subject to the applicable architectural format inventory and its formal approval.

Floating-point formats are outside the initial SV-027 scope.

## 16.20.2 Architectural Operand Model

Each operation uses three architectural vector register operands:

- `VA`: Source data vector.
- `VB`: Per-element rotation amount vector.
- `VD`: Destination vector.

For every participating logical lane `i`:

- `VA[i]` provides the source element.
- `VB[i]` provides the rotation amount for that element.
- `VD[i]` receives the rotated result.

The three operands shall use the same element width and compatible element organization.

The rotation is independently performed for each corresponding element.

No scalar or uniform rotation amount is implied by these instructions.

## 16.20.3 Per-Element Rotation Amount Interpretation

The rotation amount is independently obtained from the corresponding element of `VB`.

The complete bit pattern of `VB[i]` shall be interpreted as an unsigned integer.

For an element width `W`, the effective rotation amount is:

`r = unsigned(VB[i]) mod W`

The modulo operation is mandatory and applies independently to each logical element.

All possible bit patterns of `VB[i]` represent valid rotation amounts.

A rotation amount equal to or greater than the element width does not independently raise an exception.

## 16.20.4 VROL — Rotate Left

VROL rotates each source element toward more significant bit positions.

For each logical lane `i`, the effective rotation amount is `r`.

When `r = 0`:

`VD[i] = VA[i]`

When `0 < r < W`:

`VD[i] = (VA[i] << r) OR (VA[i] >> (W - r))`

The result is restricted to the original element width `W`.

Bits shifted beyond the most significant bit re-enter through the least significant bit positions.

No bits are discarded.

The operation is performed independently within each element.

## 16.20.5 VROR — Rotate Right

VROR rotates each source element toward less significant bit positions.

For each logical lane `i`, the effective rotation amount is `r`.

When `r = 0`:

`VD[i] = VA[i]`

When `0 < r < W`:

`VD[i] = (VA[i] >> r) OR (VA[i] << (W - r))`

The result is restricted to the original element width `W`.

Bits shifted beyond the least significant bit re-enter through the most significant bit positions.

No bits are discarded.

The operation is performed independently within each element.

## 16.20.6 Rotation Boundary Semantics

The following rules apply to every supported element width `W`:

| Original rotation amount | Effective amount | VROL / VROR behavior |
|---|---:|---|
| `0` | `0` | Original element |
| `0 < amount < W` | Same amount | Rotation by the effective amount |
| `amount = W` | `0` | Original element |
| `amount > W` | `amount mod W` | Rotation by the effective amount |
| Positive multiple of `W` | `0` | Original element |

All rotation amounts are architecturally valid.

No implementation-specific rotation convention is permitted.

## 16.20.7 Element Isolation and Bit Preservation

VROL and VROR shall operate exclusively within each individual logical element.

The operations shall not:

- Transfer bits between adjacent elements.
- Treat the complete 512-bit vector register as one rotation domain.
- Rotate across multiple vector registers.
- Change element ordering.
- Perform arithmetic or numeric conversion.
- Apply sign extension.
- Apply saturation or normalization.
- Perform floating-point operations or rounding.

Every output element shall contain exactly the bit pattern produced by the specified rotation within that element's original width.

## 16.20.8 VLEN, Predication and Tail Interaction

SV-027 shall follow the approved vector architectural state rules.

VLEN validation shall follow SV-011 and SV-012.

Explicit predication shall follow SV-010.

For each logical lane:

- A participating lane enabled by the selected mask receives its rotated result.
- A participating lane disabled by the selected mask preserves its previous destination element.
- Elements outside the active VLEN range remain undisturbed according to SV-013.

When `VLEN = 0`, the operation is a valid no-op and shall not modify the destination.

An invalid VLEN configuration shall be detected before destination modification.

The operations shall not access or modify elements beyond the architectural capacity of the selected format.

## 16.20.9 Register Aliasing and Source Snapshot Semantics

Source/destination aliasing is permitted.

The following configurations are legal:

- `VD = VA`.
- `VD = VB`.
- `VA = VB`.
- `VD = VA = VB`.

All source operands shall be read according to a pre-instruction architectural snapshot.

Destination writes shall not alter source values still required by the same instruction.

Aliasing shall not change the defined rotation result.

## 16.20.10 Architectural Commitment and Exception Behavior

A successful VROL or VROR operation shall commit its destination updates according to the architectural vector commitment rules.

Destination commitment shall be atomic at the architectural instruction level.

If an architectural exception prevents successful completion:

- The previous destination state shall remain preserved according to the applicable exception model.
- No partially committed register result shall become architecturally visible.
- Exception reporting and recovery shall follow SV-019.
- Dependency and ordering behavior shall follow SV-020.

The operations shall not introduce an independent exception class for rotation amounts.

## 16.20.11 Determinism and Implementation Independence

The architectural result shall depend only on:

- The selected operation, VROL or VROR.
- The pre-instruction value of `VA`.
- The pre-instruction value of `VB`.
- The selected element width.
- The applicable VLEN and predication state.

Results shall not depend on:

- Physical lane scheduling.
- Internal datapath width.
- Execution segmentation.
- Pipeline organization.
- Physical execution parallelism.
- Internal backpressure or resource scheduling.

An implementation may divide a 512-bit vector into smaller physical segments, provided the complete architectural result and commitment behavior remain unchanged.

## 16.20.12 Architectural Dependencies

SV-027 depends on the following approved architectural decisions:

| Decision | Dependency |
|---|---|
| SV-010 | Explicit per-instruction predication and mask selection |
| SV-011 | VLEN modification mechanism |
| SV-012 | VLEN range and capacity exception behavior |
| SV-013 | Vector tail preservation |
| SV-019 | Exception precision, destination preservation and recovery |
| SV-020 | Dependency, ordering and architectural commitment |
| SV-026 | Related element-wise vector shift operand and execution conventions |

These dependencies shall be preserved.

SV-027 does not modify or supersede any of these decisions.

## 16.20.13 Verification Requirements

Architectural verification shall cover, at minimum:

- VROL and VROR for INT8 and INT16.
- Zero rotation amounts.
- Rotation amounts smaller than the element width.
- Rotation amounts equal to the element width.
- Rotation amounts greater than the element width.
- Positive multiples of the element width.
- All-zero and all-one element patterns.
- Alternating bit patterns.
- Most-significant-bit and least-significant-bit wraparound.
- Independent rotation of multiple elements.
- VLEN boundary values and zero-length behavior.
- Enabled and disabled mask lanes.
- Tail preservation.
- All permitted source/destination aliasing configurations.
- Exception preservation and atomic destination commitment.
- Determinism across physical segmentation and execution scheduling.

Verification shall establish architectural results and state transitions, not merely internal completion signals.

## 16.20.14 SV-027 Approval Boundary

SV-027 has received explicit architectural approval and is closed at the semantic specification level.

The approval establishes semantic closure only for:

- VROL — Element-wise rotate left.
- VROR — Element-wise rotate right.

The approved scope establishes per-element rotation amounts, unsigned amount interpretation with modulo reduction by element width, independent element-local rotation, bit preservation, deterministic boundary behavior, and the architectural state rules defined in this section.

The initial supported integer element formats are INT8 and INT16, subject to the applicable architectural format inventory and its formal approval.

SV-027 does not establish:

- Scalar rotate semantics.
- Additional vector element formats.
- Floating-point rotation operations.
- Cross-element rotations.
- Full-register 512-bit rotations.
- Multi-register rotations.
- Opcode allocation.
- Binary instruction encoding.
- Encoding field positions or widths.
- RTL implementation.
- RTL qualification.
- Physical implementation.
- Synthesis authorization.

All additional operation classes or format extensions require separate architectural review and explicit approval.


# 16.21 Vector Arithmetic Execution Semantics

This section establishes the approved architectural execution semantics for the mandatory vector arithmetic operations VADD, VSUB, VMUL and VMAC identified by SV-032.

SV-033 defines their element correspondence, operand model, VLEN interaction, predication, tail preservation, operand snapshots, register aliasing, destination commitment, dependencies, concurrency and deterministic architectural behavior.

Numeric representation, format compatibility, arithmetic precision, overflow, saturation, rounding and numerical exception behavior remain subject to SV-008, SV-009 and the applicable Numeric Architecture authority.

## 16.21.1 Architectural Operation Model

The mandatory vector arithmetic operations are:

| Operation | Architectural operation | Sources | Destination |
|---|---|---|---|
| VADD | Element-wise addition | VA, VB | VD |
| VSUB | Element-wise subtraction | VA, VB | VD |
| VMUL | Element-wise multiplication | VA, VB | VD |
| VMAC | Multiply-accumulate | VA, VB, previous VD | VD |

All four operations use the architectural vector register model and operate on corresponding logical elements.

VADD, VSUB and VMUL independently apply their respective operation to each participating logical element.

VMAC independently applies multiplication and accumulation to each participating logical element, using the pre-instruction value of the corresponding destination element as the accumulator.

For each participating logical element i, the functional relationship of VMAC is:

`VD_new[i] = VD_old[i] + (VA[i] × VB[i])`

This expression establishes the architectural operand relationship only. It does not establish evaluation precision, intermediate representation, accumulation precision, rounding, overflow, saturation or numerical exception behavior.

VMAC retains an independent architectural operation identity. It shall not be treated as implicitly equivalent to a separate VMUL instruction followed by a separate VADD instruction.

## 16.21.2 Logical Element Correspondence

The operations use identical logical element indices across their corresponding vector operands.

For each participating logical element i:

1. VA[i] and VB[i] are the corresponding source elements.
2. VD[i] is the corresponding destination element.
3. VMAC additionally consumes the pre-instruction value VD_old[i].
4. No implicit element permutation, displacement, reorganization or cross-lane exchange is performed.
5. The logical correspondence is independent of physical lane organization and execution scheduling.

The architecture shall preserve the defined logical element correspondence regardless of physical segmentation, execution-unit count or internal parallelism.

## 16.21.3 VLEN Interaction and Element Participation

The operations shall respect the architecturally applicable VLEN value.

1. Only logical elements within the active vector range established by VLEN may participate.
2. Elements outside the active range shall not participate in arithmetic evaluation.
3. VLEN shall not be implicitly extended by an arithmetic operation.
4. VLEN values exceeding the applicable architectural capacity shall be handled according to SV-012.
5. VLEN equal to zero is a valid empty active range and shall not cause element arithmetic or vector operand element accesses.
6. No implementation may infer additional active elements from physical vector width or internal execution capacity.

## 16.21.4 Explicit Predication and Mask Interaction

VADD, VSUB, VMUL and VMAC shall respect the applicable explicit vector predication semantics established by SV-010.

For an operation supporting explicit predication:

1. The selected architectural mask determines which active logical lanes participate.
2. A mask-disabled active destination element shall preserve its pre-instruction value.
3. A mask-enabled active destination element may participate subject to all other architectural validation and execution requirements.
4. Mask predication shall not modify VLEN.
5. Mask predication shall not change the mathematical identity of the selected operation.
6. A mask-disabled element shall not become an active arithmetic element through implementation-defined behavior.

Predication and tail handling remain distinct architectural mechanisms.

## 16.21.5 Tail Preservation

All four operations shall preserve the approved TAIL UNDISTURBED policy established by SV-013.

Elements outside VLEN shall preserve their pre-instruction destination values.

Tail elements shall not participate in arithmetic evaluation or generate architectural source-element accesses.

Mask values corresponding to tail positions shall not convert those positions into active elements.

No implementation-defined tail modification is permitted.

## 16.21.6 Operand Read and Snapshot Semantics

Each operation shall consume a coherent pre-instruction architectural snapshot of its required operands.

The following requirements apply:

1. Source values shall correspond to the architectural state applicable to the instruction under SV-020.
2. All participating source elements shall be interpreted from a coherent operand snapshot.
3. A source value shall not be modified by an intermediate destination writeback before its required consumption.
4. Mask-disabled active elements shall not require unnecessary observable arithmetic operand reads.
5. Tail elements shall not require arithmetic operand reads.
6. VMAC shall consume the pre-instruction destination value for every participating accumulator element.
7. Physical buffering, forwarding and execution scheduling shall not alter the architecturally required snapshot.

No implementation may expose a mixture of incompatible architectural source states within one instruction.

## 16.21.7 Register Aliasing

Source and destination register aliasing is permitted, subject to coherent operand snapshot and destination commitment requirements.

The following configurations are architecturally permitted:

- VD = VA.
- VD = VB.
- VA = VB.
- VA = VB = VD, where the applicable instruction operand model permits the same register selection.

For VMAC, VD is both an architectural source of the pre-instruction accumulator value and the destination register.

All required source and accumulator values shall be interpreted from the pre-instruction architectural state.

Aliasing shall not cause intermediate results to replace source values that remain architecturally required by the instruction.

## 16.21.8 VMAC Accumulator Semantics

VMAC consumes two vector source operands and the pre-instruction value of its destination as the corresponding accumulator operand.

For every participating logical element i, the architectural functional relationship is:

`VD_new[i] = VD_old[i] + (VA[i] × VB[i])`

The accumulator is the pre-instruction destination element, not an independently selected third vector register.

The operation shall preserve the architectural identity of VMAC independently of VMUL and VADD.

The exact numeric behavior of the multiplication, accumulation, intermediate result, evaluation precision, rounding, overflow, saturation and exceptional values remains subject to SV-008, SV-009 and the applicable Numeric Operation Profile.

No fused, non-fused, extended-precision or implementation-specific numerical behavior shall be inferred solely from this semantic definition.

## 16.21.9 Destination Preservation and Atomic Commitment

Destination behavior shall comply with SV-019.

1. Successful completion shall commit the architecturally defined destination result.
2. Mask-disabled active elements shall preserve their pre-instruction destination values.
3. Tail elements shall preserve their pre-instruction destination values.
4. An exception preventing successful instruction completion shall prevent partial architectural destination commitment.
5. The destination shall retain its pre-instruction architectural value when the instruction fails before successful completion.
6. Internal partial results may be retained for implementation or recovery purposes but shall not become partially visible architectural destination state.
7. Aliasing shall not weaken the atomic destination commitment requirements.

No physical lane completion or internal segment completion independently establishes architectural instruction completion.

## 16.21.10 Dependencies and Ordering

All four operations shall obey the scalar/vector dependency and ordering requirements established by SV-020.

The architecture shall preserve the required RAW, WAR and WAW dependency behavior.

For VMAC, the pre-instruction destination accumulator value constitutes a required source dependency.

A dependent instruction shall not observe an incomplete or partially committed arithmetic result.

Independent vector arithmetic instructions may execute concurrently when their architectural dependencies and configuration state permit it.

Physical scheduling and execution overlap shall not alter required architectural ordering.

## 16.21.11 Exception Semantics

Arithmetic operations shall follow the vector exception and recovery architecture established by SV-019.

1. An instruction generating an architectural exception shall not be reported as successfully completed.
2. The destination shall follow the atomic commitment and preservation requirements of SV-019.
3. Previously committed architectural state shall remain valid.
4. The faulting instruction shall preserve the required precise architectural exception boundary.
5. Recovery behavior shall not expose partially committed vector arithmetic results.

This section does not independently establish numerical exception classes, numerical exception priority or numeric exceptional-value behavior. Those subjects remain under SV-009 and the applicable system exception architecture.

## 16.21.12 Concurrency and Determinism

The architectural result of each operation shall be independent of physical execution organization.

For identical architectural inputs, configuration state and applicable approved numeric operation profile, the operation shall produce the architecturally defined result.

The result shall not depend on:

- Physical lane count.
- Vector execution-unit count.
- Pipeline depth.
- Internal segmentation.
- Physical lane scheduling.
- Execution overlap with independent instructions.
- Internal buffering or forwarding organization.

Concurrent execution shall preserve coherent operand snapshots, required dependencies, destination commitment and exception boundaries.

## 16.21.13 Mandatory Verification Requirements

A future conforming implementation and independent reference model shall verify at least:

1. Correct logical element correspondence for VADD, VSUB, VMUL and VMAC.
2. VLEN zero and valid active-range behavior.
3. VLEN capacity and overflow validation according to SV-012.
4. Explicit mask interaction and disabled-element preservation.
5. Tail preservation.
6. Source and destination aliasing configurations.
7. Coherent operand snapshots.
8. VMAC use of the pre-instruction destination as accumulator.
9. RAW, WAR and WAW dependency behavior.
10. Atomic destination commitment.
11. Precise exception and recovery behavior.
12. Concurrent execution of independent arithmetic instructions.
13. Determinism across different physical execution organizations.
14. Conformance to the numeric profiles when SV-008 and SV-009 are approved.

Numeric test expectations shall use only formally approved numeric profiles. This section does not authorize a testbench to invent unspecified overflow, precision, rounding or exceptional-value behavior.

## 16.21.14 Numeric Authority and Scope Restrictions

SV-033 establishes vector arithmetic execution semantics only.

The following subjects remain outside its independent authority:

- Supported numeric formats and source/destination format compatibility: SV-008.
- Integer arithmetic width and overflow behavior: applicable approved Numeric Operation Profiles.
- Saturation behavior: applicable approved Numeric Operation Profiles.
- Floating-point precision and intermediate representation: SV-009.
- Floating-point accumulation precision: SV-009.
- Rounding behavior: SV-009.
- NaN, infinity and subnormal behavior: SV-009.
- Numerical exception behavior: SV-009 and the applicable exception architecture.
- Opcode allocation and binary encoding.
- RTL implementation and qualification.
- Physical implementation and synthesis authorization.

No numeric behavior shall be inferred solely from the approval of SV-033.

## 16.21.15 Architectural Decision and Approval Boundary

SV-033 establishes the semantic execution contract for VADD, VSUB, VMUL and VMAC.

It preserves the mandatory operation inventory established by SV-032 and the independent architectural identity of VMAC.

It depends on the approved semantics of SV-010, SV-012, SV-013, SV-019 and SV-020.

SV-008 and SV-009 remain authoritative for numeric format compatibility and numerical operation profiles.

SV-033 approval establishes semantic approval only. It does not authorize opcode allocation, binary encoding, RTL implementation, RTL qualification, implementation verification, physical implementation or synthesis.

## 16.22 Vector Minimum and Maximum Operation Semantics

### 16.22.1 Scope and Operation Inventory

This section establishes the architectural execution semantics for the following vector operations:

- `VMIN`: element-wise minimum selection.
- `VMAX`: element-wise maximum selection.

Both operations compare corresponding logical elements from two source vector registers and select one of the source elements as the destination result.

The operations are element-wise. They do not perform reductions, horizontal comparisons, cross-lane comparisons, scalar comparisons, or cross-register aggregation.

No additional operation is implicitly established by this section.

### 16.22.2 Architectural Operand Model

Each operation uses the following architectural operands:

- `VA`: first source vector register.
- `VB`: second source vector register.
- `VD`: destination vector register.

All operands belong to the architectural vector register file.

The selected operation and element organization shall determine the applicable comparison interpretation.

Both source operands shall use the same element width and compatible element organization for the operation.

No implicit cross-format conversion, widening, narrowing, saturation, or normalization is performed by the integer operation semantics established here.

Floating-point format compatibility remains subject to SV-008 and SV-009.

### 16.22.3 Logical Element Correspondence

For each active logical element index `i`, the operation compares:

- `VA[i]`
- `VB[i]`

The selected result is written to the corresponding destination element `VD[i]`.

The operation shall preserve logical element correspondence.

No permutation, broadcasting, lane reordering, reduction, or cross-element comparison is implied.

The architectural result shall not depend on the physical arrangement of vector lanes or execution resources.

### 16.22.4 Integer Comparison Interpretation

Integer minimum and maximum operations shall distinguish signed and unsigned comparison interpretation.

For signed integer interpretation:

- Values are interpreted using two's-complement representation.
- `VMIN` selects the operand with the smaller signed value.
- `VMAX` selects the operand with the greater signed value.

For unsigned integer interpretation:

- Values are interpreted as non-negative unsigned bit patterns.
- `VMIN` selects the operand with the smaller unsigned value.
- `VMAX` selects the operand with the greater unsigned value.

The signed or unsigned interpretation shall be explicitly determined by the applicable architectural operation definition.

An implementation shall not infer signedness from physical datapath configuration, compiler assumptions, or implementation-specific behavior.

### 16.22.5 Equal Integer Operands

When both integer operands represent equal values under the selected comparison interpretation, either source represents the same numerical value.

For equal-width integer operands, equal values have identical bit patterns under the same interpretation.

Consequently, `VMIN` and `VMAX` shall produce the same destination bit pattern for equal operands.

No additional tie-breaking state or architectural side effect is introduced.

### 16.22.6 Floating-Point Operation Authority

Floating-point minimum and maximum behavior shall be governed exclusively by the applicable approved Numeric Operation Profile.

The following behavior shall not be inferred from the integer semantics defined in this section:

- Quiet NaN handling.
- Signaling NaN handling.
- NaN propagation or selection.
- Positive and negative zero comparison and selection.
- Positive and negative infinity handling.
- Subnormal operand handling.
- Rounding behavior.
- Floating-point exception generation and reporting.

A floating-point `VMIN` or `VMAX` operation is permitted only for source and destination format combinations explicitly authorized by SV-008 and the applicable operation profile under SV-009.

If the applicable Numeric Operation Profile does not define the required behavior, the corresponding floating-point operation combination remains unsupported and shall not be treated as implicitly approved.

### 16.22.7 Selected Operand Preservation

For integer operations, the selected source element shall be transferred to the corresponding destination element without modifying its bit pattern.

The operation shall not perform arithmetic conversion, rounding, saturation, normalization, or implicit sign extension.

For floating-point operations, the selected result representation and any required handling of special values shall follow the applicable Numeric Operation Profile.

The implementation shall not introduce additional transformations beyond those explicitly authorized by the applicable numeric authority.

### 16.22.8 VLEN and Element Capacity

The number of logical elements processed shall be determined by the architectural VLEN state and the capacity of the selected element organization.

The following requirements apply:

1. VLEN shall not exceed the capacity of the selected element organization.
2. VLEN validation shall follow SV-011 and SV-012.
3. VLEN equal to zero shall constitute a valid no-op.
4. No element outside the valid logical range shall be accessed as an active operation element.
5. An invalid VLEN configuration shall follow the applicable Vector Configuration Exception requirements.
6. The destination shall remain architecturally unchanged when a configuration exception prevents successful execution.

No universal element capacity shall be inferred independently of the selected element width and applicable architectural organization.

### 16.22.9 Explicit Predication

`VMIN` and `VMAX` may use explicit per-instruction predication.

When predication is enabled:

- The selected mask register shall be explicitly identified using the architectural mask selection mechanism established by SV-010.
- Mask registers M0–M7 shall remain independently selectable.
- A mask bit equal to one enables the corresponding destination element operation.
- A mask bit equal to zero preserves the corresponding destination element.

When predication is disabled, all valid logical elements within VLEN shall be execution-enabled.

The mask selection and polarity shall not be inferred from implementation state.

Predication controls architectural element execution and destination modification according to the established mask semantics.

### 16.22.10 Tail Preservation

Elements outside the active logical range defined by VLEN shall remain undisturbed.

Tail behavior shall follow SV-013.

The operation shall not:

- Compare tail elements.
- Use tail elements as active arithmetic operands.
- Modify tail destination elements.
- Treat tail elements as implicit padding or valid operation results.

Tail preservation shall remain mandatory regardless of physical vector width, lane segmentation, or implementation parallelism.

### 16.22.11 Operand Snapshot and Read Semantics

The architectural operands shall be observed using a coherent pre-instruction architectural snapshot.

All source values required by the operation shall correspond to the architectural state before destination commitment.

This requirement applies when:

- `VD` aliases `VA`.
- `VD` aliases `VB`.
- `VA` and `VB` identify the same register.
- All three operands identify the same register.

Elements disabled by explicit predication and elements outside VLEN shall not require an architectural comparison or destination modification.

Internal prefetching, buffering, speculation, or physical operand acquisition shall not introduce architectural side effects.

The final architectural result shall be equivalent to execution using the required coherent pre-instruction snapshot.

### 16.22.12 Register Aliasing

The following register aliasing configurations are permitted:

- `VD = VA`.
- `VD = VB`.
- `VA = VB`.
- `VD = VA = VB`.

Aliasing shall not alter the operation's logical element correspondence or comparison interpretation.

The implementation shall preserve the original source values required for all active logical elements until the operation has completed its architectural evaluation.

No implementation-specific aliasing restriction may be introduced as an architectural requirement.

### 16.22.13 Destination Commitment and Exception Behavior

Destination commitment shall be architecturally atomic.

A successful operation shall make the complete architecturally required destination update visible according to the applicable mask and tail preservation rules.

If an exception prevents successful completion:

- The previous architectural destination state shall be preserved.
- No partial destination update shall become architecturally visible.
- Exception classification, reporting, recovery, and restart behavior shall follow SV-019 and the applicable exception architecture.

An implementation may use internal partial execution, buffering, or intermediate results, provided that no prohibited partial architectural destination state becomes visible.

### 16.22.14 Dependencies and Ordering

`VMIN` and `VMAX` shall participate in the architectural dependency and ordering model established by SV-020.

The implementation shall correctly enforce:

- Read-after-write (RAW) dependencies.
- Write-after-read (WAR) dependencies.
- Write-after-write (WAW) dependencies.
- Dependencies involving VLEN.
- Dependencies involving the selected mask register.
- Dependencies involving source and destination vector registers.

Register aliasing shall not weaken or bypass required dependency enforcement.

Independent operations may execute concurrently when no architectural dependency or resource constraint prevents it.

Architectural commitment and visibility shall remain deterministic.

### 16.22.15 Concurrency and Determinism

`VMIN` and `VMAX` shall produce deterministic architectural results for equivalent instruction streams and equivalent initial architectural state.

The result shall not depend on:

- Physical lane count.
- Internal datapath width.
- Pipeline depth.
- Execution segmentation.
- Scheduling decisions.
- Internal buffering.
- Backpressure.
- Physical execution latency.
- The degree of internal parallelism.

Concurrent execution of independent vector operations shall not alter the architectural result of either operation.

Implementations shall preserve the same architectural behavior regardless of their internal execution strategy.

### 16.22.16 Mandatory Verification Requirements

An implementation claiming compliance with SV-034 shall demonstrate, at minimum:

1. Correct `VMIN` operation for signed integer operands.
2. Correct `VMAX` operation for signed integer operands.
3. Correct `VMIN` operation for unsigned integer operands.
4. Correct `VMAX` operation for unsigned integer operands.
5. Correct comparison behavior for positive and negative signed values.
6. Correct behavior at signed minimum and maximum representable values.
7. Correct behavior at unsigned zero and maximum representable values.
8. Correct handling of equal operands.
9. Correct preservation of the selected source bit pattern.
10. Correct logical element correspondence.
11. Correct VLEN handling.
12. Correct VLEN-zero no-op behavior.
13. Correct invalid-capacity exception behavior.
14. Correct explicit mask-register selection.
15. Correct mask-enabled destination updates.
16. Correct preservation of mask-disabled destination elements.
17. Correct tail preservation.
18. Correct behavior for all permitted source/destination aliasing configurations.
19. Correct coherent pre-instruction source snapshot behavior.
20. Correct atomic destination commitment.
21. Correct preservation of the previous destination state after an applicable exception.
22. Correct RAW, WAR, and WAW dependency enforcement.
23. Correct ordering involving VLEN and mask state.
24. Correct deterministic behavior under concurrent independent execution.
25. Correct architectural results across different physical lane counts, datapath widths, segmentation strategies, scheduling conditions, and backpressure scenarios.

Floating-point verification shall be performed only for explicitly authorized format and operation-profile combinations.

Such verification shall include all applicable NaN, signed-zero, infinity, subnormal, rounding, and exception cases required by the governing Numeric Operation Profile.

Verification shall use an independent architectural reference model and shall validate complete 512-bit destination state, including preservation of elements outside the architecturally modified range.

Passing instruction-acceptance or completion-signaling tests alone shall not establish compliance.

### 16.22.17 Numeric Authority and Scope Restrictions

SV-034 establishes the semantic execution contract for integer `VMIN` and `VMAX` and defines the architectural boundaries for their floating-point use.

The following authorities remain applicable:

- SV-008: Supported numeric formats and operation compatibility.
- SV-009: Floating-point operation profiles.
- SV-010: Explicit mask selection and predication.
- SV-011: VLEN modification semantics.
- SV-012: VLEN capacity and overflow exceptions.
- SV-013: Vector tail preservation.
- SV-019: Vector exception, recovery, and partial-completion semantics.
- SV-020: Scalar/vector dependency and ordering semantics.

SV-034 does not independently approve floating-point format combinations or numerical behavior that has not been explicitly authorized by the applicable Numeric Operation Profile.

No additional arithmetic operation, numeric conversion, saturation rule, rounding mode, or exception behavior shall be inferred from this section.

### 16.22.18 Architectural Decision and Approval Boundary

SV-034 — Vector Minimum and Maximum Operation Semantics — is APPROVED.

The approved scope establishes:

- `VMIN` and `VMAX` as element-wise vector minimum and maximum operations.
- Explicit signed and unsigned integer comparison interpretation.
- Floating-point behavior subject to SV-008, SV-009, and the applicable Numeric Operation Profiles.
- Logical element correspondence and selected operand preservation.
- VLEN, explicit predication, and tail preservation.
- Coherent pre-instruction operand snapshots and permitted register aliasing.
- Atomic destination commitment and precise exception behavior.
- Dependency enforcement, concurrency isolation, and deterministic architectural results.
- Mandatory independent verification requirements.

This approval establishes architectural semantic requirements only.

It does not authorize:

- Opcode allocation.
- Binary instruction encoding.
- Instruction field allocation.
- RTL implementation.
- RTL qualification.
- Physical implementation.
- Synthesis.
- Timing, area, or power qualification.

The implementation and verification of SV-034 remain subject to the applicable architectural closure, qualification, and explicit authorization gates.

# 16.23 SV-035 — Mixed-Width Vector Operations: VLEN, Capacity and Logical Lane Domain Semantics

**Decision ID:** SV-035  
**Status:** APPROVED  
**Scope:** Vector architectural semantics  
**ISA Version:** 3.0.0

## 16.23.1 Purpose and Architectural Scope

SV-035 establishes the common architectural rules governing VLEN, effective element capacity, logical lane domains and operand correspondence for vector operations involving different element widths or element organizations.

Its purpose is to ensure that vector operations have an unambiguous logical execution domain independently of physical register segmentation, element width or implementation organization.

SV-035 defines:

- VLEN interpretation as a logical element count.
- Effective operation capacity.
- Mixed-width operand validation.
- Logical lane correspondence.
- Physical element mapping constraints.
- Mask and tail interaction.
- Configuration validation.
- Operand preservation and destination commitment.
- Dependency and concurrency requirements.
- Mandatory independent verification.

SV-035 establishes common architectural rules. Operation-specific semantics remain authoritative where explicitly defined by an approved decision.

## 16.23.2 Architectural Vector Register Width

Each architectural vector register has a width of 512 bits.

The architectural vector register file contains 32 registers, V0–V31.

For an element width E, the physical element capacity of one 512-bit register is:

`C(E) = 512 / E`

Where E is expressed in bits and must divide 512 exactly.

The following capacities apply:

| Element width | Elements per register |
|---|---:|
| 8 bits | 64 |
| 16 bits | 32 |
| 32 bits | 16 |
| 64 bits | 8 |
| 128 bits | 4 |
| 256 bits | 2 |
| 512 bits | 1 |

These capacities describe physical storage only. They do not independently define the legal execution capacity of an instruction.

An operation must validate its own logical execution domain and every participating operand.

## 16.23.3 VLEN Architectural Meaning

VLEN represents the number of logical elements participating in a vector operation.

VLEN does not represent:

- A fixed number of bits.
- A fixed number of bytes.
- A physical vector segment count.
- A physical register offset.
- An implementation-specific execution width.

The shared architectural VLEN retains the range and modification semantics established by SV-011 and SV-012.

The legal architectural range remains:

`0 <= VLEN <= 64`

An operation may impose a lower effective capacity according to its operand widths, operand organization and operation-specific semantics.

SV-035 does not modify the shared VLEN register, its encoding, its range or its approved modification mechanisms.

## 16.23.4 Operation-Defined Logical Element Domain

Every vector instruction must define one logical execution domain.

The logical domain identifies:

1. The number of logical elements.
2. The logical element index range.
3. The participating source elements.
4. The destination element correspondence.
5. The element width or widths applicable to each operand.
6. Any explicit mapping between different operand organizations.

Unless a specific approved operation defines otherwise, logical lane indices begin at zero and increase in ascending order.

The active logical lane range is:

`0 <= i < VLEN`

An instruction must not infer a different logical execution domain from its physical implementation.

## 16.23.5 Effective Operation Capacity

Every vector instruction must determine its effective capacity before execution.

For an operation whose operands use one element per logical lane, the capacity of each operand is calculated from its architectural register width and applicable element width.

The effective operation capacity is the minimum capacity among all operands and architectural resources required by the operation.

For a set of participating operands O:

`Coperation = min(Coperand(0), Coperand(1), ..., Coperand(n))`

This expression applies only when each operand has a directly defined one-element-per-logical-lane mapping.

Operations involving conversions, expansion, packing, reduction, permutation, multi-register sources or other non-identical element organizations must use their explicitly defined operation-specific capacity and mapping rules.

The instruction is valid only when:

`0 <= VLEN <= Coperation`

A capacity violation must generate the applicable Vector Configuration Exception under SV-012.

No operand evaluation, destination commitment or architectural side effect attributable to the invalid operation may occur before the configuration failure is established.

## 16.23.6 Mixed-Width Operand Correspondence

An operation involving different element widths must explicitly define how its operands correspond to logical lanes.

For each logical lane i, the instruction semantics must identify the source element or elements associated with that lane and the destination element produced by it.

Different element widths do not authorize implicit reinterpretation, truncation, extension, packing, unpacking or conversion.

Where the operation uses one element from each operand per logical lane, each operand must provide a valid element at the corresponding logical index.

Where the operation requires a different relationship, such as multiple source elements contributing to one destination element or one source element producing multiple destination elements, that relationship must be explicitly defined by the operation's approved semantics.

No implementation may infer an undocumented correspondence from physical register layout.

## 16.23.7 Conversion and Extended-Width Operation Authority

SV-035 does not replace or modify SV-017.

Vector widening and narrowing conversions must continue to follow the explicit 2× and 4× conversion ratios, segment selection, conversion capacity, logical-to-physical mapping and destination preservation rules established by SV-017.

The SV-017 conversion capacity formula remains authoritative:

`Cconv = 512 / max(SourceElementWidth, DestinationElementWidth)`

Where applicable, the conversion instruction must use its explicit segment selection and mapping rules.

SV-035 does not authorize:

- New conversion ratios.
- Implicit conversion segment selection.
- Implicit widening or narrowing.
- Multi-register conversion results.
- Extended-width architectural results.
- A modification of the 512-bit architectural register width.

Any operation producing extended-width results must have separately approved semantics.

## 16.23.8 Logical and Physical Lane Separation

Logical lane indices are architectural identifiers.

Physical lane indices, register offsets, execution segments and datapath positions are implementation details unless an approved operation explicitly defines a physical segment selection as an architectural operand.

The implementation must preserve the approved logical-to-physical mapping.

Physical segmentation may divide a vector into smaller execution units, but it must not:

- Change the logical lane count.
- Change operand correspondence.
- Change mask indexing.
- Change destination element identity.
- Change tail preservation.
- Introduce implicit element conversion.
- Change architectural results.

All physical execution arrangements must remain equivalent to the defined logical operation.

## 16.23.9 Mask Interaction

Vector operations subject to predication must follow SV-010.

The instruction must explicitly select the applicable architectural mask register.

Mask bits are interpreted using logical lane indices.

For logical lane i:

- Mask bit 1 enables the lane.
- Mask bit 0 disables the lane.

Mask indexing must not depend on element width, physical segment position or execution-unit organization.

A masked-off lane must not perform an architecturally visible operation or modify its destination elements.

Where an operation maps multiple physical elements to one logical lane, all predication behavior must follow the operation's explicitly approved logical mapping.

SV-035 does not establish new mask registers, mask-selection mechanisms or polarity rules.

## 16.23.10 VLEN and Tail Preservation

Only logical lanes satisfying:

`0 <= i < VLEN`

may participate in the operation.

Elements outside the active logical execution domain must remain undisturbed according to SV-013 and the operation-specific destination semantics.

Tail preservation must apply to the actual destination elements identified by the operation's logical-to-physical mapping.

Physical segmentation must not cause an inactive destination element to be overwritten.

An operation must not implicitly zero, compact, initialize or otherwise modify inactive tail elements unless a separately approved operation explicitly defines that behavior.

## 16.23.11 VLEN Zero and Boundary Conditions

VLEN equal to zero represents an empty logical execution domain.

For ordinary vector operations, VLEN equal to zero must not cause an active element evaluation or destination element modification.

Any operation-specific scalar effects, control effects or exception rules must remain governed by that operation's approved semantics.

For nonzero VLEN, the instruction must validate its effective operation capacity before execution.

The following boundary conditions are mandatory:

- VLEN equal to zero.
- VLEN equal to one.
- VLEN equal to the effective operation capacity.
- VLEN immediately below the effective operation capacity.
- VLEN greater than the effective operation capacity.
- VLEN greater than the architectural maximum.

Invalid configurations must be rejected before destination commitment.

## 16.23.12 Operand Snapshot and Register Aliasing

All source operands required by an instruction must be observed from the pre-instruction architectural state.

Register aliasing remains permitted where the individual operation allows it.

When source and destination registers alias:

- Source elements must be captured according to the pre-instruction state.
- Destination updates must not alter source values still required by the operation.
- Physical implementation scheduling must not expose partially committed results as source operands.

SV-035 does not independently expand or restrict the aliasing permissions established by existing operation-specific decisions.

## 16.23.13 Destination Commitment and Exception Behavior

Destination commitment must follow SV-019 and the applicable operation-specific exception semantics.

An invalid VLEN or effective capacity configuration must prevent destination commitment.

For operations requiring atomic destination updates, no partial architectural destination result may become visible.

When an operation defines a different completion or partial-progress model, its approved exception and recovery semantics remain authoritative.

An implementation must not introduce new exception behavior merely because different element widths or physical segmentations are involved.

Unrelated architectural state must remain unchanged, except for state explicitly required by the applicable exception architecture.

## 16.23.14 Dependencies and Ordering

Mixed-width vector operations must preserve the dependency and ordering rules established by SV-020.

The dependency model must account for:

- All source vector registers.
- Destination vector registers.
- Applicable mask registers.
- Shared VLEN state.
- Operation-specific control operands.
- Any explicitly defined conversion or segment-selection operands.

RAW, WAR and WAW dependencies must be respected.

A change to VLEN or an applicable mask state must not be observed inconsistently by an instruction already executing.

The implementation must preserve the architectural operand snapshot and dependency semantics regardless of physical scheduling.

## 16.23.15 Concurrency and Determinism

Implementations may execute logical lanes:

- In parallel.
- Sequentially.
- In multiple physical segments.
- Across multiple execution units.
- Through pipelined or buffered execution.
- With variable internal latency.

These implementation choices must not change the architectural logical execution domain or result.

For identical architectural inputs, operation semantics and approved numeric profiles, conforming implementations must produce equivalent architectural behavior.

The result must not depend on:

- Physical vector width.
- Execution-unit count.
- Segment size.
- Lane scheduling order.
- Pipeline depth.
- Resource arbitration.
- Backpressure.
- Internal latency.

## 16.23.16 Mandatory Verification Requirements

Future implementation qualification must independently verify:

1. Correct interpretation of VLEN as a logical element count.
2. Correct architectural VLEN range.
3. Correct 512-bit register capacity calculations.
4. Correct capacity for 8-bit elements.
5. Correct capacity for 16-bit elements.
6. Correct capacity for 32-bit elements.
7. Correct capacity for 64-bit elements.
8. Correct effective capacity for operations with multiple operands.
9. Correct rejection of VLEN above effective capacity.
10. Correct VLEN equal to zero behavior.
11. Correct VLEN equal to one behavior.
12. Correct maximum-capacity execution.
13. Correct logical lane indexing.
14. Correct mixed-width operand correspondence.
15. Correct rejection of undocumented operand mappings.
16. Correct logical-to-physical mapping.
17. Correct mask bit-to-logical-lane correspondence.
18. Correct preservation of masked-off elements.
19. Correct tail preservation.
20. Correct source-before-destination snapshot behavior.
21. Correct behavior under permitted register aliasing.
22. Correct destination commitment.
23. Correct exception behavior on invalid configurations.
24. Correct dependency handling involving VLEN.
25. Correct dependency handling involving mask state.
26. Correct execution under physical segmentation.
27. Correct execution under parallel lane scheduling.
28. Deterministic results under variable latency.
29. Deterministic results under backpressure.
30. Identical architectural results across different physical execution organizations.
31. Continued compliance with SV-017 conversion capacity and segment rules.
32. Continued compliance with SV-019 exception and commitment semantics.
33. Continued compliance with SV-020 dependency and ordering semantics.
34. Independent reference-model agreement for all approved operation cases.

Verification must include boundary values and combinations of element widths, operand organizations, VLEN, masks, tails and aliasing.

Passing these requirements must be demonstrated through reproducible implementation evidence. Architectural approval alone does not establish implementation correctness.

## 16.23.17 Numeric Authority and Scope Restrictions

SV-035 does not establish new numeric behavior.

Integer and floating-point arithmetic, conversion, rounding, overflow, underflow, NaN handling and exceptional numeric values remain governed by the applicable approved Numeric Operation Profiles and numeric architecture.

SV-035 does not authorize a format combination merely because its element width fits within a 512-bit register.

An operation and format combination must already have explicit architectural and numeric approval.

SV-035 does not authorize:

- New vector instructions.
- New numeric formats.
- New conversion ratios.
- Implicit element-width conversion.
- Implicit multi-register results.
- Opcode allocation.
- Binary instruction encoding.
- RTL implementation.
- RTL qualification.
- Physical implementation.
- Synthesis.
- Timing closure.
- Claims of achieved 300 MHz operation.

## 16.23.18 Architectural Decision and Approval Boundary

SV-035 establishes the common architectural contract for VLEN, effective operation capacity and logical lane correspondence in vector operations involving different element widths or organizations.

Its approval confirms the semantic rules defined in this section.

It does not modify previously approved decisions, including SV-010 through SV-034.

Where an approved operation-specific decision defines a more specific mapping, capacity, exception or destination rule, that decision remains authoritative within its scope.

Any future extension that contradicts or changes these rules requires a separate explicit architectural decision.

**SV-035 — Mixed-Width Vector Operations: VLEN, Capacity and Logical Lane Domain Semantics — APPROVED.**

This approval establishes semantic approval only. It does not authorize opcode allocation, binary encoding, RTL implementation, RTL qualification, physical implementation or synthesis.

**Synthesis Authorization: NOT APPROVED.**  
**300 MHz: NOT YET ACHIEVED.**

## 16.24 SV-036 — Vector Division Operation Semantics (`VDIV`)

**Decision ID:** SV-036  
**Status:** APPROVED  
**Operation:** `VDIV`  
**Classification:** Mandatory — Initial N200 Vector Instruction Set  
**ISA Version:** 3.0.0

### 16.24.1 Purpose

`VDIV` defines element-wise vector division between two vector source operands.

The operation is mandatory in the initial N200 vector instruction set. Its potentially higher execution latency compared with basic arithmetic operations does not change its mandatory architectural status.

### 16.24.2 Operand Semantics

The operation uses:

- `VA`: dividend vector source.
- `VB`: divisor vector source.
- `VD`: destination vector.

For each active logical lane, the operation computes the division of the corresponding elements of `VA` and `VB`.

The operation follows one-to-one lane correspondence. No implicit lane rearrangement, broadcasting, or element-format conversion is permitted.

### 16.24.3 Vector Length and Capacity

`VDIV` shall comply with the approved vector-length and effective-capacity rules.

- Only lanes within the architecturally active vector range are eligible for execution.
- `VLEN = 0` follows the established zero-length operation semantics.
- Capacity validation and invalid vector-length behavior follow SV-035.
- No additional capacity or length behavior is introduced by this decision.

### 16.24.4 Mask Semantics

`VDIV` shall follow the explicit mask-selection semantics approved in SV-010.

- Only enabled lanes are eligible for execution.
- Masked-off destination elements shall preserve their previous values.
- Mask interpretation shall not depend on implementation parallelism.
- Mask behavior shall remain consistent with the approved vector architectural state.

### 16.24.5 Tail Semantics

`VDIV` shall follow the vector tail-handling rules approved in SV-013.

Elements outside the active vector length shall not be modified by the operation.

### 16.24.6 Numeric Profiles and Division Behavior

Division behavior shall be governed by the applicable approved numeric profiles.

**Integer division**

- Integer division behavior shall follow the applicable integer numeric profile.
- Signed and unsigned interpretation shall be determined by the operation's applicable numeric format and profile.
- No additional rounding, overflow, or exceptional-result behavior is defined by SV-036.

**Floating-point division**

- Floating-point division shall follow the applicable floating-point numeric profile.
- Precision, rounding, exceptional values, and exception behavior shall not be inferred independently of the approved profiles.
- SV-008 and SV-009 remain authoritative for supported formats and floating-point operation profiles.

**General restrictions**

- No implicit numeric-format conversion is permitted.
- Division-by-zero behavior shall be defined by the applicable numeric profile.
- Overflow, underflow, NaN, infinity, and representational-limit behavior shall not be independently invented by this operation definition.
- SV-036 does not override or supersede any approved numeric-profile decision.

### 16.24.7 Operand Aliasing and Dependency Semantics

`VDIV` shall comply with the approved operand aliasing and dependency rules.

- Source and destination aliasing shall follow the established architectural rules.
- Operand values shall be evaluated according to the approved operand snapshot semantics.
- RAW, WAR, and WAW dependency handling shall follow SV-020.
- The implementation shall not expose intermediate partial results as architecturally committed destination state.

### 16.24.8 Exceptions and Fault Determinism

`VDIV` shall follow the exception and fault-selection semantics approved in SV-019.

- Fault behavior shall be deterministic.
- Lane fault selection shall follow the approved architectural ordering rules.
- Exception handling shall not depend on physical execution order or implementation latency.
- No new exception priority or recovery mechanism is introduced by SV-036.

### 16.24.9 Destination Commitment

Destination commitment shall be atomic at the architectural operation level.

The destination shall be updated only when the operation completes successfully under the applicable numeric and exception rules.

An unsuccessful operation shall not expose a partially committed architectural destination.

### 16.24.10 Concurrency and Determinism

`VDIV` shall comply with the approved concurrency model.

- Independent operations may execute concurrently.
- Architectural results shall not depend on physical execution latency.
- Internal lane segmentation or parallel execution shall not alter the specified result.
- Dependency and completion behavior shall follow the approved operation and concurrency semantics.

### 16.24.11 Verification Requirements

The verification plan for `VDIV` shall include, at minimum:

1. Signed and unsigned integer division.
2. Positive, negative, and zero-valued operands where applicable.
3. Minimum and maximum representable integer values.
4. Division-by-zero behavior under each applicable numeric profile.
5. Floating-point division across the supported formats and profiles.
6. Rounding, precision, overflow, underflow, NaN, and infinity behavior as defined by those profiles.
7. Masked and unmasked execution.
8. Destination preservation for masked-off lanes.
9. Tail handling.
10. Zero-length and boundary vector lengths.
11. Source/destination aliasing.
12. Dependency and exception behavior.
13. Concurrent execution and deterministic architectural results.
14. Comparison against an independent reference model implementing the approved numeric profiles.

### 16.24.12 Architectural Decision

The following decisions are approved:

- `VDIV` is a mandatory operation in the initial N200 vector instruction set.
- Division is element-wise, with one-to-one logical lane correspondence.
- Vector length, capacity, masks, and tails follow their previously approved architectural decisions.
- Integer and floating-point behavior is governed by the applicable numeric profiles.
- Aliasing, dependencies, exceptions, destination commitment, and concurrency follow the previously approved architectural rules.
- No implicit format conversion is introduced.

### 16.24.13 Implementation Authorization Boundary

SV-036 is a semantic architectural approval only.

It does not authorize:

- Opcode assignment.
- Instruction encoding or field allocation.
- RTL implementation.
- Synthesis.
- Physical design or fabrication.
- Any change to the current synthesis authorization status.

**Synthesis Authorization: NOT APPROVED.**  
**300 MHz Target: NOT YET ACHIEVED.**

## 16.25 SV-037 — Vector Unary Arithmetic Semantics (`VNEG`, `VABS`)

**Decision ID:** SV-037  
**Status:** APPROVED  
**Operations:** `VNEG`, `VABS`  
**Classification:** Mandatory — Initial N200 Vector Instruction Set  
**ISA Version:** 3.0.0

### 16.25.1 Purpose and Architectural Scope

SV-037 establishes the architectural semantics of the mandatory vector unary arithmetic operations:

- `VNEG`: Element-wise negation.
- `VABS`: Element-wise absolute value.

Both operations are mandatory in the initial N200 vector instruction set.

The operations share the unary vector execution model but retain distinct numerical semantics.

### 16.25.2 Operand Model

Both operations use:

- `VA`: Vector source operand.
- `VD`: Vector destination operand.

Each active logical destination lane corresponds to exactly one logical source lane.

No implicit broadcasting, lane rearrangement, or numeric-format conversion is permitted.

Source and destination aliasing shall follow the approved architectural operand snapshot and dependency rules.

### 16.25.3 VNEG — Element-wise Negation

For each eligible logical lane, `VNEG` computes the arithmetic negation of the corresponding source element.

Integer negation shall follow the applicable approved integer numeric operation profile, including its interpretation, evaluation width, representational limits, overflow behavior, and exception rules.

Floating-point negation shall follow the applicable approved floating-point numeric profile.

SV-037 does not independently define rounding, overflow, exceptional-result, or representational-limit behavior.

No implicit conversion between numeric formats is permitted.

### 16.25.4 VABS — Element-wise Absolute Value

For each eligible logical lane, `VABS` computes the absolute value of the corresponding source element.

Integer absolute-value behavior shall follow the applicable approved integer numeric operation profile.

The minimum representable signed integer and other representational boundary cases shall be handled according to that profile. No independent overflow, saturation, or exceptional-result behavior is introduced by SV-037.

Floating-point absolute-value behavior shall follow the applicable floating-point numeric profile.

NaN, infinity, subnormal, signed-zero, and other exceptional representation behavior shall not be inferred independently of the approved numeric authority.

No implicit conversion between numeric formats is permitted.

### 16.25.5 Vector Length and Effective Capacity

Both operations shall comply with the approved vector-length and effective-capacity semantics.

- Only logical lanes within the active vector range are eligible for execution.
- `VLEN = 0` follows the established zero-length operation semantics.
- Effective capacity and invalid configuration behavior follow SV-035.
- No additional vector-length or capacity behavior is introduced by SV-037.

### 16.25.6 Mask Semantics

Both operations shall follow the explicit mask-selection semantics approved in SV-010.

- Only enabled lanes are eligible for execution.
- Masked-off destination elements shall preserve their previous values.
- Mask interpretation shall not depend on physical execution parallelism.
- Mask state shall remain architecturally consistent.

### 16.25.7 Tail Semantics

Both operations shall follow the vector tail-handling rules approved in SV-013.

Elements outside the active vector length shall not be modified.

### 16.25.8 Operand Snapshots, Aliasing and Dependencies

Both operations shall comply with the approved operand snapshot and aliasing rules.

- Source operands shall be evaluated using the approved architectural snapshot semantics.
- Source and destination aliasing shall follow the established architectural rules.
- RAW, WAR, and WAW dependency handling shall follow SV-020.
- No intermediate or partially computed result shall become architecturally visible as a committed destination.

### 16.25.9 Exceptions and Fault Determinism

Both operations shall comply with the approved exception and fault-selection semantics in SV-019.

- Fault behavior shall be deterministic.
- Exception selection shall not depend on physical execution order or implementation latency.
- Numeric exceptions shall follow the applicable approved numeric profiles.
- SV-037 introduces no independent exception priority or recovery mechanism.

### 16.25.10 Destination Commitment

Destination commitment shall be atomic at the architectural operation level.

The destination shall be updated only when the operation completes successfully under the applicable numeric and exception rules.

An unsuccessful operation shall not expose a partially committed architectural destination.

Masked-off and tail elements shall retain their required prior values.

### 16.25.11 Concurrency and Determinism

Both operations shall comply with the approved vector concurrency model.

- Independent operations may execute concurrently.
- Architectural results shall not depend on physical execution latency.
- Internal lane segmentation or parallel execution shall not alter specified results.
- Dependency and completion behavior shall follow the approved architectural rules.

### 16.25.12 Mandatory Verification Requirements

Verification shall include, at minimum:

1. Integer negation and absolute-value behavior under each applicable approved integer profile.
2. Positive, negative, and zero-valued operands.
3. Minimum and maximum representable integer values.
4. Integer overflow and representational boundary behavior.
5. Floating-point execution across supported formats and approved profiles.
6. NaN, infinity, subnormal, and signed-zero cases as defined by the numeric profiles.
7. Masked and unmasked execution.
8. Preservation of masked-off destination elements.
9. Tail preservation.
10. Zero-length and boundary vector lengths.
11. Source/destination aliasing.
12. RAW, WAR, and WAW dependencies.
13. Exception selection and architectural destination atomicity.
14. Concurrent execution and deterministic results.
15. Comparison against an independent reference model implementing the approved numeric profiles.

### 16.25.13 Architectural Decision

The following decisions are approved:

- `VNEG` is mandatory in the initial N200 vector instruction set.
- `VABS` is mandatory in the initial N200 vector instruction set.
- Both operations use one-to-one logical lane correspondence.
- Integer and floating-point behavior follows the applicable approved numeric profiles.
- VLEN, effective capacity, masks, and tails follow their previously approved architectural decisions.
- Operand snapshots, aliasing, dependencies, exceptions, destination commitment, concurrency, and determinism follow the previously approved architectural rules.
- No implicit numeric-format conversion is introduced.

### 16.25.14 Implementation Authorization Boundary

SV-037 is a semantic architectural approval only.

It does not authorize:

- Opcode assignment.
- Instruction encoding or field allocation.
- RTL implementation.
- Synthesis.
- Physical design or fabrication.
- Any change to the current synthesis authorization status.

**Synthesis Authorization: NOT APPROVED.**  
**300 MHz Target: NOT YET ACHIEVED.**

# N200 ISA v3 — SV-038 Widening Vector Arithmetic Semantics

**Document:** `Docs/architecture/N200_ISA_V3_SPECIFICATION.md`  
**Branch:** `main`  
**Decision:** SV-038  
**Status:** APPROVED — SEMANTIC  
**Document Version:** `0.19.0`  
**ISA Version:** `3.0.0`

---

## 1. Actualizar metadata

En la cabecera del documento:

```markdown
- Document Version: `0.19.0`
```

Mantener sin cambios:

```markdown
- ISA Version: `3.0.0`
- Target Frequency: 300 MHz — NOT YET ACHIEVED
- Synthesis Authorization: NOT APPROVED
```

---

## 2. Insertar nueva sección §16.26

Insertar después de §16.25.14 y antes de la siguiente sección principal.

# 16.26 SV-038 — Widening Vector Arithmetic Semantics

## 16.26.1 Purpose and Architectural Scope

SV-038 establishes the architectural semantics for vector arithmetic operations that produce elements wider than their corresponding source elements.

This decision defines the initial mandatory widening arithmetic operation families:

- Widening addition.
- Widening subtraction.
- Widening multiplication.

The approved result-width ratios are:

- 2× the source element width.
- 4× the source element width.

Each instruction produces its result within one architectural vector destination register of 512 bits.

SV-038 distinguishes widening arithmetic from widening and narrowing conversions established by SV-017.

A conversion changes an element representation or width according to an approved conversion rule.

Widening arithmetic performs an arithmetic operation and produces a wider arithmetic result.

The two concepts shall not share implicit semantics.

SV-038 does not establish widening multiply-accumulate semantics.

SV-038 does not authorize architectural results spanning multiple destination registers.

## 16.26.2 Mandatory Operation Families

The following operation families are mandatory within the initial SV-038 semantic scope:

| Operation family | Architectural behavior | Status |
|---|---|---|
| Widening addition | Adds corresponding source elements and produces wider results | Mandatory |
| Widening subtraction | Subtracts corresponding source elements and produces wider results | Mandatory |
| Widening multiplication | Multiplies corresponding source elements and produces wider results | Mandatory |

These operation families become part of the mandatory architectural vector arithmetic inventory.

Their exact legal source and destination format combinations remain subject to approved Numeric Operation Profiles and applicable format decisions.

SV-038 does not assign instruction mnemonics, opcode values, function codes or binary encodings.

## 16.26.3 Source and Destination Element Widths

Every widening arithmetic operation must explicitly identify:

1. Source element width.
2. Destination element width.
3. Source operand count.
4. Source element interpretation.
5. Destination element interpretation.
6. Arithmetic evaluation width.
7. Logical lane correspondence.
8. Applicable Numeric Operation Profile.

For the initial widening ratios:

`Wdestination = 2 × Wsource`

or:

`Wdestination = 4 × Wsource`

Where:

- `Wsource` is the applicable source element width.
- `Wdestination` is the destination element width.

An operation must not infer its destination width from physical datapath organization.

Source and destination widths must be explicitly defined by the applicable operation and Numeric Operation Profile.

## 16.26.4 Widening Addition Semantics

For every active logical lane i, widening addition performs an addition of the corresponding source elements.

The operation must:

1. Read the source elements from the pre-instruction architectural state.
2. Interpret each source according to its approved numeric profile.
3. Extend source values to the required arithmetic evaluation width using the approved signed or unsigned interpretation.
4. Perform the addition.
5. Produce the result using the approved destination representation.
6. Commit the result according to the atomic destination rules of this section.

For integer operations:

- Signed operands require sign extension.
- Unsigned operands require zero extension.
- The operation must not reinterpret a signed source as unsigned or vice versa without explicit numeric authority.

The Numeric Operation Profile determines the arithmetic evaluation width and overflow behavior.

No modular, saturating or exception-based overflow behavior may be inferred without explicit numeric approval.

## 16.26.5 Widening Subtraction Semantics

For every active logical lane i, widening subtraction performs the subtraction of corresponding source elements.

The operation must:

1. Read both source elements from the pre-instruction architectural state.
2. Interpret both operands according to the approved numeric profile.
3. Extend operands to the required arithmetic evaluation width.
4. Perform the subtraction in the defined operand order.
5. Produce the result in the approved destination representation.
6. Commit the result according to the atomic destination rules of this section.

Operand order is architecturally significant.

The implementation must not reverse the source operands or change subtraction direction because of physical execution scheduling.

Signedness, arithmetic width, overflow and exceptional behavior remain governed by the applicable Numeric Operation Profile.

## 16.26.6 Widening Multiplication Semantics

For every active logical lane i, widening multiplication multiplies the corresponding source elements and produces a wider destination element.

The operation must explicitly define:

- Source element widths.
- Source signedness.
- Mathematical multiplication interpretation.
- Intermediate arithmetic width.
- Destination element width.
- Result interpretation.
- Overflow behavior.

For integer multiplication, the arithmetic result must preserve the mathematically defined product to the extent permitted by the approved destination width and Numeric Operation Profile.

A conforming implementation must not silently truncate the product or substitute a narrower intermediate result.

When the destination representation cannot contain the required result, the applicable Numeric Operation Profile must define the behavior.

SV-038 does not independently authorize saturation, modular truncation or exception behavior.

## 16.26.7 Result-Width Ratios and Legal Combinations

SV-038 authorizes 2× and 4× result-width ratios.

These ratios describe the relationship between source and destination element widths. They do not automatically approve every possible source and destination format combination.

Every legal combination requires an explicit Numeric Operation Profile.

The following restrictions apply:

1. The destination element width must be greater than the source element width.
2. The destination width must follow an approved 2× or 4× ratio.
3. The source and destination formats must have explicit numeric authority.
4. The arithmetic evaluation width must be defined.
5. The result representation must be defined.
6. Overflow and exceptional behavior must be defined.
7. The destination capacity must be validated before execution.

A combination that satisfies the width ratio but lacks numeric approval remains unsupported.

Floating-point widening arithmetic is not automatically approved for every supported floating-point format. It requires explicit Numeric Operation Profile authority for the source interpretation, operation precision, intermediate behavior, destination representation, rounding and exceptions.

## 16.26.8 Architectural Destination Capacity

Every widening arithmetic instruction writes its result into one architectural vector register.

The architectural vector register width remains 512 bits.

For destination element width `Wdestination`, the destination capacity is:

`Cdestination = 512 / Wdestination`

For source element width `Wsource`, the physical source capacity is:

`Csource = 512 / Wsource`

For an operation with corresponding source elements and one destination element per logical lane, the effective operation capacity is the minimum capacity required by all participating operands and the destination:

`Coperation = min(Csource(0), Csource(1), ..., Cdestination)`

This formula applies to the initial one-element-per-logical-lane operation model.

The legal execution condition is:

`0 <= VLEN <= Coperation`

The shared architectural VLEN range remains:

`0 <= VLEN <= 64`

The operation must validate its effective capacity before evaluating operands or committing a destination.

A capacity violation must raise the applicable Vector Configuration Exception under SV-012.

No implicit second destination register is permitted.

## 16.26.9 Logical Lane Correspondence

Each widening arithmetic operation uses an explicitly defined logical lane domain.

For every active logical lane i:

- Source operand A contributes its element at logical index i.
- Source operand B, where applicable, contributes its element at logical index i.
- The destination receives the corresponding widened result at logical index i.

The wider destination element does not change the logical identity of the lane.

Physical element capacity may be lower in the destination register than in the source registers.

The operation must use the effective capacity established in §16.26.8.

An implementation must not create additional logical lanes, discard valid lanes or change operand correspondence based on physical segmentation.

## 16.26.10 Mask Semantics

Widening arithmetic must follow the explicit mask-selection semantics established by SV-010.

The applicable mask register must be selected explicitly by the instruction.

Mask bits correspond to logical lane indices, not physical element positions.

For logical lane i:

- Mask bit 1 enables execution.
- Mask bit 0 disables execution.

A masked-off lane must not:

- Perform an architecturally visible arithmetic operation.
- Modify its destination element.
- Generate an arithmetic exception attributable to an operation that was not executed.

Mask selection and polarity must not be inferred from physical execution organization.

## 16.26.11 VLEN and Tail Semantics

Widening arithmetic must follow the approved VLEN and tail semantics established by SV-011, SV-012 and SV-013.

Only logical lanes satisfying:

`0 <= i < VLEN`

may participate in execution.

The destination elements outside the active logical domain must remain undisturbed.

The destination elements corresponding to masked-off lanes must also remain undisturbed.

The operation must not implicitly zero, initialize, compact or overwrite inactive destination elements.

VLEN equal to zero must not cause an active element evaluation or destination element modification.

## 16.26.12 Source Snapshots and Register Aliasing

All source operands must be observed from the pre-instruction architectural state.

Register aliasing is permitted where the applicable vector architectural rules allow it.

When a source register aliases the destination register:

1. All required source values must be captured from the pre-instruction state.
2. Destination writes must not change source values still required by the operation.
3. Physical execution order must not expose partially committed results as source operands.
4. The final destination must reflect the complete architecturally defined operation.

The implementation must preserve the approved aliasing behavior independently of execution scheduling.

## 16.26.13 Destination Commitment and Atomicity

Widening arithmetic must use atomic architectural destination commitment.

The destination must not expose a partially completed arithmetic result.

Before commitment, the implementation must establish:

- Valid instruction semantics.
- Valid source and destination format combination.
- Valid effective operation capacity.
- Valid VLEN.
- Valid operand state.
- Completion of all required active-lane calculations.
- Absence of an exception that prevents successful commitment.

If an exception prevents successful completion, the destination must remain unchanged according to the applicable precise exception architecture.

Masked-off and inactive destination elements must preserve their prior architectural values.

Unrelated architectural state must remain unchanged, except for state explicitly required by the applicable exception architecture.

## 16.26.14 Exceptions and Numeric Behavior

All numeric behavior must be governed by the applicable approved Numeric Operation Profiles and the numeric architecture.

SV-038 does not independently establish:

- Integer overflow behavior.
- Saturation behavior.
- Modular arithmetic behavior.
- Floating-point rounding modes.
- Floating-point exception flags.
- NaN propagation.
- Infinity handling.
- Subnormal handling.
- Invalid operation behavior.

An implementation must not substitute one numeric behavior for another.

Configuration and capacity exceptions must follow SV-012.

Precise exception state and recovery behavior must follow SV-019.

Exception selection and architectural reporting must be deterministic.

## 16.26.15 Dependencies and Ordering

Widening arithmetic must follow the dependency and ordering rules established by SV-020.

The dependency model must account for:

- Every source vector register.
- The destination vector register.
- The selected mask register.
- Shared VLEN state.
- Applicable numeric configuration state.

RAW, WAR and WAW dependencies must be respected.

Changes to VLEN, mask state or other applicable architectural configuration must not be observed inconsistently by an instruction already executing.

Physical scheduling must preserve the instruction's architectural operand snapshot.

## 16.26.16 Concurrency and Determinism

Implementations may execute widening arithmetic:

- Sequentially.
- In parallel.
- Across multiple physical execution units.
- Through multiple physical segments.
- With pipelined execution.
- With variable internal latency.

These implementation choices must not change architectural results.

For identical architectural inputs, legal operation combinations and approved Numeric Operation Profiles, conforming implementations must produce equivalent architectural behavior.

The result must not depend on:

- Physical datapath width.
- Execution-unit count.
- Segment size.
- Pipeline depth.
- Lane scheduling order.
- Resource arbitration.
- Backpressure.
- Internal execution latency.

## 16.26.17 Widening Multiply-Accumulate Exclusion

Widening multiply-accumulate is explicitly excluded from SV-038.

SV-038 does not define:

- Extended-width accumulator registers.
- Accumulator register allocation.
- Accumulator initialization.
- Accumulator read or write semantics.
- Accumulator precision.
- Accumulator overflow behavior.
- Accumulator concurrency.
- Multi-register accumulator results.
- Accumulator atomicity.

These requirements must be addressed through a separate architectural decision.

The existing VMAC semantics established by SV-033 remain unchanged.

Widening multiply-accumulate must not inherit VMAC semantics without explicit architectural approval.

## 16.26.18 Extended-Width Result Exclusion

SV-038 limits every instruction result to one architectural vector destination register of 512 bits.

The following are outside its scope:

- Results spanning two 512-bit registers.
- Results spanning more than two registers.
- Architectural 1024-bit results.
- Architectural results wider than 1024 bits.
- Implicit destination register pairs.
- Implicit multi-register writeback.
- Extended-width accumulator results.

Any future architectural extension involving results wider than 512 bits requires an explicit decision defining register organization, operand mapping, destination identity, atomicity, dependencies, exceptions and verification.

SV-038 does not modify the architectural vector register width.

## 16.26.19 Mandatory Verification Requirements

Future implementation qualification must independently verify:

1. Widening addition.
2. Widening subtraction.
3. Widening multiplication.
4. Every approved 2× result-width combination.
5. Every approved 4× result-width combination.
6. Signed operand interpretation.
7. Unsigned operand interpretation.
8. Correct source extension.
9. Correct arithmetic evaluation width.
10. Correct destination representation.
11. Correct multiplication result preservation.
12. Correct effective capacity calculation.
13. VLEN equal to zero.
14. VLEN equal to one.
15. VLEN at maximum legal operation capacity.
16. VLEN above effective operation capacity.
17. Correct mask selection.
18. Correct masked-off element preservation.
19. Correct tail preservation.
20. Correct source-before-destination snapshot behavior.
21. Permitted source/destination aliasing.
22. Atomic destination commitment.
23. Precise exception behavior.
24. Deterministic exception reporting.
25. RAW, WAR and WAW dependency handling.
26. VLEN dependency handling.
27. Mask dependency handling.
28. Sequential execution.
29. Parallel execution.
30. Physical segmentation independence.
31. Backpressure independence.
32. Variable-latency determinism.
33. Independent Numeric Operation Profile reference-model agreement.
34. Correct rejection of unsupported source/destination format combinations.
35. Correct rejection of unauthorized multi-register results.
36. Confirmation that widening multiply-accumulate is not implicitly executed.

Verification must cover boundary values, signed and unsigned operands, maximum and minimum representable values, arithmetic overflow cases and every approved source/destination format combination.

Passing these requirements must be demonstrated through reproducible implementation evidence.

Architectural approval alone does not establish implementation correctness.

## 16.26.20 Architectural Dependencies

SV-038 depends on:

- SV-010 — Vector mask selection semantics.
- SV-011 — VLEN modification mechanism.
- SV-012 — VLEN overflow and capacity exceptions.
- SV-013 — Vector tail handling.
- SV-017 — Widening and narrowing conversion boundaries.
- SV-019 — Exception, recovery and partial-completion semantics.
- SV-020 — Dependency and ordering semantics.
- SV-033 — Existing vector arithmetic execution contract.
- SV-035 — Mixed-width operation capacity and logical lane semantics.

Numeric format combinations and numerical behavior remain subject to SV-008, SV-009 and the authoritative Numeric Operation Profiles.

SV-038 does not override any previously approved decision.

## 16.26.21 Architectural Decision

SV-038 establishes the initial mandatory widening vector arithmetic operation families:

- Widening addition.
- Widening subtraction.
- Widening multiplication.

It authorizes 2× and 4× result-width ratios, subject to explicit Numeric Operation Profile approval.

Every instruction produces its result within one architectural 512-bit vector destination register.

Widening multiply-accumulate and results wider than 512 bits remain outside this decision.

**SV-038 — Widening Vector Arithmetic Semantics — APPROVED.**

This approval establishes semantic approval only.

It does not authorize:

- Opcode allocation.
- Binary instruction encoding.
- RTL implementation.
- RTL qualification.
- Implementation verification completion.
- Physical implementation.
- Synthesis.
- Timing closure.
- Fabrication.

**Synthesis Authorization: NOT APPROVED.**

**300 MHz: NOT YET ACHIEVED.**

---

# 17. Scalar and Vector Execution Semantics

## 17.1 Architectural Independence

Scalar and vector instructions share the architectural execution environment but maintain distinct register classes and operand semantics.

The ISA must not treat a vector register as an enlarged scalar register.

Likewise, a scalar register must not be assumed to contain a complete vector operand.

## 17.2 Register Aliasing

The scalar and vector register namespaces are independent.

The same numerical register index in SRF and VRF does not identify the same architectural storage.

Within each register class, source/destination aliasing is allowed unless an individual instruction explicitly restricts it.

All source operands must be read according to the instruction's defined read semantics before the destination state is committed.

## 17.3 Dependency and Ordering

The ISA must define architectural dependencies independently of the physical pipeline implementation.

Required dependency categories include:

- Read-after-write.
- Write-after-read.
- Write-after-write.
- Scalar-to-vector dependencies.
- Vector-to-scalar dependencies.
- VLEN dependencies.
- Mask dependencies.
- Memory-to-vector dependencies.
- Vector-to-memory dependencies.

The implementation may use scoreboards, queues, scheduling structures, or other mechanisms, provided the architectural ordering contract is preserved.

## 17.4 Exceptions and Precise State

Scalar and vector instructions must participate in the architectural exception model.

The final ISA must define:

- Illegal instruction behavior.
- Invalid operand behavior.
- Arithmetic exceptions.
- Floating-point exceptions.
- Memory access faults.
- Alignment faults.
- Vector configuration faults.
- Exception priority.
- Architectural state at exception boundaries.
- Recovery and restart semantics.

The ISA must not assume that an exception can be safely ignored because an implementation uses multiple execution stages.

## 17.5 Implementation Independence

The architectural behavior of scalar and vector instructions must remain independent of:

- Pipeline depth.
- Execution unit count.
- Physical vector segmentation.
- Internal lane scheduling.
- Internal register banking.
- Clock frequency.
- Physical placement.
- Backpressure implementation.

An implementation may optimize execution, but it must preserve the ISA-defined results and state transitions.

## 17.6 SV-020 — Scalar/Vector Dependency and Ordering Closure

This section establishes the approved SV-020 architectural semantics for scalar/vector dependencies, operand preservation, ordering, and concurrent execution.

The architecture shall preserve deterministic architectural behavior independently of physical execution order, pipeline organization, execution-unit count, vector segmentation, register renaming, forwarding, or internal scheduling.

The architectural dependency model applies to the scalar register file (SRF), vector register file (VRF), mask register file (MRF), shared VLEN state, and explicitly defined scalar/vector interactions with memory.

### 17.6.1 Architectural Ordering Model

Instructions within one architecturally ordered instruction stream shall preserve the ordering requirements established by their program order and explicit architectural dependencies.

The following requirements apply:

1. An instruction shall observe the architecturally correct versions of all source operands.
2. A consumer shall not use an obsolete, incomplete, invalid, or uncommitted producer result when the applicable dependency requires producer completion.
3. Architectural destination updates shall preserve the required ordering between instructions that write the same architectural state.
4. Instructions that are independent under the architectural dependency model may execute concurrently.
5. Physical execution may occur out of order when all architectural dependencies and commitment requirements remain satisfied.
6. Speculative execution is permitted internally, provided that speculative results and side effects do not become architecturally visible before their required authorization and commitment conditions are satisfied.
7. The observable architectural behavior shall be equivalent to an execution that respects the defined dependency and commitment rules.

Program order does not require all instructions to execute physically in sequential order.

### 17.6.2 RAW, WAR, and WAW Dependencies

The architecture recognizes three fundamental register dependency classes.

**Read After Write (RAW)**

A consumer reads a value produced by an earlier instruction.

The consumer shall receive the value established by the architecturally preceding producer when that producer defines the consumer's source value.

A consumer shall not silently use an older value.

**Write After Read (WAR)**

A later instruction writes architectural state that an earlier instruction must read.

The later write shall not destroy or replace the earlier instruction's required source value before that source value has been correctly captured or otherwise preserved.

**Write After Write (WAW)**

Two instructions write the same architectural destination.

Their architecturally visible writes shall preserve the required program-order relationship.

A younger write shall not become the final architectural value before an older required write in a manner that violates architectural ordering.

The implementation may use forwarding, bypassing, register renaming, scoreboards, queues, or other mechanisms, provided that the correct architectural values and ordering are preserved.

### 17.6.3 Independent Architectural Register Namespaces

SRF, VRF, and MRF are independent architectural register namespaces.

The following identifiers refer to distinct architectural storage:

- `R5` in SRF.
- `V5` in VRF.
- `M5` in MRF.

Sharing a numerical index does not create a dependency.

A dependency exists only when an instruction explicitly reads or writes the corresponding architectural state.

An instruction that transfers, converts, reduces, or otherwise connects values between register classes shall identify its actual architectural sources and destinations in its instruction semantics.

An implementation shall not infer a dependency merely because registers from different architectural classes have the same numerical index.

### 17.6.4 Scalar-to-Vector and Vector-to-Scalar Dependencies

Scalar-to-vector and vector-to-scalar dependencies shall preserve the correct architectural operand values.

**Scalar-to-vector dependencies**

A vector instruction that consumes a scalar register shall observe the correct architecturally preceding scalar value.

This requirement applies when a scalar operand supplies:

- Arithmetic or numeric input.
- Address or base information.
- Index or stride information.
- A selector or control value.
- An instruction-defined vector operation parameter.

A vector consumer shall not use an obsolete scalar value when an earlier scalar instruction defines the required value.

**Vector-to-scalar dependencies**

A scalar instruction that consumes a vector-produced result shall observe that result only after the producer satisfies its applicable architectural completion and destination-commit requirements.

A vector reduction that produces a scalar destination shall not expose a partial reduction result as a completed scalar value.

If the producing vector instruction fails before successful completion, the scalar destination shall preserve its previous architectural value according to SV-019.

**Chained dependencies**

The architecture shall preserve complete dependency chains, including:

- Scalar → Vector → Scalar.
- Vector → Scalar → Vector.
- Scalar → Vector → Vector.
- Vector → Vector → Scalar.

Intermediate physical forwarding or buffering shall not change the final architectural result.

### 17.6.5 VLEN Dependencies and Ordering

VLEN is shared architectural vector configuration state and shall not be treated as an ordinary vector register.

Within one architecturally ordered instruction stream:

1. A vector instruction shall use the VLEN value architecturally applicable to that instruction.
2. A vector instruction following a successfully completed VSETVL shall observe the newly established VLEN value.
3. A vector instruction preceding VSETVL shall retain the VLEN interpretation applicable to its own architectural position.
4. A VSETVL operation shall not retroactively change the interpretation of an earlier vector instruction.
5. An invalid VSETVL shall preserve the previous VLEN value according to SV-011 and SV-012.
6. A vector instruction shall not observe a partially updated or transient VLEN value.
7. VLEN dependency handling shall remain correct under physical stalls, forwarding, buffering, and out-of-order execution.

This section does not establish independent per-context VLEN state.

Coordination between multiple execution contexts that share the architectural VLEN state remains subject to the Parallel and Concurrent Execution Architecture Specification.

### 17.6.6 Mask Register Dependencies

Instructions that consume or modify M0–M7 shall observe the correct architectural mask values.

The following requirements apply:

1. A mask consumer shall observe the correct preceding architectural mask write.
2. A later mask write shall not destroy a mask value still required by an earlier instruction.
3. Multiple writes to the same mask register shall preserve their architectural ordering.
4. Instructions that preserve masked-off destination elements shall use the correct prior destination state.
5. The mask selection and participation state required by an executing instruction shall remain semantically stable throughout that instruction's execution.
6. Mask-disabled lanes and tail lanes shall retain the suppression behavior established by SV-013 and the recovery behavior established by SV-019.

The implementation may track mask dependencies at register, bit, or other internal granularity only if the resulting behavior preserves the complete architectural mask semantics.

### 17.6.7 Vector Destination Dependencies and Partial Updates

Vector and mask destination dependencies shall preserve all architectural elements required by the applicable instruction semantics.

The following requirements apply:

1. A partial destination update shall preserve every destination element or bit that the instruction semantics require to remain unchanged.
2. Masked-off vector destination elements shall preserve the behavior approved by the applicable vector instruction semantics.
3. A later write to the same architectural destination shall preserve the required WAW ordering.
4. A later write shall not destroy destination state that an earlier instruction must preserve under its WAR or read-modify-write requirements.
5. Instructions requiring atomic architectural destination commit shall not expose partially committed destination state.
6. Source/destination aliasing shall preserve the instruction's required pre-instruction source values.

The conservative architectural dependency granularity is the complete architectural destination register.

An implementation may use finer-grained tracking by lane, element, bit, or subfield only when it demonstrates that all architectural dependency, preservation, and commitment requirements remain satisfied.

Internal partial execution shall not be interpreted as authorization for partial architectural writeback.

### 17.6.8 Memory-to-Vector and Vector-to-Memory Data Dependencies

This subsection defines data dependencies between memory operations and vector instructions.

It does not establish the global memory ordering or consistency model.

**Memory-to-vector dependencies**

A vector load produces a destination value for subsequent consumers.

A consumer shall receive the correct loaded value only after the load satisfies its applicable completion and destination-commit requirements.

A vector consumer shall not use incomplete load data as an architecturally valid result.

Vector load destination commitment shall preserve SV-018 and SV-019.

**Vector-to-memory dependencies**

A vector store shall use the correct source data and address operands associated with its architectural position.

A later instruction shall not overwrite a source operand before the store has correctly captured or preserved the value required by the store operation.

The source values required for a store shall remain stable logically even when physical memory requests are delayed, segmented, retried, or subject to backpressure.

Partial store completion and recovery shall preserve the requirements of SV-018 and SV-019.

Global memory ordering, inter-agent visibility, coherence, fences, barriers, and synchronization remain outside the scope of SV-020.

### 17.6.9 Dependencies Between Vector Instructions

Vector instructions may execute concurrently when their architectural sources, destinations, and configuration state do not create a dependency that changes the required architectural result.

The following requirements apply:

1. RAW dependencies shall deliver the correct producer value to the consumer.
2. WAR dependencies shall preserve source values required by earlier instructions.
3. WAW dependencies shall preserve architectural destination write ordering.
4. Instructions sharing VLEN shall observe the correct configuration ordering.
5. Instructions sharing MRF shall preserve mask dependency ordering.
6. Instructions sharing VRF destinations shall preserve destination and source dependencies.
7. A vector instruction shall not observe an architecturally inconsistent combination of source, destination, mask, or VLEN state.
8. Physical lane scheduling and vector segmentation shall not change the architectural dependency result.

Independent vector instructions may execute in parallel, including through separate execution units or independently scheduled physical segments.

### 17.6.10 Architectural Commitment and Exceptions

Architectural commitment shall preserve the dependency and ordering requirements established by this section.

The following requirements apply:

1. Destination commitment shall not violate the required architectural ordering between dependent instructions.
2. Younger instructions shall not commit architectural state in a manner that violates the precise exception boundary.
3. A faulting instruction shall follow the applicable precise exception and destination preservation requirements.
4. Scalar and vector destinations shall preserve the applicable atomic commitment rules established by their instruction semantics and SV-019.
5. Confirmed partial memory writes shall preserve the specific treatment established by SV-018 and SV-019.
6. A consumer shall not use discarded, invalid, or uncommitted speculative results as architecturally valid producer values.
7. Physical execution completion alone shall not establish architectural commitment.
8. Exception state and recovery shall preserve the applicable instruction identity and dependency state.

General exception cause encoding, cross-class priority, interrupt handling, and system exception return behavior remain subject to the corresponding system decision registers.

### 17.6.11 Implementation Concurrency and Permitted Mechanisms

The ISA permits implementations to use:

- Out-of-order internal execution.
- Physical register renaming.
- Forwarding and bypass networks.
- Scoreboards.
- Reservation stations.
- Instruction queues.
- Dependency tables.
- Independent scalar and vector execution units.
- Segmented vector execution.
- Concurrent lane execution.
- Internal result buffering.
- Backpressure and stalls.
- Physical scheduling of independent operations.

These mechanisms are implementation choices.

No mechanism may change:

- Architectural source values.
- Architectural destination values.
- Required dependency ordering.
- Required destination preservation.
- VLEN or mask interpretation.
- Architectural commitment.
- Exception behavior.
- Externally observable effects.

An implementation shall preserve the same architectural result for equivalent instruction streams and initial architectural state.

### 17.6.12 Scope Boundaries and Related Decisions

SV-020 establishes scalar/vector register dependency and ordering semantics.

It does not independently close the following decisions:

- TM-013: vector memory fault and partial completion semantics.
- TM-014: canonical memory transaction contract.
- TM-015: architectural memory ordering model.
- TM-016: fence and barrier semantics.
- TM-017: atomic memory operation requirements.
- TM-008: tensor operation dependency model.
- TM-009: maximum outstanding tensor operations.
- TM-010 and TM-020: tensor completion, visibility, and result commitment.
- DC-009: DMA synchronization with vector and tensor operations.
- DC-015: dependency representation and lifetime.
- DC-017 and DC-018: exception cause, priority, and system-level precise exception semantics.
- DC-020 and DC-021: interrupt and exception return semantics.
- DC-022: recovery, retry, and cancellation rules.
- Cross-context coordination of shared architectural state.

This section does not establish a global memory consistency model or global visibility guarantees.

No opcode, function code, instruction bit layout, or register field position is established by SV-020.

Approval of SV-020 does not authorize RTL implementation, synthesis, or physical design.

**Synthesis authorization:** NOT APPROVED.

### 17.6.13 Verification Requirements

Before implementation compliance can be claimed, verification shall demonstrate at least the following 32 cases:

1. RAW dependency between two scalar instructions.
2. WAR dependency between scalar instructions.
3. WAW dependency between scalar instructions.
4. RAW dependency from scalar to vector instruction.
5. RAW dependency from vector to scalar instruction.
6. Chained scalar-to-vector-to-scalar dependency.
7. Chained vector-to-scalar-to-vector dependency.
8. Source/destination aliasing within SRF.
9. Source/destination aliasing within VRF.
10. Equal numerical register indices across SRF, VRF, and MRF without an artificial dependency.
11. VSETVL followed by a vector instruction.
12. Vector instruction followed by VSETVL.
13. Invalid VSETVL with preservation of the previous VLEN value.
14. RAW dependency involving MRF.
15. WAR dependency involving MRF.
16. WAW dependency involving MRF.
17. Partial vector destination writes to the same architectural destination.
18. Preservation of masked-off destination lanes.
19. Dependency between a vector load and a vector consumer.
20. Dependency between a vector load and a scalar reduction consumer.
21. Dependency between a vector instruction and a vector store.
22. Preservation of vector store source operands against later writes.
23. Concurrent execution of independent vector instructions.
24. Dependent vector instructions under segmented execution.
25. RAW, WAR, and WAW behavior under forwarding.
26. Dependency correctness with physical register renaming.
27. Dependency correctness under backpressure and variable latency.
28. Producer exception and prevention of invalid consumer commitment.
29. Exception in an older instruction with younger speculative instructions.
30. Identical architectural results with different numbers of physical execution units.
31. Identical architectural results with different physical segmentations of the 512-bit vector state.
32. Combined verification of SRF, VRF, MRF, VLEN, and memory data dependencies.

Verification shall inspect architectural source values, destination values, commitment ordering, preserved state, exception boundaries, and externally observable effects.

Verification shall not rely solely on internal scoreboard states, pipeline control signals, forwarding indications, or physical completion flags.

### 17.6.14 Architectural Invariants

Every conforming implementation shall preserve these invariants:

1. A consumer receives the correct architecturally required producer value.
2. An earlier source value cannot be destroyed by a later write before it is correctly captured or preserved.
3. Writes to the same architectural destination preserve the required ordering.
4. Equal numerical indices in independent register namespaces do not create dependencies.
5. Scalar/vector conversions and transfers preserve their explicitly defined source and destination relationships.
6. VLEN changes affect only instructions to which the new configuration architecturally applies.
7. Mask dependencies preserve the required participation and destination semantics.
8. Partial destination updates preserve all architecturally protected elements and bits.
9. Memory-to-vector and vector-to-memory data dependencies preserve the correct logical operands and results.
10. Speculative or uncommitted values do not become architecturally valid consumer inputs prematurely.
11. Exception handling preserves precise architectural state.
12. Physical concurrency does not change architectural results.
13. Physical vector segmentation does not change architectural results.
14. Backpressure and variable latency do not change architectural dependency semantics.
15. The complete 512-bit architectural vector state remains preserved across all dependency and ordering mechanisms.

### 17.6.15 SV-020 Approval and Implementation Restrictions

SV-020 is approved as an architectural semantic decision.

Its approval establishes the scalar/vector dependency and ordering contract defined in this section.

It does not imply:

- Completion of all scalar or vector instruction decisions.
- Closure of global memory ordering.
- Closure of tensor or DMA dependency semantics.
- Closure of cross-context synchronization.
- Assignment of opcodes or binary encodings.
- RTL implementation.
- RTL qualification.
- Synthesis authorization.
- Timing, area, or power qualification.

SV-020 approval establishes semantic approval only. Implementation compliance and verification remain separate qualification activities.

---

# 18. Scalar and Vector Instruction Decision Register

The following decisions must be closed before the scalar and vector instruction sets can be considered semantically complete.

| ID | Decision | Current status |
|---|---|---|
| SV-001 | Final required scalar arithmetic operations | PENDING |
| SV-002 | Scalar DIV and REM semantics | PENDING |
| SV-003 | Scalar comparison result representation | PENDING |
| SV-004 | Scalar shift boundary behavior | PENDING |
| SV-005 | Scalar immediate construction rules | PENDING |
| SV-006 | Extended scalar multiplication result | PENDING |
| SV-007 | Final vector arithmetic operation inventory | APPROVED |
| SV-008 | Supported numeric formats per vector operation | PENDING |
| SV-009 | Vector floating-point operation profiles | PENDING |
| SV-010 | Vector mask selection semantics | APPROVED |
| SV-011 | VLEN modification mechanism | APPROVED |
| SV-012 | VLEN overflow/capacity exception behavior | APPROVED |
| SV-013 | Vector tail handling | APPROVED |
| SV-014 | Vector comparison and mask-result semantics | APPROVED |
| SV-015 | Vector permutation operation requirements | APPROVED |
| SV-016 | Vector reduction ordering and precision | APPROVED |
| SV-017 | Vector widening and narrowing conversion semantics | APPROVED |
| SV-018 | Vector memory operation semantics | APPROVED |
| SV-019 | Vector exception, recovery, and partial-completion semantics | APPROVED |
| SV-020 | Scalar/vector dependency and ordering closure | APPROVED |
| SV-021 | Vector selection instruction semantics and selector mechanisms | APPROVED |
| SV-022 | Vector activation function inventory and numerical semantics | APPROVED |
| SV-023 | Architectural mask manipulation instruction semantics | APPROVED |
| SV-024 | VSHUFFLE semantic closure | APPROVED |
| SV-025 | Vector logical and bitwise operation semantics: VAND, VOR, VXOR and VNOT | APPROVED |
| SV-026 | Vector shift operation semantics: VSHL, VSHR and VSAR | APPROVED |
| SV-027 | Vector rotate operation semantics: VROL and VROR | APPROVED |
| SV-028 | VPERM indexed vector permutation semantics using unsigned 8-bit indices | APPROVED |
| SV-029 | VGATHER global indexed multi-register gather semantics | APPROVED |
| SV-030 | VSLIDEUP and VSLIDEDOWN semantic closure: displacement interpretation, element mapping, predication, selective reads, no-op conditions, dependencies, snapshots, atomicity, concurrency, determinism, and exception behavior | APPROVED |
| SV-031 | VCOMPRESS and VEXPAND semantic closure: selection mask interpretation, ordered compaction and expansion, cardinality, VLEN and tail interaction, selective operand reads, dependencies, aliasing, snapshots, atomic commitment, concurrency, determinism, and exception behavior | APPROVED |
| SV-032 | Initial mandatory vector arithmetic operation inventory: VADD, VSUB, VMUL and VMAC; deferred candidates at initial approval: VDIV, VMIN, VMAX, VNEG, VABS and VFMA; VDIV subsequently promoted to mandatory by SV-036; VNEG and VABS subsequently promoted to mandatory by SV-037 | APPROVED |
| SV-033 | Vector arithmetic execution semantics for VADD, VSUB, VMUL and VMAC, including logical element correspondence, VLEN, predication, tail preservation, coherent operand snapshots, aliasing, VMAC accumulator semantics, atomic destination commitment, dependencies, exceptions, concurrency and determinism | APPROVED |
| SV-034 | Vector minimum and maximum operation semantics for VMIN and VMAX, including integer signed and unsigned comparison, floating-point numeric authority, logical element correspondence, VLEN, explicit predication, tail preservation, operand snapshots, aliasing, atomic destination commitment, dependencies, exceptions, concurrency and determinism | APPROVED |
| SV-035 | Mixed-width vector operation semantics, including VLEN interpretation, effective operation capacity, logical lane domains, mixed-width operand correspondence, physical lane separation, mask and tail interaction, configuration validation, operand snapshots, destination commitment, dependencies, concurrency, determinism and mandatory verification | APPROVED |
| SV-036 | Vector division operation semantics for mandatory element-wise VDIV, including operand correspondence, numeric-profile authority, VLEN, masks, tails, aliasing, dependencies, exception determinism, atomic destination commitment, concurrency and verification | APPROVED |
| SV-037 | Vector unary arithmetic semantics for mandatory VNEG and VABS, including integer and floating-point numeric-profile authority, VLEN, masks, tails, operand snapshots, aliasing, dependencies, exceptions, atomic destination commitment, concurrency, determinism and verification | APPROVED |
| SV-038 | Widening vector arithmetic semantics for mandatory widening addition, subtraction and multiplication, with approved 2× and 4× result-width ratios, one 512-bit destination register, numeric-profile authority, effective capacity, VLEN, masks, tails, operand snapshots, aliasing, atomic commitment, exceptions, dependencies, concurrency and verification; widening MAC and multi-register results excluded | APPROVED |

No decision in this register is silently approved by inclusion in this document.

---

# 19. Implementation and Verification Restrictions

## 19.1 No Opcode Allocation

This part defines semantic operation classes only.

It does not allocate:

- Opcode values.
- Function codes.
- Register field positions.
- Immediate field positions.
- Instruction bit patterns.

Those decisions remain subject to the encoding architecture and its closure process.

## 19.2 No Automatic RTL Authorization

The presence of an instruction in the proposed inventory does not authorize its implementation.

RTL implementation requires:

- Approved instruction semantics.
- Approved numeric behavior.
- Defined register and operand interfaces.
- Defined exception behavior.
- Defined verification criteria.
- Compliance with the document governance hierarchy.

## 19.3 Required Verification Categories

The scalar and vector instruction sets must eventually be verified through:

- Directed instruction tests.
- Boundary-value tests.
- Register aliasing tests.
- Overflow and underflow tests.
- Mask preservation tests.
- VLEN boundary tests.
- Numeric format tests.
- Exception tests.
- Dependency and ordering tests.
- Differential reference-model tests.
- Randomized instruction sequences.
- Full-width 512-bit datapath tests.

Verification must establish architectural behavior, not merely instruction acceptance or completion signals.

## 19.4 512-Bit Architectural Compliance

A vector implementation is not considered architecturally compliant merely because it exposes a 512-bit interface.

Verification must establish that the full 512-bit value is preserved and processed correctly across the complete architectural path.

This includes:

1. VRF read.
2. Operand delivery.
3. Execution.
4. Mask and tail handling.
5. Result generation.
6. VRF writeback.
7. Memory interaction where applicable.

A partial datapath or lane-limited implementation must not be represented as full 512-bit compliance.

---

# 20. Part 3 Status

**Part:** 3 of 6  
**Subject:** Scalar and Vector Instruction Set  
**Document version:** 0.19.0  
**Status:** PROPOSED — SEMANTIC INVENTORY DEFINED; OPERATIONAL DECISIONS PENDING

This part establishes the proposed scalar and vector instruction architecture without assigning binary encodings or claiming implementation readiness.

The final approved instruction inventory and semantic contracts remain subject to architectural review and closure of the decision registers.

**Synthesis authorization:** NOT APPROVED  
**300 MHz target:** NOT YET ACHIEVED

---


# N200 ISA v3.0.0 Specification

## Part 4 — Tensor and Memory Instruction Set

**Document:** `Docs/architecture/N200_ISA_V3_SPECIFICATION.md`  
**Version:** 0.2.0  
**ISA Version:** 3.0.0  
**Status:** PROPOSED — ARCHITECTURAL BASELINE; ENCODING AND SEMANTIC CLOSURE PENDING

---

# 21. Tensor Instruction Set Architecture

## 21.1 Purpose

The Tensor Instruction Set defines the architectural instructions used to initiate, configure, execute, monitor, and complete tensor operations.

The tensor instruction architecture must support computational workloads that include:

- Matrix multiplication.
- Matrix accumulation.
- Multiply-accumulate operations.
- Tiled matrix operations.
- Tensor transformations.
- Multi-operation tensor workloads.
- Concurrent tensor execution.
- Tensor operations integrated with vector, memory, and DMA subsystems.

The ISA must provide explicit semantics for tensor operation configuration, execution, dependencies, completion, and result visibility.

The tensor instruction set must not be defined merely as a collection of matrix arithmetic mnemonics. It must describe the complete architectural lifecycle of a tensor operation.

## 21.2 Tensor Architectural Register Model

The current master architecture identifies a candidate tensor register model:

| Property | Baseline |
|---|---|
| Register count | 32 |
| Register width | 64 bits |
| Register identifiers | TR0–TR31 |
| Approval status | Candidate |
| Reset value | Undefined |

This register model is not yet normatively approved.

The final architecture must define:

- Whether tensor registers hold descriptors, configuration, addresses, dimensions, identifiers, or scalar parameters.
- Whether tensor registers are directly accessible by scalar instructions.
- Whether tensor register state is context-specific.
- Whether tensor configuration is committed atomically.
- Whether register contents may change while an operation is active.
- Whether tensor operations use explicit or implicit configuration state.

The ISA must not assume that a 64-bit tensor register is sufficient to hold an entire tensor descriptor.

Large descriptors may be constructed through multiple registers, memory-resident structures, or another explicitly specified mechanism.

## 21.3 Tensor Operation Model

A tensor operation is an architecturally identifiable computational task.

Each operation must define:

1. Operation identity.
2. Operation type.
3. Input operand references.
4. Input dimensions.
5. Input element formats.
6. Output dimensions.
7. Output element format.
8. Accumulator format.
9. Computation semantics.
10. Memory access requirements.
11. Dependencies.
12. Completion conditions.
13. Exception conditions.
14. Result visibility.
15. Cancellation and recovery behavior.

The architectural model must distinguish between an operation being accepted, dispatched, executing, completed, failed, or cancelled.

An instruction that submits a tensor operation must not be interpreted as proof that the operation has completed.

## 21.4 Tensor Operation Instruction Classes

The following operation classes form the proposed tensor instruction inventory.

| Instruction class | Description | Status |
|---|---|---|
| TCFG | Configure tensor operation | Required capability |
| TLOAD | Load tensor operands or references | Required capability |
| TMMA | Matrix multiply-accumulate | Required capability |
| TMUL | Matrix multiplication | Required capability |
| TACC | Tensor accumulation | Required capability |
| TTRANS | Tensor transformation | Candidate |
| TREDUCE | Tensor reduction | Candidate |
| TSUBMIT | Submit configured tensor operation | Required capability |
| TWAIT | Wait for tensor operation completion | Required capability |
| TQUERY | Query operation status | Candidate |
| TCANCEL | Cancel an eligible operation | Candidate |
| TREAD | Read tensor operation result or status | Required capability |

These names identify semantic operation classes only. They do not allocate opcodes or prescribe instruction encodings.

The final ISA may combine or split these classes where a complete and unambiguous architectural contract is preserved.

## 21.5 Matrix Multiply-Accumulate Semantics

TMMA is a required architectural capability.

The operation must define:

- Matrix A dimensions.
- Matrix B dimensions.
- Output dimensions.
- A and B element formats.
- Product precision.
- Accumulator precision.
- Output representation.
- Accumulation initialization.
- Accumulation update behavior.
- Rounding behavior.
- Overflow behavior.
- Exception behavior.

The operation must explicitly identify whether the result is:

- A new output matrix.
- An update to an existing accumulator.
- An extended intermediate result.
- A separately addressable result object.

The ISA must not infer accumulation precision from the width of the tensor register file or the physical processing elements.

Numeric behavior must reference the approved numeric architecture profiles.

## 21.6 Tensor Numeric Format Support

The numeric evaluation set includes:

- INT8.
- INT16.
- FP8 E4M3FN.
- FP8 E5M2.
- FP16.
- BF16.
- FP32.

The inclusion of these formats does not automatically establish that every tensor operation supports all of them.

For each approved tensor operation and format combination, the architecture must define:

1. Operand representation.
2. Input precision.
3. Product precision.
4. Accumulator precision.
5. Output representation.
6. Rounding.
7. Overflow.
8. Underflow.
9. Saturation, where applicable.
10. Exceptional values.
11. Conversion semantics.

The final ISA must use explicit format identifiers or another unambiguous architectural mechanism.

## 21.7 Tensor Accumulation and Writeback

Tensor accumulation must have deterministic architectural semantics.

The final specification must define:

- Accumulator initialization.
- Accumulator ownership.
- Accumulator width.
- Accumulation ordering.
- Intermediate precision.
- Final conversion.
- Writeback destination.
- Atomicity requirements.
- Visibility to dependent operations.
- Exception and recovery behavior.

Physical accumulation may use systolic processing elements or another execution structure.

However, the ISA must remain independent of the physical implementation.

A physical processing element's accumulator width does not automatically define the architectural accumulation width.

## 21.8 Tensor Operation Dependencies

The tensor architecture must support explicit operation dependencies.

Required dependency categories include:

- Input producer to tensor consumer.
- Tensor producer to tensor consumer.
- Tensor operation to memory operation.
- Memory operation to tensor operation.
- Tensor operation to vector consumer.
- Vector producer to tensor consumer.
- Multiple operations targeting shared output state.

The final architecture must define how dependencies are represented and enforced.

A dependent operation must not consume incomplete or uncommitted results.

## 21.9 Tensor Concurrency and Backpressure

The tensor instruction architecture must support a defined model for multiple outstanding operations.

The final specification must resolve:

- Maximum outstanding operation count.
- Operation identifier allocation.
- Identifier reuse rules.
- Queue-full behavior.
- Submission backpressure.
- Completion ordering.
- Independent operation progress.
- Dependency blocking.
- Error propagation.
- Cancellation eligibility.
- Resource exhaustion behavior.

The implementation may use internal queues and schedulers.

The architectural contract must not depend on a specific queue depth or scheduler implementation unless that limit is explicitly part of the ISA.

## 21.10 Tensor Completion and Result Visibility

Tensor completion must be architecturally observable.

The final ISA must distinguish:

- Operation accepted.
- Operation started.
- Operation completed successfully.
- Operation completed with an exception.
- Operation cancelled.
- Operation rejected.

A successful completion must establish that all architecturally required output effects are visible according to the defined memory and register ordering rules.

An operation completion notification must not be emitted merely because the execution controller accepted a command.

## 21.11 Tensor Cancellation and Recovery

Cancellation is a candidate capability.

If implemented, the ISA must define:

- Which operation states permit cancellation.
- Whether cancellation is immediate or deferred.
- Whether partial results are discarded.
- Whether partial memory writes are possible.
- How dependent operations are handled.
- How completion status is reported.
- Whether operation identifiers remain valid after cancellation.

Recovery semantics must ensure that the architectural state remains well-defined after an operation fails or is cancelled.

---

# 22. Memory Instruction Set Architecture

## 22.1 Purpose

The Memory Instruction Set defines the architectural instructions used to access the N200 memory hierarchy.

The memory ISA must provide a coherent contract for:

- Scalar memory access.
- Vector memory access.
- Tensor operand access.
- DMA-related memory operations.
- Memory ordering.
- Synchronization with outstanding transactions.
- Memory faults and protection.

The memory ISA must be independent of a particular SRAM bank width, physical bus width, or memory-controller pipeline.

## 22.2 Memory Architectural Model

The memory architecture may contain multiple physical levels and interfaces.

The ISA defines the architectural memory access behavior, not the physical organization.

The memory implementation must eventually provide a canonical transaction model that preserves:

- Address.
- Transfer size.
- Read or write operation.
- Data representation.
- Byte enables.
- Transaction identity where required.
- Ordering attributes.
- Completion status.
- Error status.

The ISA must not assume that a single architectural memory operation corresponds to one physical bus transaction.

A wide architectural access may be segmented internally if the architectural result and ordering guarantees are preserved.

## 22.3 Scalar Load and Store Instructions

The proposed scalar memory instruction inventory is:

| Instruction | Description | Status |
|---|---|---|
| LB | Load signed byte | Required |
| LBU | Load unsigned byte | Required |
| LH | Load signed halfword | Required |
| LHU | Load unsigned halfword | Required |
| LW | Load 32-bit word | Required |
| SB | Store byte | Required |
| SH | Store halfword | Required |
| SW | Store 32-bit word | Required |

The final ISA must define:

- Address calculation.
- Alignment requirements.
- Sign extension.
- Zero extension.
- Store byte-enable behavior.
- Fault behavior.
- Memory ordering.
- Access permissions.

Additional load/store widths are subject to architectural review.

## 22.4 Vector Memory Instructions

The vector memory instruction classes are introduced in Part 3 and are governed by this memory architecture.

The required architectural capabilities include:

- Vector load.
- Vector store.
- Masked vector load.
- Masked vector store.

Candidate capabilities include:

- Strided vector load and store.
- Indexed vector load and store.
- Gather and scatter memory operations.

Every approved operation must define:

1. Base address.
2. Element size.
3. Element count.
4. Stride or index representation.
5. Address generation semantics.
6. Alignment requirements.
7. Mask behavior.
8. Tail behavior.
9. Fault behavior.
10. Partial completion behavior.
11. Memory ordering.
12. Destination or source visibility.

Vector memory operations must preserve the full architectural vector width and all applicable lane semantics.

## 22.5 Tensor Memory Interaction

Tensor operations may access operands and results through the memory architecture.

The ISA must define how tensor operations reference:

- Input matrices.
- Output matrices.
- Accumulator storage.
- Tensor tiles.
- Strides.
- Dimensions.
- Element formats.
- Layout metadata.

The tensor instruction architecture must not assume that all tensor operands reside in local registers.

Memory-resident tensor operands must use the canonical memory transaction model.

The detailed physical memory layout and bank organization remain the responsibility of the memory architecture specification.

## 22.6 Memory Ordering Model

The ISA must define the ordering relationship between architectural memory operations.

The final memory model must resolve:

- Ordering between scalar loads and stores.
- Ordering between vector loads and stores.
- Ordering between tensor memory accesses.
- Ordering between DMA and processor accesses.
- Ordering between different address regions.
- Visibility of completed writes.
- Synchronization requirements.
- Fences and barriers.

The architecture must explicitly define whether its default memory model is:

- Strongly ordered.
- Weakly ordered.
- Release/acquire based.
- Another formally specified model.

No default memory ordering is approved by this proposal.

## 22.7 Memory Synchronization Instructions

The proposed synchronization instruction classes include:

| Instruction class | Description | Status |
|---|---|---|
| FENCE | Order prior and subsequent memory operations | Required capability |
| MFENCE | Memory completion or visibility barrier | Candidate |
| FENCE.T | Tensor-memory synchronization | Candidate |
| FENCE.D | DMA-memory synchronization | Candidate |
| PREFETCH | Request data prefetch | Candidate |

The final ISA must define which operations are ordered, which transactions must complete, and what visibility guarantees are provided.

A fence must not be treated as a universal completion mechanism unless its architectural contract explicitly requires that behavior.

## 22.8 Atomic Memory Operations

Atomic operations are a candidate architectural capability.

Potential operation classes include:

- Atomic swap.
- Atomic addition.
- Atomic bitwise operations.
- Compare-and-swap.
- Load-reserved/store-conditional.

Before approval, the architecture must resolve:

- Supported widths.
- Alignment.
- Atomicity domain.
- Memory region restrictions.
- Failure reporting.
- Ordering attributes.
- Interaction with DMA and tensor operations.
- Concurrency guarantees.

No atomic operation is approved merely by appearing in this list.

## 22.9 Memory Faults and Protection

Memory instructions must participate in a defined architectural fault model.

The final ISA must define:

- Unmapped address behavior.
- Permission violations.
- Read and write protection.
- Alignment faults.
- Access-width violations.
- Transaction errors.
- Partial transfer faults.
- Fault reporting.
- Architectural state at the fault boundary.
- Recovery and restart semantics.

Memory protection and address translation mechanisms must be defined by the applicable system and memory specifications.

The ISA must expose their architectural effects without prescribing an unapproved implementation.

---

# 23. Tensor and Memory Instruction Interaction

## 23.1 Shared Architectural Contract

Tensor and memory instructions must share a coherent transaction and dependency model.

The architecture must define how a tensor operation requests memory data, how memory operations deliver the data, and how tensor results become visible.

The tensor ISA must not invent a separate incompatible memory transaction protocol.

## 23.2 Operand Availability

A tensor operation may be submitted only when its required configuration and operand references are architecturally valid.

Operand availability must be established by the applicable memory, DMA, and synchronization mechanisms.

The ISA must distinguish between:

- Operand reference validity.
- Operand transfer initiation.
- Operand transfer completion.
- Operand availability to the execution engine.

These are separate architectural events.

## 23.3 Result Visibility

Tensor results written to memory must obey the defined memory ordering and completion rules.

The architecture must define when:

- Tensor output data is committed.
- Dependent memory operations may read it.
- Vector operations may consume it.
- Completion status becomes visible.
- Errors are reported.

A tensor operation must not be reported as successfully completed while its architecturally required output remains unavailable.

## 23.4 Transaction Identity

The final architecture must define whether tensor and memory operations share a global transaction identifier namespace or use separate identifiers with explicit correlation.

Identifier allocation, lifetime, reuse, and completion association must be deterministic.

The ISA must not assume that a physical memory transaction identifier is equivalent to a tensor operation identifier.

---

# 24. Tensor and Memory Instruction Decision Register

The following decisions remain open.

| ID | Decision | Current status |
|---|---|---|
| TM-001 | Final tensor register semantics | PENDING |
| TM-002 | Tensor descriptor representation | PENDING |
| TM-003 | Tensor operation identifier model | PENDING |
| TM-004 | Final tensor instruction inventory | PENDING |
| TM-005 | TMMA operand and output semantics | PENDING |
| TM-006 | Tensor accumulator architecture | PENDING |
| TM-007 | Tensor numeric profile mapping | PENDING |
| TM-008 | Tensor operation dependency model | PENDING |
| TM-009 | Maximum outstanding tensor operations | PENDING |
| TM-010 | Tensor completion and visibility semantics | PENDING |
| TM-011 | Tensor cancellation and recovery | PENDING |
| TM-012 | Scalar load/store alignment semantics | PENDING |
| TM-013 | Vector memory fault and partial completion semantics | PENDING |
| TM-014 | Canonical memory transaction contract | PENDING |
| TM-015 | Architectural memory ordering model | PENDING |
| TM-016 | Fence and barrier semantics | PENDING |
| TM-017 | Atomic memory operation requirements | PENDING |
| TM-018 | Memory protection and fault reporting | PENDING |
| TM-019 | Tensor-memory transaction correlation | PENDING |
| TM-020 | Tensor result commit and visibility rules | PENDING |

No decision in this register is implicitly approved.

---

# 25. Implementation and Verification Restrictions

## 25.1 No Opcode Allocation

This part defines semantic operation classes only.

It does not assign:

- Opcode values.
- Function codes.
- Register field positions.
- Immediate field positions.
- Binary instruction encodings.

Encoding decisions remain governed by the instruction encoding architecture.

## 25.2 No Assumption of Existing Functional Engines

The presence of tensor or memory instructions in this specification does not establish that existing RTL implements them.

In particular:

- A tensor command interface does not prove tensor computation.
- A DMA request signal does not prove data movement.
- A memory controller interface does not prove functional memory access.
- A completion flag does not prove successful data writeback.
- A 512-bit port does not prove full-width architectural execution.

Implementation qualification requires independent functional evidence.

## 25.3 Required Tensor Verification

Tensor instruction verification must include:

- Matrix multiplication with nontrivial operands.
- Multiple matrix dimensions.
- Multiple tile boundaries.
- Non-square matrices.
- Multiple supported numeric formats.
- Accumulator initialization.
- Accumulator overflow and rounding.
- Output writeback.
- Operation dependencies.
- Multiple outstanding operations.
- Backpressure.
- Completion ordering.
- Error and recovery behavior.
- Differential comparison against an independent reference model.

Identity-only matrix tests are insufficient to establish general matrix multiplication correctness.

## 25.4 Required Memory Verification

Memory instruction verification must include:

- Scalar load and store.
- Vector load and store.
- Byte enables.
- Alignment boundaries.
- Full-width vector transfers.
- Strided and indexed access where approved.
- Masked transfers.
- Memory ordering.
- Fence behavior.
- Transaction errors.
- Protection faults.
- Partial completion.
- Tensor-memory interaction.

A request acceptance signal alone is insufficient evidence of a successful memory operation.

## 25.5 Required End-to-End Verification

The final verification architecture must demonstrate an end-to-end path:

1. ISA instruction decode.
2. Architectural operand resolution.
3. Memory transaction initiation.
4. Data delivery.
5. Tensor or vector execution.
6. Result generation.
7. Result writeback.
8. Completion reporting.
9. Visibility to dependent operations.

Each stage must be independently observable or verifiable.

---

# 26. Part 4 Status

**Subject:** Tensor and Memory Instruction Set  
**Document version:** 0.19.0  
**Status:** PROPOSED — ARCHITECTURAL INVENTORY DEFINED; SEMANTIC AND TRANSACTION CLOSURE PENDING

This part establishes the proposed tensor and memory instruction architecture without allocating binary encodings or asserting that existing RTL provides the required functionality.

The tensor register model, tensor operation lifecycle, memory ordering model, transaction contract, and operation semantics remain subject to architectural review and closure of their decision registers.

**Synthesis authorization:** NOT APPROVED  
**300 MHz target:** NOT YET ACHIEVED

---


# N200 ISA v3.0.0 Specification

## Part 5 — DMA, Control, Synchronization and Exception Instruction Set

**Document:** `Docs/architecture/N200_ISA_V3_SPECIFICATION.md`  
**Version:** 0.2.0  
**ISA Version:** 3.0.0  
**Status:** PROPOSED — ARCHITECTURAL BASELINE; ENCODING AND SEMANTIC CLOSURE PENDING

---

# 27. DMA Instruction Set Architecture

## 27.1 Purpose

The DMA Instruction Set defines the architectural instructions used to initiate, configure, coordinate, monitor, and complete direct memory access operations.

DMA provides data movement independently of ordinary scalar, vector, or tensor arithmetic execution.

The DMA architecture must support:

- Memory-to-memory transfers.
- Memory-to-local-memory transfers.
- Local-memory-to-memory transfers.
- Tensor operand transfers.
- Vector data transfers.
- Multi-dimensional transfers.
- Strided transfers.
- Multiple outstanding transfers.
- Transfer dependencies.
- Transfer completion reporting.
- Transfer error reporting.
- Synchronization with computational operations.

DMA must represent actual data movement.

An instruction that creates a request, increments a counter, or changes a controller state does not by itself establish successful DMA functionality.

## 27.2 DMA Architectural Register Model

The current master architecture identifies a candidate DMA register model:

| Property | Baseline |
|---|---|
| Register count | 32 |
| Register width | 64 bits |
| Register identifiers | DR0–DR31 |
| Approval status | Candidate |
| Reset value | Undefined |

The final architecture must define whether DMA registers contain:

- Source addresses.
- Destination addresses.
- Transfer sizes.
- Descriptor references.
- Transfer identifiers.
- Status information.
- Control attributes.
- Completion information.

The register model must not be assumed to hold an entire DMA descriptor in one register.

Descriptor representation may use multiple registers, memory-resident descriptors, or another explicitly defined mechanism.

## 27.3 DMA Transfer Model

A DMA transfer is an architecturally identifiable data movement operation.

Each transfer must define:

1. Transfer identity.
2. Source address.
3. Destination address.
4. Transfer length.
5. Transfer direction.
6. Element or byte representation.
7. Alignment requirements.
8. Source access permissions.
9. Destination access permissions.
10. Transfer attributes.
11. Dependencies.
12. Completion conditions.
13. Error conditions.
14. Visibility guarantees.
15. Cancellation and recovery behavior.

The architecture must distinguish between:

- Descriptor construction.
- Descriptor validation.
- Transfer submission.
- Transfer acceptance.
- Transfer execution.
- Transfer completion.
- Transfer failure.
- Transfer cancellation.

These events must not be treated as equivalent.

## 27.4 DMA Instruction Classes

The proposed DMA instruction inventory is:

| Instruction class | Description | Status |
|---|---|---|
| DCFG | Configure DMA transfer | Required capability |
| DLOAD | Load or reference a DMA descriptor | Required capability |
| DSUBMIT | Submit a DMA transfer | Required capability |
| DSTART | Start an eligible configured transfer | Candidate |
| DWAIT | Wait for transfer completion | Required capability |
| DQUERY | Query transfer status | Candidate |
| DCANCEL | Cancel an eligible transfer | Candidate |
| DREAD | Read transfer result or status | Required capability |
| DFENCE | Order or synchronize DMA operations | Required capability |

These names identify semantic instruction classes only.

They do not allocate opcode values or establish a final binary encoding.

The final ISA may combine or separate these classes if the resulting architectural contract remains complete and unambiguous.

## 27.5 DMA Descriptor Semantics

The DMA architecture requires a descriptor model capable of representing a complete transfer.

The final descriptor specification must define:

- Descriptor version.
- Descriptor validity.
- Source address.
- Destination address.
- Transfer length.
- Transfer dimensions, where applicable.
- Source stride.
- Destination stride.
- Transfer format.
- Alignment.
- Access attributes.
- Completion destination.
- Dependency references.
- Error reporting.
- Descriptor ownership.
- Descriptor lifetime.

The ISA must define whether descriptors are:

1. Constructed in architectural registers.
2. Stored in memory and referenced by address.
3. Constructed through a combination of register and memory state.

The previous DMA descriptor v2.0.0 remains historical.

It must not be treated as the normative descriptor model for ISA v3.

A future descriptor architecture must be independently specified and verified.

## 27.6 DMA Transfer Semantics

A successful DMA transfer must establish that the specified source data has been transferred to the specified destination according to the descriptor and memory architecture.

The architecture must define:

- Byte-level transfer semantics.
- Data preservation.
- Partial transfer behavior.
- Overlapping source and destination regions.
- Alignment handling.
- Transfer boundaries.
- Address arithmetic.
- Transaction segmentation.
- Memory ordering.
- Error detection.
- Completion reporting.

A transfer must not be reported as successfully completed merely because its descriptor was accepted.

## 27.7 DMA Concurrency

The DMA architecture must support a defined model for multiple outstanding transfers.

The final ISA and DMA specification must resolve:

- Maximum outstanding transfer count.
- Transfer identifier allocation.
- Identifier lifetime.
- Identifier reuse.
- Queue-full behavior.
- Submission backpressure.
- Completion ordering.
- Independent transfer progress.
- Dependency blocking.
- Resource exhaustion.
- Error propagation.

The architecture must define whether transfers can execute concurrently when their address ranges are independent.

No concurrency guarantee may be inferred solely from the presence of multiple physical channels.

## 27.8 DMA Synchronization with Compute Operations

DMA must integrate with vector and tensor execution.

The architecture must define dependencies for:

- DMA-to-vector.
- DMA-to-tensor.
- Vector-to-DMA.
- Tensor-to-DMA.
- DMA-to-memory.
- Memory-to-DMA.
- DMA-to-DMA.

A vector or tensor operation must not consume incomplete DMA data.

A DMA transfer must not overwrite data that is still architecturally required by an active computation unless the dependency and ordering rules explicitly permit it.

The final architecture must define the required synchronization mechanism for every dependency class.

## 27.9 DMA Completion and Visibility

DMA completion must provide an architectural guarantee.

The final specification must distinguish:

- Transfer accepted.
- Transfer started.
- Transfer completed.
- Destination data committed.
- Destination data visible to dependent operations.
- Transfer failed.
- Transfer cancelled.

A successful completion must establish that the destination data satisfies the architecture's defined visibility and ordering rules.

Completion reporting must be associated with the correct transfer identity.

## 27.10 DMA Errors and Recovery

The DMA architecture must define errors including:

- Invalid descriptor.
- Invalid source address.
- Invalid destination address.
- Permission violation.
- Alignment violation.
- Transfer-size violation.
- Memory transaction failure.
- Dependency failure.
- Resource exhaustion.
- Cancellation.
- Internal execution failure.

The final architecture must define:

- Error status representation.
- Fault attribution.
- Partial transfer reporting.
- Destination state after failure.
- Retry eligibility.
- Cancellation behavior.
- Recovery requirements.

The ISA must not imply that a failed transfer leaves the destination unchanged unless that atomicity guarantee is explicitly specified.

---

# 28. Control Instruction Set Architecture

## 28.1 Purpose

The Control Instruction Set defines architectural mechanisms for:

- Program flow.
- Instruction sequencing.
- Conditional execution.
- Control-state access.
- Operation submission and coordination.
- Execution context management.
- Architectural state transitions.

Control instructions must provide deterministic architectural behavior independently of the physical processor pipeline.

## 28.2 Control Instruction Classes

The proposed control instruction inventory includes:

| Instruction class | Description | Status |
|---|---|---|
| JUMP | Unconditional control transfer | Required |
| BRANCH | Conditional control transfer | Required |
| CALL | Procedure or execution-context call | Candidate |
| RETURN | Return from a call | Candidate |
| HALT | Stop execution context | Required capability |
| YIELD | Yield execution resources | Candidate |
| TRAP | Request architectural trap | Required capability |
| ECALL | Environment or service call | Candidate |
| EBREAK | Debug or execution break | Candidate |
| FENCE.I | Instruction-stream synchronization | Candidate |

The final ISA must define:

- Program counter representation.
- Branch target calculation.
- Branch alignment.
- Branch condition representation.
- Control-transfer fault behavior.
- Delay-slot policy.
- Instruction fetch synchronization.
- Execution-context ownership.

No branch delay slot is assumed by this proposal.

## 28.3 Control-State Access

The architecture may expose control and status registers for:

- Execution state.
- Exception status.
- Interrupt status.
- Privilege or protection state.
- Performance and diagnostic state.
- Vector configuration.
- Operation status.

The final specification must define which state is:

- Readable.
- Writable.
- Privileged.
- Read-only.
- Write-one-to-clear.
- Side-effecting.

The ISA must not permit unrestricted access to internal implementation state.

## 28.4 Execution Contexts

The architecture must define the relationship between instructions and execution contexts.

The final model must resolve:

- Context identity.
- Context creation.
- Context termination.
- Architectural state ownership.
- Register state isolation.
- Context switching.
- Outstanding operation ownership.
- Exception attribution.
- Resource sharing.

The ISA must not assume that a physical processing unit is equivalent to an architectural execution context.

---

# 29. Synchronization Instruction Set Architecture

## 29.1 Purpose

The Synchronization Instruction Set defines how independently executing architectural operations coordinate access to shared resources and establish ordering relationships.

Synchronization must cover:

- Scalar execution.
- Vector execution.
- Tensor execution.
- Memory transactions.
- DMA transfers.
- Multiple execution contexts.
- Shared architectural state.

## 29.2 Synchronization Operation Classes

The proposed synchronization inventory includes:

| Instruction class | Description | Status |
|---|---|---|
| WAIT | Wait for a specified event or operation | Required capability |
| BARRIER | Establish a synchronization point | Required capability |
| FENCE | Establish ordering constraints | Required capability |
| SIGNAL | Publish a synchronization event | Candidate |
| SEMWAIT | Wait on a semaphore-like object | Candidate |
| SEMPOST | Signal a semaphore-like object | Candidate |
| EVENTSET | Set an architectural event | Candidate |
| EVENTWAIT | Wait for an architectural event | Candidate |

These names describe operation classes, not final instruction encodings.

The final architecture must avoid unnecessary duplication between WAIT, BARRIER, FENCE, and subsystem-specific synchronization instructions.

## 29.3 Barrier Semantics

A barrier must define:

- Participating execution contexts.
- Barrier identity.
- Arrival conditions.
- Release conditions.
- Timeout behavior, if supported.
- Failure behavior.
- Reuse rules.
- Memory visibility guarantees.

A barrier must not be assumed to flush every memory or compute subsystem unless its contract explicitly requires that behavior.

## 29.4 Wait Semantics

A WAIT operation must define:

- Target operation or event.
- Target identity.
- Completion conditions.
- Error propagation.
- Timeout behavior, if supported.
- Whether the waiting context yields execution resources.
- Whether the wait is interruptible.

Waiting for a DMA transfer, tensor operation, or memory transaction must use the corresponding architectural completion contract.

## 29.5 Dependency Semantics

The architecture must define a common dependency model for independently executing operations.

A dependency must identify:

- Producer.
- Consumer.
- Dependency type.
- Completion condition.
- Error propagation behavior.
- Dependency lifetime.

A consumer must not execute using incomplete producer results when the dependency requires completion first.

The physical implementation may use dependency tables, scoreboards, queues, or other mechanisms.

The architectural contract must remain independent of those choices.

## 29.6 Deadlock and Resource Exhaustion

The architecture must define how synchronization interacts with resource exhaustion.

The final specification must address:

- Queue-full conditions.
- Circular dependencies.
- Unreachable completion conditions.
- Barrier participant failure.
- Cancelled producer operations.
- Failed memory dependencies.
- Resource reclamation.
- Timeout and recovery behavior.

The ISA must not promise progress where the architecture cannot guarantee it.

---

# 30. Exception and Interrupt Instruction Architecture

## 30.1 Purpose

The Exception and Interrupt Architecture defines how exceptional conditions and asynchronous events become visible to software and architectural execution contexts.

The architecture must provide deterministic behavior for:

- Illegal instructions.
- Arithmetic faults.
- Floating-point exceptions.
- Memory faults.
- DMA faults.
- Tensor execution faults.
- Synchronization faults.
- External interrupts.
- Internal subsystem events.

## 30.2 Exception Categories

The proposed exception categories are:

| Category | Examples |
|---|---|
| Instruction | Illegal or unsupported instruction |
| Arithmetic | Division by zero, invalid arithmetic |
| Numeric | Floating-point exceptional conditions |
| Memory | Access fault, alignment fault, protection fault |
| Vector | Invalid VLEN or vector configuration |
| Tensor | Invalid operation or tensor execution failure |
| DMA | Invalid descriptor or failed transfer |
| Synchronization | Invalid barrier or dependency failure |
| System | Privileged operation or system-state violation |

The final exception architecture must define exact causes, priority, and reporting mechanisms.

## 30.3 Exception State

The architecture must define the state required to report and recover from exceptions.

Potential state includes:

- Exception cause.
- Faulting instruction address.
- Faulting operation identity.
- Faulting memory address.
- Exception-specific status.
- Previous execution state.
- Return or recovery address.

The final specification must identify which fields are mandatory and how they are accessed.

## 30.4 Precise Exception Requirements

The architecture must define whether exceptions are precise for each instruction class.

For scalar instructions, the architectural state must have a defined boundary between committed and uncommitted effects.

For vector instructions, the architecture must define whether an exception affects:

- The entire vector instruction.
- Only the faulting element.
- A partially completed vector operation.
- A restartable operation state.

For tensor and DMA operations, the architecture must define how asynchronous failures are attributed to the original operation.

The ISA must not assume that all long-running operations can be rolled back automatically.

## 30.5 Interrupt Architecture

The final architecture must define:

- Interrupt sources.
- Interrupt identity.
- Enable and mask state.
- Priority.
- Pending state.
- Delivery conditions.
- Acknowledgment.
- Nesting behavior.
- Interrupt attribution to execution contexts.
- Interaction with active tensor and DMA operations.

The interrupt architecture must distinguish synchronous exceptions from asynchronous interrupts.

## 30.6 Exception and Interrupt Control Instructions

The proposed control instruction classes include:

| Instruction class | Description | Status |
|---|---|---|
| ERET | Return from exception handling | Required capability |
| IRET | Return from interrupt handling | Candidate |
| ECSR | Access exception control and status state | Required capability |
| ICSR | Access interrupt control and status state | Candidate |
| IRQMASK | Modify interrupt mask state | Candidate |
| IRQACK | Acknowledge interrupt | Candidate |

The final ISA may consolidate these classes into a common system-state access mechanism.

The architectural semantics must remain explicit.

## 30.7 Asynchronous Operation Errors

Tensor and DMA operations may fail after their initiating instruction has completed.

The architecture must therefore distinguish:

- Synchronous instruction exceptions.
- Asynchronous operation failures.
- Completion-status errors.
- Interrupt notifications.

An asynchronous failure must remain associated with its originating operation until software or the architecture has handled it according to the defined lifecycle.

An operation status register or completion record must not lose error identity when multiple operations are outstanding.

## 30.8 Recovery Semantics

The final architecture must define recovery behavior for:

- Faulting scalar instructions.
- Faulting vector instructions.
- Failed tensor operations.
- Failed DMA transfers.
- Cancelled operations.
- Interrupted execution contexts.
- Dependency failures.

Recovery must specify whether the operation can be:

- Retried.
- Restarted.
- Cancelled.
- Reconfigured.
- Abandoned with an explicit error.

No retry or restart guarantee is assumed unless explicitly specified.

---

# 31. System Instruction Architecture

## 31.1 Purpose

System instructions provide access to architectural mechanisms that control execution, configuration, and system-level behavior.

The proposed system instruction classes include:

| Instruction class | Description | Status |
|---|---|---|
| SYSRD | Read permitted system state | Required capability |
| SYSWR | Write permitted system state | Required capability |
| SYSFENCE | Synchronize system-level state | Candidate |
| SYSCFG | Configure an architectural subsystem | Candidate |
| SYSRESET | Request an authorized reset operation | Candidate |
| SYSINFO | Read architectural identification information | Candidate |

The final architecture must define access restrictions and side effects.

## 31.2 Privilege and Access Control

The ISA must define whether N200 supports multiple privilege or protection levels.

The final model must resolve:

- Execution privilege levels.
- Instruction access restrictions.
- Register access restrictions.
- Memory protection interactions.
- DMA authorization.
- Tensor resource authorization.
- Exception and interrupt handling privileges.

No privilege hierarchy is approved by this proposal.

## 31.3 Architectural Identification

The system architecture should provide a mechanism to identify:

- ISA version.
- Architectural feature set.
- Supported numeric profiles.
- Vector capabilities.
- Tensor capabilities.
- Memory model.
- Optional instruction extensions.

Feature discovery must distinguish between architecturally supported capabilities and implementation-specific performance characteristics.

---

# 32. DMA, Control, Synchronization and Exception Decision Register

The following decisions remain open.

| ID | Decision | Current status |
|---|---|---|
| DC-001 | Final DMA register semantics | PENDING |
| DC-002 | DMA descriptor representation | PENDING |
| DC-003 | DMA transfer identifier model | PENDING |
| DC-004 | DMA transfer lifecycle | PENDING |
| DC-005 | DMA partial completion semantics | PENDING |
| DC-006 | DMA ordering and visibility | PENDING |
| DC-007 | Maximum outstanding DMA transfers | PENDING |
| DC-008 | DMA error and recovery model | PENDING |
| DC-009 | DMA synchronization with vector and tensor | PENDING |
| DC-010 | Final control instruction inventory | PENDING |
| DC-011 | Program counter and branch semantics | PENDING |
| DC-012 | Execution context architecture | PENDING |
| DC-013 | Final synchronization instruction model | PENDING |
| DC-014 | Barrier participant and release semantics | PENDING |
| DC-015 | Dependency representation and lifetime | PENDING |
| DC-016 | Deadlock and resource exhaustion behavior | PENDING |
| DC-017 | Exception cause encoding and priority | PENDING |
| DC-018 | Precise vector exception semantics | PENDING |
| DC-019 | Asynchronous tensor and DMA failure handling | PENDING |
| DC-020 | Interrupt sources and priority | PENDING |
| DC-021 | Exception and interrupt return semantics | PENDING |
| DC-022 | Recovery, retry and cancellation rules | PENDING |
| DC-023 | System privilege architecture | PENDING |
| DC-024 | System feature discovery mechanism | PENDING |

No decision in this register is implicitly approved.

---

# 33. Implementation and Verification Restrictions

## 33.1 DMA Functional Qualification

DMA implementation qualification must demonstrate actual data movement.

At minimum, verification must establish:

1. Descriptor construction.
2. Descriptor validation.
3. Transfer submission.
4. Source memory read.
5. Data movement.
6. Destination memory write.
7. Transfer completion.
8. Completion identity.
9. Data integrity.
10. Error handling.

A DMA request signal, descriptor counter, latency counter, or completion flag alone is insufficient.

## 33.2 DMA Verification Requirements

DMA verification must include:

- Small transfers.
- Large transfers.
- Boundary transfers.
- Multiple outstanding transfers.
- Source and destination alignment.
- Nontrivial source data patterns.
- Data integrity checks.
- Backpressure.
- Memory errors.
- Invalid descriptors.
- Permission faults.
- Partial completion.
- Cancellation, if approved.
- Tensor and vector dependency tests.

The testbench must compare destination data against an independent expected result.

## 33.3 Concurrency Verification

The synchronization and concurrency architecture must be tested using:

- Multiple outstanding tensor operations.
- Multiple outstanding DMA transfers.
- Mixed vector and tensor workloads.
- Producer-consumer dependencies.
- Queue saturation.
- Backpressure propagation.
- Completion reordering where permitted.
- Error propagation.
- Barrier behavior.
- Deadlock detection.
- Resource reclamation.

Tests must establish that independent operations can progress without violating architectural dependencies.

## 33.4 Exception Verification

Exception verification must include:

- Illegal instruction.
- Invalid register or operand configuration.
- Arithmetic exception.
- Floating-point exceptional conditions.
- Memory access fault.
- DMA descriptor fault.
- DMA transfer failure.
- Tensor execution failure.
- Invalid synchronization operation.
- Asynchronous operation failure.
- Interrupt delivery and acknowledgment.
- Recovery and restart behavior.

The testbench must verify architectural state, not only exception signals.

## 33.5 No Automatic Implementation or Synthesis Authorization

This part does not authorize RTL implementation, physical design, or synthesis.

Every subsystem must first have:

- Approved architectural semantics.
- Defined interfaces.
- Closed transaction behavior.
- Defined concurrency and error handling.
- Independent verification criteria.
- Traceability to the governing requirements.

Synthesis remains prohibited until the separate qualification process is complete and explicit approval is granted.

---

# 34. Part 5 Status

**Part:** 5 of 6  
**Subject:** DMA, Control, Synchronization and Exception Instruction Set  
**Document version:** 0.19.0  
**Status:** PROPOSED — ARCHITECTURAL INVENTORY DEFINED; SEMANTIC CLOSURE PENDING

This part establishes the proposed instruction architecture for DMA, control, synchronization, exceptions, interrupts, and system operations.

It explicitly requires real DMA data movement, identifiable operation lifecycles, defined completion and visibility semantics, and verifiable concurrency behavior.

No opcode assignments or implementation claims are made.

**Synthesis authorization:** NOT APPROVED  
**300 MHz target:** NOT YET ACHIEVED

---


# N200 ISA v3.0.0 Specification

## Part 6 — Verification, Conformance, Governance and Specification Closure

**Document:** `Docs/architecture/N200_ISA_V3_SPECIFICATION.md`  
**Version:** 0.2.0  
**ISA Version:** 3.0.0  
**Status:** PROPOSED — ARCHITECTURAL BASELINE; ENCODING AND SEMANTIC CLOSURE PENDING

---

# 35. Verification Architecture

## 35.1 Purpose

This section establishes the verification requirements for the N200 ISA v3.0.0.

Verification must demonstrate that an implementation executes the architectural instruction set correctly and preserves all defined architectural state transitions.

Verification must cover:

- Instruction decoding.
- Instruction legality.
- Register access.
- Scalar execution.
- Vector execution.
- Tensor execution.
- Memory operations.
- DMA transfers.
- Control flow.
- Synchronization.
- Exceptions and interrupts.
- Architectural state transitions.
- Concurrent execution.
- End-to-end subsystem interaction.

The objective is architectural correctness, not merely successful RTL compilation or instruction acceptance.

## 35.2 Verification Principles

All ISA verification must follow these principles:

1. Architectural behavior is the reference.
2. Verification must be independent of implementation details.
3. Expected results must be generated by an independent reference model or independently derived oracle.
4. Every approved instruction must have traceable verification coverage.
5. Boundary conditions must be tested.
6. Invalid instructions and invalid configurations must be tested.
7. Concurrency and ordering must be verified.
8. Exceptions must be checked against architectural state.
9. Randomized testing must use reproducible seeds.
10. Passing a test suite must not be interpreted as proof of properties that the suite does not exercise.

## 35.3 Verification Layers

The verification architecture must contain the following layers.

| Layer | Scope | Required evidence |
|---|---|---|
| L0 | Specification consistency | Requirements and semantic review |
| L1 | Instruction encoding | Decoder and encoding tests |
| L2 | Individual instructions | Directed instruction tests |
| L3 | Architectural state | Register and state-transition tests |
| L4 | Subsystem behavior | Vector, tensor, memory and DMA tests |
| L5 | Concurrency | Dependency, ordering and backpressure tests |
| L6 | End-to-end execution | Integrated workload verification |
| L7 | Implementation qualification | Reproducible implementation evidence |

A lower verification layer does not automatically establish compliance at a higher layer.

## 35.4 Directed Instruction Verification

Every approved instruction must have directed tests covering:

- Valid operands.
- Minimum and maximum values.
- Zero values where applicable.
- Positive and negative values where applicable.
- Register aliasing.
- Destination selection.
- Operand interpretation.
- Result representation.
- Boundary conditions.
- Exceptional conditions.
- Architectural state effects.

Each instruction must have an independently documented expected result.

## 35.5 Randomized Verification

Randomized verification must exercise combinations of:

- Instruction sequences.
- Register dependencies.
- Operand values.
- Numeric formats.
- Vector lengths.
- Masks.
- Memory addresses.
- Tensor dimensions.
- DMA descriptors.
- Concurrent operations.

Randomized tests must record:

- Random seed.
- Configuration.
- Test version.
- Reference model version.
- Execution result.
- Failure reproduction information.

A randomized test without reproducibility information is insufficient as formal qualification evidence.

## 35.6 Differential Verification

The implementation must be compared against an independent architectural reference model.

The reference model must implement the approved ISA semantics and must not merely duplicate the RTL implementation.

Differential verification must compare:

- Instruction results.
- Register state.
- Memory effects.
- Vector lane results.
- Mask state.
- VLEN state.
- Tensor results.
- DMA destination contents.
- Completion status.
- Exception state.
- Observable execution ordering.

Any discrepancy must be classified and investigated.

## 35.7 Formal Verification

Formal verification should be applied where the architectural and implementation models support it.

Candidate formal verification targets include:

- Register write correctness.
- Source-before-destination semantics.
- Instruction legality.
- Mask preservation.
- VLEN bounds.
- Arithmetic overflow behavior.
- Memory transaction integrity.
- DMA data integrity.
- Dependency ordering.
- Completion identity.
- Exception state consistency.
- Absence of illegal state transitions.

Formal verification results must identify the properties proved, assumptions used, and proof limitations.

A proof of one module must not be presented as proof of the complete N200 architecture.

---

# 36. ISA Conformance Architecture

## 36.1 Purpose

ISA conformance establishes whether an implementation satisfies the approved architectural requirements of N200 ISA v3.0.0.

Conformance must be based on approved specifications and reproducible verification evidence.

A proposed instruction inventory does not establish conformance.

## 36.2 Conformance Categories

The following conformance categories are proposed.

| Category | Scope |
|---|---|
| Scalar Conformance | Approved scalar instruction semantics |
| Vector Conformance | Approved vector instruction semantics and 512-bit architectural state |
| Tensor Conformance | Approved tensor operation semantics |
| Memory Conformance | Approved memory access and ordering semantics |
| DMA Conformance | Actual data movement and transfer lifecycle |
| Control Conformance | Program flow and architectural control |
| Synchronization Conformance | Dependency and synchronization semantics |
| Exception Conformance | Exception, interrupt and recovery behavior |
| Integrated Conformance | Interaction across all required subsystems |

An implementation may be qualified for an individual category without claiming complete ISA conformance.

## 36.3 Full ISA Conformance

Full N200 ISA v3.0.0 conformance requires:

1. An approved and closed ISA specification.
2. A defined instruction encoding.
3. A compliant decoder.
4. Correct execution of every mandatory instruction.
5. Correct architectural state transitions.
6. Correct numeric behavior.
7. Full-width vector architectural compliance.
8. Functional tensor execution.
9. Functional memory operations.
10. Verified DMA data movement.
11. Correct synchronization and dependency behavior.
12. Correct exception and interrupt handling.
13. Successful integrated verification.
14. Reproducible conformance evidence.

Optional extensions must be identified separately.

Unsupported optional operations must not be reported as supported.

## 36.4 Architectural Feature Discovery

An implementation should expose a deterministic mechanism to identify its supported architectural capabilities.

Feature discovery must distinguish:

- Mandatory ISA capabilities.
- Optional ISA extensions.
- Supported numeric formats.
- Supported vector operations.
- Supported tensor operations.
- Supported memory capabilities.
- Supported DMA capabilities.
- Implementation-specific performance information.

Feature discovery must not redefine architectural behavior.

## 36.5 Conformance Evidence

Every conformance claim must identify:

- ISA version.
- Specification revision.
- Implementation revision.
- Repository commit.
- Verification environment.
- Test suite revision.
- Test results.
- Known limitations.
- Unsupported optional capabilities.
- Reproduction instructions.

Conformance evidence must be traceable to the exact implementation and specification revisions tested.

---

# 37. Architectural Traceability

## 37.1 Purpose

The N200 ISA must maintain explicit traceability between requirements, architectural specifications, instructions, implementation modules, and verification evidence.

No implementation feature may be considered architecturally complete without a traceable requirement and verification result.

## 37.2 Traceability Chain

The required traceability chain is:

1. High-level architectural requirement.
2. Master architecture requirement.
3. Applicable subsystem specification.
4. ISA instruction or architectural state definition.
5. Instruction semantic contract.
6. RTL implementation.
7. Verification test.
8. Verification result.
9. Qualification evidence.

Each stage must identify its source and revision.

## 37.3 Governing Documents

The ISA v3.0.0 must remain consistent with the established N200 document hierarchy.

The governing documents include:

| Document | Authority |
|---|---|
| `Docs/architecture/N200_ARCHITECTURE_DOCUMENT_HIERARCHY_AND_GOVERNANCE.md` | Document hierarchy and governance |
| `Docs/architecture/N200_HIGH_LEVEL_AI_NATIVE_ARCHITECTURE_REQUIREMENTS.md` | Architectural requirements |
| `Docs/architecture/N200_AI_NATIVE_300_MASTER_ARCHITECTURE.md` | Master architecture |
| `Docs/architecture/N200_NUMERIC_ARCHITECTURE_SPEC.md` | Numeric architecture |
| `Docs/architecture/N200_VECTOR_ARCHITECTURE_SPEC.md` | Vector architecture, when approved |
| `Docs/architecture/N200_TENSOR_ARCHITECTURE_SPEC.md` | Tensor architecture |
| `Docs/architecture/N200_MEMORY_ARCHITECTURE_SPEC.md` | Memory architecture, when approved |
| `Docs/architecture/N200_DMA_ARCHITECTURE_AND_DESCRIPTOR_SPEC.md` | DMA architecture, when approved |
| `Docs/architecture/N200_ISA_V3_SPECIFICATION.md` | ISA v3.0.0 |

The listed future subsystem specifications must not be treated as approved normative documents merely because their paths are identified here.

Their actual publication and approval status must be verified independently.

## 37.4 Historical Documents

Historical specifications and audits may be used as technical evidence and design references.

They do not override the current architectural hierarchy.

In particular:

- ISA v2.0.0 remains historical.
- Historical opcode assignments do not constrain ISA v3.0.0.
- DMA descriptor v2.0.0 remains historical.
- The memory, DMA and NoC audit remains historical and non-normative.
- Existing RTL behavior does not override the approved ISA semantics.

Any reuse of historical material must be explicitly reviewed against the current requirements.

## 37.5 Traceability Matrix

A normative traceability matrix must eventually contain at least:

| Field | Description |
|---|---|
| Requirement ID | Unique governing requirement |
| Requirement source | Governing document and revision |
| ISA section | Applicable ISA section |
| Instruction ID | Unique instruction identity |
| Semantic status | Proposed, approved or deprecated |
| Implementation reference | RTL module or implementation location |
| Verification reference | Test or formal property |
| Evidence revision | Commit or reproducible artifact |
| Qualification status | Not tested, failed or passed |

A missing traceability entry must be treated as an unresolved qualification gap.

---

# 38. Architectural Decisions and Closure Register

## 38.1 Purpose

This section consolidates the open architectural decisions identified throughout Parts 1–5.

The purpose is to prevent unresolved design questions from being hidden by the completion of the document.

Each decision must have:

- A unique identifier.
- A clear technical question.
- An accountable specification section.
- A documented decision.
- A justification.
- An approval status.
- A traceable revision.

## 38.2 Encoding Decisions

The following encoding decisions remain open.

| ID range | Subject |
|---|---|
| ENC-001 to ENC-014 | Instruction width, format layouts, fields, opcode width, register fields, immediates, extended encoding, fetch boundaries, decoder interface, legality and compatibility |

All encoding decisions identified in Part 2 must be closed before final encoding approval.

No opcode allocation is authorized by this document.

## 38.3 Scalar and Vector Decisions

The following decisions remain open or have received explicit approval as recorded in Section 18.

| ID range | Subject |
|---|---|
| SV-001 to SV-029 | Scalar arithmetic, comparison, shifts, immediate construction, vector operations, numeric profiles, masks, VLEN, tails, reductions, conversions, memory semantics, dependencies, selection, activation functions, mask manipulation, VSHUFFLE, vector logical and bitwise operations, element-wise vector shifts, element-wise vector rotations, indexed vector permutation, and global indexed multi-register gathering |

The complete register is defined in Section 18.

Decision status must be interpreted according to the individual entries in that register. The inclusion of an identifier in this range does not imply that the decision remains pending.

## 38.4 Tensor and Memory Decisions

The following decisions remain open.

| ID range | Subject |
|---|---|
| TM-001 to TM-020 | Tensor registers, descriptors, operation identity, TMMA, accumulation, numeric profiles, dependencies, concurrency, memory ordering, faults and result visibility |

The complete register is defined in Section 24.

## 38.5 DMA, Control and Synchronization Decisions

The following decisions remain open.

| ID range | Subject |
|---|---|
| DC-001 to DC-024 | DMA descriptors, transfers, identifiers, completion, concurrency, control flow, contexts, synchronization, exceptions, interrupts, recovery and system privileges |

The complete register is defined in Section 32.

## 38.6 Register Model Closure

The architectural register model must receive explicit closure for:

- Scalar register file: 32 × 32 bits.
- Vector register file: 32 × 512 bits.
- Mask register file: 8 × 64 bits.
- Shared VLEN: 7 bits.
- Tensor register model: 32 × 64 bits, currently candidate.
- DMA register model: 32 × 64 bits, currently candidate.

The tensor and DMA register models must not be promoted to normative status without explicit architectural approval.

## 38.7 Numeric Closure

The ISA must remain consistent with the numeric architecture specification.

The evaluation set is:

- INT8.
- INT16.
- FP8 E4M3FN.
- FP8 E5M2.
- FP16.
- BF16.
- FP32.

Each approved operation and format combination must have complete numeric semantics.

The final architecture must distinguish:

- Evaluated format.
- Specified format.
- Approved format.
- Implemented format.
- Verified format.

These states are not interchangeable.

## 38.8 Decision Status Definitions

All architectural decision registers shall use the following standardized status values.

| Status | Meaning |
|---|---|
| PENDING | The technical question remains unresolved or has not received explicit architectural approval. |
| PROPOSED | A documented candidate solution exists and awaits explicit approval. |
| REVIEWED | Technical review has been completed. Review does not imply approval. |
| APPROVED | The decision has received explicit authorization from the applicable architectural authority. |
| IMPLEMENTED | The approved decision is present in an identified implementation revision. |
| VERIFIED | The implementation has passed reproducible verification against the approved decision and identified specification revision. |
| DEPRECATED | The decision has been superseded or is no longer valid. |
| REJECTED | The decision has been explicitly rejected with a documented justification. |

### 38.8.1 Status Separation

Architectural approval, implementation and verification are separate states.

The following rules are mandatory:

1. A PENDING decision is not approved.
2. A PROPOSED decision is not approved.
3. REVIEWED does not imply APPROVED.
4. IMPLEMENTED requires prior architectural approval.
5. VERIFIED requires an approved decision, an identified implementation revision and reproducible passing evidence.
6. IMPLEMENTED does not imply VERIFIED.
7. VERIFIED does not independently grant architectural approval.
8. DEPRECATED and REJECTED decisions must retain their traceable history.

### 38.8.2 Required Status Usage

All decision registers in this specification shall use the exact uppercase status values defined in this section.

The status column records decision maturity only.

Terms such as REQUIRED, REQUIRED CAPABILITY and CANDIDATE describe architectural obligation or classification. They must not be used as substitutes for decision status.

No decision may be considered closed solely because it appears in an instruction inventory, capability list, proposed specification or implementation.

## 38.9 Master ISA v3 Closure Roadmap and Dependency Register
SV-032 received explicit semantic approval and established the initial mandatory vector arithmetic operation inventory as VADD, VSUB, VMUL and VMAC. Its initial deferred candidates included VDIV, VMIN, VMAX, VNEG, VABS and VFMA. Subsequent decisions amended that inventory: SV-036 promoted VDIV to mandatory status, and SV-037 promoted VNEG and VABS to mandatory status. The current mandatory inventory is VADD, VSUB, VMUL, VMAC, VDIV, VNEG and VABS. VMIN, VMAX and VFMA remain deferred candidates. SV-008 and SV-009 retain authority over numeric format compatibility and vector floating-point operation profiles, respectively.

SV-032 establishes operation inventory approval only. It does not authorize opcode allocation, binary encoding, RTL implementation, RTL qualification, physical implementation or synthesis.

SV-033 has received explicit semantic approval and is integrated into Section 16.21. It establishes the vector arithmetic execution contract for VADD, VSUB, VMUL and VMAC, including logical element correspondence, VLEN, predication, tail preservation, coherent operand snapshots, register aliasing, VMAC accumulation using the pre-instruction destination value, atomic destination commitment, dependencies, exception behavior, concurrency and determinism.

SV-033 preserves the independent architectural identity of VMAC. Its numeric behavior remains subject to SV-008, SV-009 and the applicable Numeric Operation Profiles.

SV-033 establishes semantic approval only. It does not authorize opcode allocation, binary encoding, RTL implementation, RTL qualification, implementation verification, physical implementation or synthesis.

SV-034 has received explicit semantic approval and is integrated into Section 16.22. It establishes the architectural execution semantics for VMIN and VMAX, including signed and unsigned integer comparison, floating-point numeric authority, logical element correspondence, VLEN, explicit predication, tail preservation, coherent operand snapshots, register aliasing, atomic destination commitment, dependencies, exception behavior, concurrency and determinism.

SV-034 retains numeric authority under SV-008, SV-009 and the applicable Numeric Operation Profiles. It establishes semantic approval only and does not authorize opcode allocation, binary encoding, RTL implementation, RTL qualification, implementation verification, physical implementation or synthesis.

SV-035 has received explicit semantic approval and is integrated into Section 16.23. It establishes the common architectural contract for VLEN, effective operation capacity, logical lane domains and mixed-width operand correspondence, including configuration validation, mask and tail interaction, operand snapshots, destination commitment, dependencies, concurrency, determinism and mandatory verification.

SV-035 preserves the authority of previously approved decisions, including SV-010 through SV-034, and does not independently authorize new numeric format combinations or conversion behavior.

SV-035 establishes semantic approval only. It does not authorize opcode allocation, binary encoding, RTL implementation, RTL qualification, implementation verification, physical implementation or synthesis.

SV-036 has received explicit semantic approval and is integrated into Section 16.24. It establishes VDIV as a mandatory initial vector arithmetic operation, including element-wise operand correspondence, numeric-profile authority, VLEN, masks, tails, aliasing, dependencies, exception determinism, atomic destination commitment, concurrency and verification.

SV-036 establishes semantic approval only. It does not authorize opcode allocation, binary encoding, RTL implementation, RTL qualification, physical implementation or synthesis.

SV-037 has received explicit semantic approval and is integrated into Section 16.25. It establishes VNEG and VABS as mandatory initial vector arithmetic operations, including integer and floating-point numeric-profile authority, VLEN, masks, tails, operand snapshots, aliasing, dependencies, exceptions, atomic destination commitment, concurrency, determinism and mandatory verification.

SV-037 establishes semantic approval only. It does not authorize opcode allocation, binary encoding, RTL implementation, RTL qualification, physical implementation or synthesis.

SV-038 establishes mandatory widening vector addition, subtraction and multiplication semantics with approved 2× and 4× result-width ratios. Every instruction produces its result within one 512-bit architectural destination register. Legal format combinations require explicit Numeric Operation Profile authority. Widening multiply-accumulate and multi-register results remain excluded.

SV-038 establishes semantic approval only. It does not authorize opcode allocation, binary encoding, RTL implementation, RTL qualification, physical implementation or synthesis.

SV-025 has received semantic approval and is integrated into Section 16.9. Its approval closes the initial semantic definition of VAND, VOR, VXOR, and VNOT as element-wise vector logical and bitwise operations.

SV-026 has received explicit semantic approval and is integrated into Section 16.19. Its approval closes the initial semantic definition of VSHL, VSHR, and VSAR as element-wise vector shift operations using per-element shift amounts supplied by a second vector source.

SV-027 has received explicit semantic approval and is integrated into Section 16.20. Its approval closes the initial semantic definition of VROL and VROR as element-wise vector rotate operations using per-element rotation amounts supplied by a second vector source.

SV-027 does not complete W1. Remaining vector architectural questions and applicable dependencies must still be closed and audited before W1 can be marked COMPLETE.

SV-028 has received explicit semantic approval and is integrated into Section 16.10.18. Its approval closes the initial semantic definition of VPERM as an indexed intra-vector permutation operation using unsigned 8-bit indices.

SV-028 does not complete W1. Remaining vector architectural questions and applicable dependencies must still be closed and audited before W1 can be marked COMPLETE.

SV-029 has received explicit semantic approval and is integrated into Section 16.10.19. Its approval closes the initial semantic definition of VGATHER as a global indexed multi-register gather operation using independent register-selector and lane-selector vectors.

SV-029 explicitly extends the initial VGATHER requirements identified by SV-015. It establishes global register selection, dynamic source dependencies, explicit element organization, precise selector validation, optional predication, source snapshots, aliasing, destination preservation and atomic architectural commitment.

SV-029 does not modify the single-source VPERM semantics established by SV-028 and does not establish memory gathering.

SV-029 does not complete W1. Remaining vector architectural questions and applicable dependencies must still be closed and audited before W1 can be marked COMPLETE.

SV-029 establishes semantic approval only. It does not authorize opcode allocation, binary encoding, RTL implementation, RTL qualification, physical implementation, or synthesis.

SV-025, SV-026 and SV-027 establish semantic approval only. None of these decisions authorizes opcode allocation, binary encoding, RTL implementation, RTL qualification, physical implementation, or synthesis.

### 38.9.1 Purpose and Authority

This subsection establishes the Master ISA v3 Closure Register as the central coordination mechanism for completing the N200 ISA v3.0.0 architectural specification.

The Master Closure Register coordinates existing architectural decision registers and identifies cross-domain dependencies. It does not replace, duplicate, or independently approve the decisions recorded in:

- Section 18 — Scalar and Vector Instruction Decision Register.
- Section 24 — Tensor and Memory Decision Register.
- Section 32 — DMA, Control and Synchronization Decision Register.
- Section 38.2 — Encoding Decisions.

The Master Closure Register is a governance and dependency-management instrument. Individual architectural decisions remain authoritative in their respective normative sections.

No decision shall be considered APPROVED merely because its workstream or master-register entry has been completed.

### 38.9.2 Closure Workstreams

The completion of ISA v3 shall be organized into six coordinated workstreams.

| Workstream | Name | Primary scope | Governing registers |
|---|---|---|---|
| W1 | Vector Architectural Closure | Remaining vector instruction semantics and architectural state interaction | SV-010 to SV-038 and applicable existing SV entries |
| W2 | Numeric Architectural Closure | Numeric Operation Profiles, format compatibility, precision, rounding and exceptions | Numeric architecture authority and applicable ISA decisions |
| W3 | Tensor Architectural Closure | Tensor registers, operations, accumulators, concurrency, completion and recovery | TM-001 to TM-011, TM-019 and TM-020 |
| W4 | Memory and DMA Architectural Closure | Memory transactions, ordering, DMA descriptors, transfer lifecycle, synchronization and recovery | TM-012 to TM-018 and DC-001 to DC-009 |
| W5 | Control and System Architectural Closure | Control flow, execution contexts, synchronization, exceptions, interrupts, recovery and privilege | DC-010 to DC-024 |
| W6 | Integrated ISA v3 Closure | Complete instruction inventory, semantics, encoding, decoding, verification and conformance | ENC-001 to ENC-014 and GCL-001 to GCL-010 |

The workstreams are logically coordinated but are not required to execute as strictly isolated sequential projects. Work may proceed in parallel when its dependencies are satisfied.

### 38.9.3 Workstream W1 — Vector Architectural Closure

W1 shall close all remaining vector architectural questions without reopening explicitly approved decisions unless a documented contradiction or architectural defect is identified.

The following rules apply:

1. SV-010 through SV-038 retain their existing approval status and approved semantics.
2. SV-038 is approved; the next new vector decision shall use identifier SV-039.
3. New decisions shall not duplicate an existing approved decision.
4. Every new vector decision shall identify its dependencies on numeric profiles, memory behavior, architectural state, exceptions and execution ordering, where applicable.
5. Vector semantic closure shall not imply instruction encoding or RTL authorization.

**Completion criteria:**

- All mandatory vector instruction families have defined architectural semantics.
- Operand, destination, aliasing and state-preservation rules are explicit.
- VLEN, masks, tails and exception behavior are consistent.
- Memory-interacting vector operations conform to the approved memory architecture.
- Dependencies and architectural commitment are consistent with the applicable approved decisions.
- All decisions have traceable approval and normative references.

### 38.9.4 Workstream W2 — Numeric Architectural Closure

W2 shall establish the authoritative numerical behavior of every mandatory instruction and supported format combination.

The evaluation set shall retain the formats already identified in Section 38.7:

- INT8.
- INT16.
- FP8 E4M3FN.
- FP8 E5M2.
- FP16.
- BF16.
- FP32.

The workstream shall define or formally reference the applicable Numeric Operation Profiles, including:

- Supported source and destination format combinations.
- Accumulation precision and intermediate precision.
- Rounding modes and conversion behavior.
- Overflow, underflow, invalid operation and other applicable exceptions.
- Saturation and modular arithmetic behavior where applicable.
- Reproducibility and deterministic result requirements.
- Compatibility requirements for vector and tensor operations.

A format being evaluated or specified shall not imply that every operation using that format is approved.

**Completion criteria:**

- Every mandatory operation and format combination has an explicit numerical authority.
- All applicable conversions and arithmetic operations reference an approved Numeric Operation Profile.
- Vector and tensor numerical behavior is consistent with the numeric architecture specification.
- Unsupported combinations are explicitly identified.
- Independent numerical reference requirements are defined.

### 38.9.5 Workstream W3 — Tensor Architectural Closure

W3 shall close the tensor architectural model, including register state, operation semantics, accumulation, concurrency and result visibility.

The existing TM decision register remains authoritative.

Primary scope:

- TM-001 to TM-011.
- TM-019.
- TM-020.

The workstream shall establish:

1. Final tensor register semantics and architectural state.
2. Tensor descriptor representation and validation.
3. Tensor operation identity and lifecycle.
4. Final mandatory tensor instruction inventory.
5. TMMA operand, output and tile semantics.
6. Tensor accumulator architecture and numerical behavior.
7. Numeric Operation Profile mapping.
8. Operation dependencies and ordering.
9. Maximum outstanding operations and resource constraints.
10. Completion, visibility and cancellation behavior.
11. Tensor recovery and failure handling.
12. Correlation between tensor operations and memory transactions.
13. Atomicity and architectural visibility of tensor results.

The existing systolic-array and processing-element concepts remain implementation candidates. Their existence does not establish final tensor architectural approval or authorize RTL implementation.

**Completion criteria:**

- Tensor architectural registers and operation state are fully defined.
- Mandatory tensor operations have complete operand and result semantics.
- Numeric behavior is explicitly authorized.
- Concurrency, dependencies, completion and cancellation are deterministic at the architectural level.
- Memory interaction and result visibility are consistent with W4.
- Independent tensor reference-model and conformance requirements are defined.

### 38.9.6 Workstream W4 — Memory and DMA Architectural Closure

W4 shall establish the unified architectural contract for memory transactions and DMA data movement.

The existing registers remain authoritative:

- TM-012 to TM-018.
- DC-001 to DC-009.

The workstream shall close:

1. Scalar memory alignment and access requirements.
2. Vector and tensor memory interaction.
3. Canonical memory transaction representation.
4. Architectural memory ordering.
5. Fence and barrier interaction with memory transactions.
6. Atomic memory operation requirements.
7. Memory protection and fault reporting.
8. DMA register and descriptor semantics.
9. DMA transfer identity and lifecycle.
10. Partial completion and error recovery.
11. Maximum outstanding DMA transfers.
12. Ordering and visibility of DMA writes.
13. Synchronization between DMA, vector and tensor operations.
14. Transaction correlation and duplicate or uncertain completion handling.

SV-018 and SV-019 remain the approved vector semantic authorities for their respective addressing, validation, exception and recovery behavior.

The global memory transaction contract shall complement those decisions. It shall not silently redefine or contradict them.

The relationship between TM-013 and SV-018/SV-019 must be explicitly delimited: vector-specific fault and partial-completion semantics remain governed by the approved SV decisions, while TM-013 shall close any additional requirements belonging to the general memory architecture.

**Completion criteria:**

- Every memory transaction has defined identity, ordering, completion and fault behavior.
- Memory ordering and visibility rules are explicit.
- DMA descriptors, transfer identity and lifecycle are fully specified.
- Partial completion and recovery cannot produce ambiguous architectural state.
- DMA, vector and tensor interactions are consistent.
- Memory and DMA behavior is independently verifiable.

### 38.9.7 Workstream W5 — Control and System Architectural Closure

W5 shall establish the architectural control and system model.

The existing DC decision register remains authoritative for DC-010 to DC-024.

Primary scope:

- Final control instruction inventory.
- Program counter and branch semantics.
- Execution context architecture.
- Synchronization and barrier semantics.
- Dependency representation and lifetime.
- Deadlock and resource exhaustion behavior.
- Exception cause and priority.
- Precise vector exception integration.
- Asynchronous tensor and DMA failure handling.
- Interrupt sources and priority.
- Exception and interrupt return.
- Recovery, retry and cancellation.
- System privilege architecture.
- System feature discovery.

W5 shall integrate the exception and recovery behavior already approved by SV-019 without weakening its requirements.

**Completion criteria:**

- Control flow and execution contexts have complete architectural definitions.
- Synchronization and dependency lifetimes are unambiguous.
- Exception and interrupt behavior is deterministic and precise.
- Vector, tensor, memory and DMA failures are handled consistently.
- Recovery, retry, cancellation and return semantics are explicit.
- Privilege and feature-discovery requirements are defined.

### 38.9.8 Workstream W6 — Integrated ISA v3 Closure

W6 shall consolidate all approved architectural decisions into one complete and internally consistent ISA specification.

The following governance identifiers are established for cross-domain closure tracking. They do not replace ENC, SV, TM or DC identifiers.

| ID | Closure requirement | Primary dependencies |
|---|---|---|
| GCL-001 | Definitive mandatory instruction inventory | W1, W3, W4, W5 |
| GCL-002 | Complete normative semantics for every mandatory instruction | W1, W2, W3, W4, W5 |
| GCL-003 | Definitive instruction width | GCL-001, GCL-002 |
| GCL-004 | Complete binary instruction format definitions | GCL-003 |
| GCL-005 | Definitive instruction field distribution | GCL-004 |
| GCL-006 | Opcode allocation policy and allocation approval | GCL-001, GCL-004, GCL-005 |
| GCL-007 | Complete decoder contract | GCL-003, GCL-004, GCL-005, GCL-006 |
| GCL-008 | Reserved, illegal and unsupported instruction rules | GCL-001, GCL-006, GCL-007 |
| GCL-009 | Verification architecture and independent reference model | W1, W2, W3, W4, W5, GCL-001, GCL-002, GCL-007 |
| GCL-010 | Final traceability, conformance and closure audit | GCL-001 to GCL-009 |

The existing ENC-001 to ENC-014 decisions remain authoritative for their respective encoding questions. GCL entries coordinate their completion and integration; they do not create a parallel encoding register.

**Completion criteria:**

- The mandatory instruction inventory is definitive.
- Every mandatory instruction has complete approved semantics.
- Instruction width and binary formats are explicitly approved.
- Field positions and opcode allocation rules are approved.
- Decoder legality and reserved-instruction behavior are complete.
- An independent reference model and reproducible verification architecture exist.
- Traceability links requirements, decisions, instruction definitions and verification evidence.
- The complete specification passes an internal consistency and conformance audit.

### 38.9.9 Master Closure Status Register

The following table defines the initial status of each workstream.

| Workstream | Initial status | Closure condition |
|---|---|---|
| W1 — Vector | IN PROGRESS | Remaining vector semantics approved and integrated |
| W2 — Numeric | PENDING | Numeric Operation Profiles and compatibility closed |
| W3 — Tensor | PENDING | Tensor architectural contract approved |
| W4 — Memory and DMA | PENDING | Memory transaction and DMA contracts approved |
| W5 — Control and System | PENDING | Control, exception and system architecture approved |
| W6 — Integrated ISA v3 | PENDING | All GCL requirements approved and audited |

The initial status of a workstream does not override the status of any individual decision.

A workstream may be marked COMPLETE only when:

1. All applicable decisions have an explicit status.
2. All mandatory decisions have received the required architectural approval.
3. Normative text has been integrated into the appropriate sections.
4. Cross-references and dependencies have been checked.
5. No unresolved contradiction remains within its scope.
6. The resulting document revision has been retrieved and verified.

### 38.9.10 Dependency and Execution Rules

The following dependency rules are mandatory:

1. Numeric architectural closure shall precede final approval of every dependent numerical operation and format combination.
2. Vector semantic closure shall preserve the approved semantics of SV-010 through SV-032. Subsequent vector decisions shall maintain compatibility with these approved architectural contracts unless a documented contradiction or architectural defect is formally reviewed through the applicable decision process.
3. Tensor closure shall use approved numeric and memory contracts.
4. DMA closure shall be consistent with memory ordering, transaction identity and system recovery.
5. Control and system closure shall integrate vector, tensor, memory and DMA exception behavior.
6. Final encoding approval shall depend on a sufficiently complete and approved mandatory instruction inventory and its semantics.
7. Decoder approval shall depend on approved instruction formats, fields and opcode allocation policy.
8. Final conformance approval shall depend on the complete specification and reproducible verification evidence.

A dependency may be satisfied by an already approved decision. It shall not be reopened solely because a later workstream references it.

If a genuine contradiction is discovered, the affected decision shall be identified and reviewed through its original decision register. The Master Closure Register shall record the impact without silently changing the approved decision.

### 38.9.11 Approval and Implementation Separation

Completion of the six workstreams establishes architectural and specification maturity only.

The following milestones are independent and shall not be conflated:

- Architectural decision approval.
- Normative specification approval.
- Encoding approval.
- RTL implementation authorization.
- RTL implementation.
- RTL qualification.
- Reproducible implementation verification.
- Physical design authorization.
- Synthesis authorization.
- Frequency achievement.

Completion of W1 through W6 does not automatically authorize RTL implementation, synthesis or physical design.

Synthesis Authorization remains:

`NOT APPROVED`

The 300 MHz target remains:

`NOT YET ACHIEVED`

Any future RTL or synthesis activity requires the applicable qualification gates and explicit authorization from the architectural authority.

### 38.9.12 Change Control and Traceability

Every change to this Master Closure Register shall preserve:

- Stable identifiers.
- Existing decision history.
- The authoritative decision register for each requirement.
- Explicit dependencies.
- Approval evidence.
- Normative section references.
- The specification revision in which the change was integrated.

No approved decision shall be deleted, silently reclassified or replaced.

A change affecting an approved decision requires an explicit review and documented authorization.

The Master Closure Register shall be audited whenever a workstream changes status and during the final ISA v3 closure audit.

---

# 39. Normative Specification Approval Process

## 39.1 Purpose

The completion of all six document parts establishes a complete proposed ISA architecture document.

It does not automatically establish normative approval.

Normative approval requires explicit closure of the applicable architectural and technical decisions.

## 39.2 Approval Gates

The ISA v3.0.0 approval process must pass the following gates.

### Gate 0 — Document Integrity

Requirements:

- All six parts integrated into one file.
- Correct section numbering.
- No missing sections.
- No duplicated or contradictory section identifiers.
- Consistent document version.
- Correct status declarations.
- Valid references to governing documents.
- Complete ending marker.

### Gate 1 — Architectural Consistency

Requirements:

- Consistency with Level 1 requirements.
- Consistency with Level 2 master architecture.
- Consistency with numeric architecture.
- Consistency with vector architecture.
- Consistency with tensor architecture.
- Consistency with memory and DMA architecture.
- No unresolved authority conflicts.
- No historical specification treated as normative.

### Gate 2 — Encoding Closure

Requirements:

- Instruction width approved.
- Instruction formats approved.
- Field layouts approved.
- Opcode allocation policy approved.
- Decoder contract approved.
- Instruction legality rules approved.
- Fetch and instruction-boundary behavior approved.
- Reserved encoding behavior approved.

### Gate 3 — Semantic Closure

Requirements:

- All mandatory scalar instruction semantics approved.
- All mandatory vector instruction semantics approved.
- Numeric behavior approved.
- Tensor operation semantics approved.
- Memory ordering approved.
- DMA transfer semantics approved.
- Synchronization semantics approved.
- Exception and recovery semantics approved.

### Gate 4 — Verification Architecture Approval

Requirements:

- Instruction verification strategy approved.
- Independent reference model strategy approved.
- Conformance requirements approved.
- Test traceability established.
- Required boundary and exception tests defined.
- Full-width vector verification defined.
- Tensor and DMA functional verification defined.

### Gate 5 — Normative Specification Approval

Requirements:

- All mandatory decisions closed.
- All architectural conflicts resolved.
- Required subsystem specifications aligned.
- Approval authority documented.
- Final specification revision identified.
- Normative status explicitly authorized.

Passing Gate 5 establishes an approved architectural specification.

It does not automatically authorize synthesis or establish physical implementation success.

## 39.3 Implementation Authorization

RTL implementation must follow the approved ISA and applicable subsystem specifications.

Implementation authorization must identify:

- Approved specification revisions.
- Authorized implementation scope.
- Required interfaces.
- Verification obligations.
- Acceptance criteria.

A proposed instruction must not be implemented as an architectural requirement without approval.

## 39.4 Synthesis Authorization

Synthesis remains a separate authorization decision.

This ISA document does not authorize:

- RTL synthesis.
- Physical design.
- Timing closure claims.
- Area qualification.
- Power qualification.
- Tape-out preparation.

Synthesis may only proceed after the separate qualification process is completed and explicit authorization is granted.

## 39.5 Frequency Target

The N200 architectural design target remains 300 MHz.

This target is not a demonstrated result.

Any claim of achieved frequency must be supported by reproducible implementation and timing evidence under the approved methodology.

---

# 40. Change Control and Versioning

## 40.1 Specification Changes

All changes to the ISA must be controlled and traceable.

A change must identify:

1. Changed section.
2. Reason for change.
3. Affected instructions.
4. Affected architectural state.
5. Compatibility implications.
6. Verification impact.
7. Related subsystem specifications.
8. Approval status.

Changes that alter architectural behavior must not be treated as editorial modifications.

## 40.2 Versioning Policy

The following versioning policy is proposed:

- Major version: incompatible architectural changes.
- Minor version: compatible architectural extensions.
- Patch version: corrections that do not change approved architectural behavior.

The document revision and ISA architectural version must remain separately identifiable.

A document revision does not automatically change the ISA version.

## 40.3 Instruction Lifecycle

Each instruction must have a controlled lifecycle:

1. Proposed.
2. Reviewed.
3. Approved.
4. Assigned an encoding.
5. Implemented.
6. Verified.
7. Released.
8. Deprecated, if applicable.

An instruction may not skip architectural approval.

An instruction that has been implemented but not verified must not be described as conformant.

## 40.4 Encoding Stability

Once a normative ISA release assigns instruction encodings, those encodings must be treated as part of the architectural compatibility contract.

Changes to an approved encoding require explicit compatibility analysis and version governance.

Historical ISA v2.0.0 encodings do not automatically receive this protection under ISA v3.

---

# 41. Implementation Readiness and Qualification

## 41.1 Readiness Conditions

The N200 ISA may be considered ready for implementation qualification only when:

- Normative approval is complete.
- Instruction encodings are closed.
- Mandatory instruction semantics are complete.
- Numeric profiles are approved.
- Register interfaces are defined.
- Memory transaction semantics are defined.
- DMA descriptor and transfer semantics are defined.
- Tensor operation contracts are defined.
- Synchronization and exception models are defined.
- Verification architecture is approved.

## 41.2 Implementation Evidence

Implementation evidence must include:

- Source revision.
- Build configuration.
- Toolchain versions.
- Reproducible build procedure.
- Testbench revision.
- Test execution logs.
- Reference model revision.
- Coverage results.
- Known limitations.
- Failure records.
- Qualification report.

Evidence must be sufficient for an independent reviewer to reproduce the claimed result.

## 41.3 No False Completion Claims

The following claims must not be made without supporting evidence:

- Full 512-bit vector compliance.
- Complete tensor execution.
- Functional DMA data movement.
- Complete memory subsystem.
- Full ISA v3.0.0 support.
- Verified concurrency.
- Precise exception handling.
- 300 MHz achieved.
- Synthesis qualified.

A declared interface or planned capability is not implementation evidence.

---

# 42. Final Architectural Scope

## 42.1 ISA Domains

The N200 ISA v3.0.0 architecture covers the following conceptual domains:

1. Scalar.
2. Vector.
3. Tensor.
4. Memory.
5. DMA.
6. Control.
7. Synchronization.
8. Exception and interrupt handling.
9. System operations.
10. Future extensions.

These domains describe architectural responsibilities.

They do not determine binary instruction format identifiers or opcode values.

## 42.2 Cross-Domain Architecture

The ISA must provide consistent interaction across all domains.

The architecture must define:

- Shared architectural state.
- Register access rules.
- Operand dependencies.
- Memory access.
- Transaction identity.
- Completion and visibility.
- Error propagation.
- Execution ordering.
- Recovery semantics.

No subsystem may introduce an incompatible architectural contract.

## 42.3 AI-Native Execution Objective

The N200 ISA is intended to support AI-native execution through coordinated scalar, vector, tensor, memory, DMA, and synchronization capabilities.

AI-native execution must be grounded in explicit architectural behavior.

It must not depend on undocumented assumptions about a particular runtime, scheduler, or physical implementation.

The ISA provides the architectural foundation upon which the runtime and execution environment may build higher-level AI-native functionality.

---

# 43. Final Document Status

**Document:** N200 ISA v3.0.0 Specification  
**Document path:** `Docs/architecture/N200_ISA_V3_SPECIFICATION.md`  
**Document version:** 0.19.0  
**ISA version:** 3.0.0  
**Parts:** 6 of 6  
**Status:** PROPOSED — ARCHITECTURAL BASELINE; ENCODING AND SEMANTIC CLOSURE PENDING

## 43.1 Scope Completed

The proposed document establishes:

- Architectural principles.
- Register model.
- VLEN architecture.
- Data representation references.
- Instruction encoding architecture.
- Scalar instruction inventory.
- Vector instruction inventory.
- Tensor instruction inventory.
- Memory instruction inventory.
- DMA instruction inventory.
- Control instruction inventory.
- Synchronization architecture.
- Exception and interrupt architecture.
- Verification requirements.
- Conformance architecture.
- Traceability.
- Decision registers.
- Normative approval gates.
- Version and change control.
- Implementation qualification requirements.

## 43.2 Pending Decisions and Explicitly Approved Decisions

The document does not claim that all architectural decisions are closed.

The following remain subject to review and approval:

- Instruction width and binary encoding.
- Opcode allocation.
- Final instruction inventory.
- Complete instruction semantics.
- Numeric format approval.
- Tensor register semantics.
- DMA register and descriptor semantics.
- Memory transaction model.
- Memory ordering.
- Concurrency limits and operation identifiers.
- Exception and interrupt details.
- Privilege and execution-context architecture.

The following vector decisions have received explicit approval:

- SV-010: Explicit per-instruction mask selection, including explicit mask-register selection, predication behavior, and architectural mask interaction.

- SV-011: VLEN modification mechanism, including the architectural mechanism for modifying vector length.

- SV-012: VLEN overflow and capacity exception behavior, including invalid vector-length handling and architectural capacity constraints.

- SV-013: Vector tail handling, including tail-undisturbed behavior and preservation of inactive vector elements.

- SV-014: Vector comparison and mask-result semantics, including comparison behavior, mask destination updates, and architectural state preservation.

- SV-015: Vector permutation and rearrangement operation requirements, including VPERM, VGATHER, VSLIDEUP, VSLIDEDOWN, VCOMPRESS, and VEXPAND.

- SV-016: Vector reduction ordering and precision, including ascending logical lane evaluation order, deterministic architectural results independent of physical execution parallelism, numeric operation profile authority, precision and rounding behavior, exception handling, explicit scalar destination commitment, VLEN and mask interaction, tail handling, and empty-reduction identities for ADD, MUL, AND, OR, and XOR.

- SV-017: Vector widening and narrowing conversion semantics, including explicit 2× and 4× conversion ratios, segment selection, integer widening and narrowing modes, floating-point conversion authority, Numeric Operation Profile requirements, mask and VLEN interaction, tail preservation, atomic destination updates, and precise exception requirements.

- SV-018: Vector memory operation semantics, including unified addressing, contiguous and strided addressing, indexed and gather/scatter operations, capacity validation, complete address-range validation, alignment behavior, store collision detection, mask and tail interaction, fault priority, transaction identity, element atomicity, and load destination commit.

- SV-019: Vector exception and recovery semantics, including precise architectural state, deterministic lane fault selection, atomic register destination commit, vector store partial completion, 64-bit completed-lane tracking, restart context preservation, recovery, retry, and abandon semantics.

- SV-020: Scalar/vector dependency and ordering closure, including RAW, WAR, and WAW dependencies, independent architectural register namespaces, scalar-to-vector and vector-to-scalar dependencies, VLEN and mask ordering, vector destination preservation, memory-to-vector and vector-to-memory data dependencies, architectural commitment, exception interaction, and implementation-independent concurrency.

- SV-021: Vector selection semantics, including two vector sources, explicit MRF selector M0–M7, selector polarity, element-level selection, bit-preserving behavior, VLEN and tail interaction, distinction from execution predication, register aliasing, precise destination commitment, and implementation-independent execution.

- SV-022: Vector activation function inventory and numerical semantics, including ReLU, ReLU6, Sigmoid, Tanh, and GELU; element-wise execution; approved floating-point format combinations subject to Numeric Operation Profiles; VLEN and mask interaction; tail preservation; register aliasing; precise destination commitment; numerical reproducibility; independent reference-model requirements; and mandatory conformance verification.

- SV-023: Architectural mask manipulation instruction semantics, including MASK AND, MASK OR, MASK XOR, MASK NOT, and MASK COPY; complete 64-bit operations independent of VLEN; source/destination aliasing; pre-instruction source snapshots; atomic destination commitment; no execution predication; exception preservation; RAW, WAR, and WAW dependency ordering; deterministic execution; and mandatory independent reference-model verification.

- SV-024: VSHUFFLE semantic closure, including three explicitly approved initial patterns: INTERLEAVE, DEINTERLEAVE, and REVERSE. VSHUFFLE operates within one 512-bit vector register, using one source vector register and one destination vector register. PATTERN and GROUP_SIZE are explicit instruction parameters. Approved GROUP_SIZE values are 2, 4, 8, 16, and 32. INTERLEAVE and DEINTERLEAVE operate on independent blocks of 2G elements, while REVERSE operates on independent blocks of G elements. Blocks begin at logical lane zero, are complete and non-overlapping, and do not exchange elements across block boundaries. VLEN must be divisible by the applicable block size. VLEN equal to zero is a valid no-op. Incomplete blocks raise a Vector Configuration Exception before destination modification. Optional explicit predication follows SV-010 and controls destination writes only. Mask-disabled destination elements and tails remain undisturbed. Source elements are read according to the selected transformation independently of destination mask write permissions. Element transfers preserve all bits and perform no numeric conversion or arithmetic. Source/destination aliasing is permitted. Successful destination commitment is atomic. Exceptions prevent destination writeback and follow the exception and recovery architecture established by SV-019. The approval closes the initial VSHUFFLE semantic definition without establishing binary encoding, opcode allocation, RTL implementation, or synthesis authorization.

- SV-025: Vector logical and bitwise operation semantics for VAND, VOR, VXOR, and VNOT. All four operations execute independently per logical element within the 512-bit vector register architecture. The selected element width determines lane organization and capacity. VAND, VOR, and VXOR operate on corresponding elements from two source vectors; VNOT operates on one source vector. Operations are bit-level only and perform no arithmetic, numeric conversion, rounding, saturation, or normalization. Explicit predication follows SV-010, VLEN behavior follows SV-011 and SV-012, and tail elements remain undisturbed according to SV-013. Source/destination aliasing is permitted with pre-instruction source snapshots. Destination commitment is atomic, and exceptions preserve the previous destination state under SV-019. Execution is deterministic and independent of physical scheduling or datapath segmentation. This approval does not allocate opcodes or binary encodings and does not authorize RTL implementation, RTL qualification, physical implementation, or synthesis.

- SV-026: Vector shift operation semantics for VSHL, VSHR, and VSAR. The three operations execute independently per logical element using VA as the source data vector and VB as the per-element shift amount vector. Shift amounts are interpreted as unsigned values, without modulo reduction by element width. VSHL performs logical left shift, VSHR performs logical right shift, and VSAR performs arithmetic right shift using two's-complement sign interpretation. For shift amounts equal to or greater than the element width, VSHL and VSHR produce zero, while VSAR produces sign fill. Initial supported integer formats are INT8 and INT16, subject to the applicable architectural format inventory and its formal approval. VLEN, explicit predication, tail preservation, aliasing, source snapshots, atomic destination commitment, exception preservation, and dependency ordering follow the applicable approved architectural decisions. This approval does not establish scalar shift semantics, floating-point shifts, rotate operations, full-register shifts, opcode allocation, binary encoding, RTL implementation, RTL qualification, physical implementation, or synthesis authorization.

- SV-027: Vector rotate operation semantics for VROL and VROR. Both operations execute independently per logical element using VA as the source data vector and VB as the per-element rotation amount vector. Rotation amounts are interpreted as unsigned values and reduced modulo the selected element width. VROL rotates bits toward more significant positions with wraparound through the least significant positions; VROR rotates bits toward less significant positions with wraparound through the most significant positions. Initial supported integer formats are INT8 and INT16, subject to the applicable architectural format inventory and its formal approval. VLEN, explicit predication, tail preservation, aliasing, source snapshots, atomic destination commitment, exception preservation, and dependency ordering follow the applicable approved architectural decisions. This approval does not establish scalar rotate semantics, floating-point rotations, cross-element or full-register rotations, multi-register rotations, opcode allocation, binary encoding, RTL implementation, RTL qualification, physical implementation, or synthesis authorization.

- SV-028: VPERM indexed vector permutation semantics. VPERM uses VA as its data source, VB as an independent unsigned 8-bit index vector, and VD as its destination. Each active, execution-enabled destination lane selects the source element identified by its corresponding index. Indices must identify active source lanes within VLEN; invalid evaluated indices generate a precise Vector Index Exception without partial destination commitment. Duplicate, omitted, and non-monotonic source indices are permitted. The index organization is independent of the selected data element width. Explicit predication, VLEN, capacity validation, tail preservation, source snapshots, register aliasing, atomic destination commitment, precise exception recovery, and deterministic execution follow the approved architectural contracts. This approval does not establish VGATHER, VSLIDEUP, VSLIDEDOWN, VCOMPRESS, VEXPAND, memory gathering, multi-register permutation, opcode allocation, binary encoding, RTL implementation, RTL qualification, physical implementation, or synthesis authorization.

- SV-029: VGATHER global indexed multi-register gather semantics. VGATHER selects data elements from any architectural vector register V0–V31 using independent 512-bit register-selector and lane-selector vectors, each containing 64 unsigned 8-bit selectors. The operation uses an explicit element organization selector independent of arithmetic Numeric Operation Profiles and performs bit-preserving register-to-register transfers without numeric conversion. It supports optional explicit predication through M0–M7, VLEN and physical-capacity validation, tail and disabled-lane preservation, deterministic lane-major selector validation, precise exceptions, dynamic source-register dependencies, source snapshots, register aliasing, conditional destination read dependencies, atomic destination commitment, and implementation-independent concurrency. It is explicitly distinct from memory gathering and does not modify VPERM semantics established by SV-028.

- SV-030: VSLIDEUP and VSLIDEDOWN semantic closure, including unsigned scalar displacement interpretation, explicit element organization, logical element mapping, destination-only predication, selective source reads, destination preservation, no-op priority, coherent operand snapshots, RAW/WAR/WAW dependency behavior, atomic destination commitment, deterministic execution, exception handling, concurrency isolation, and implementation-independent architectural behavior.

- SV-031: VCOMPRESS and VEXPAND semantic closure, including explicit selection-mask interpretation, ordered source compaction and destination expansion, selection cardinality, VLEN and tail behavior, selective source and destination accesses, architectural dependency rules, source/destination aliasing, coherent operand snapshots, atomic destination commitment, precise exception behavior, concurrency isolation, deterministic execution, and architectural state preservation. The selection mask is an operation operand and does not establish independent execution predication.

- SV-032: Initial mandatory vector arithmetic operation inventory, establishing VADD, VSUB, VMUL and VMAC as required initial operations. Its original deferred candidates included VDIV, VMIN, VMAX, VNEG, VABS and VFMA. Subsequent decisions SV-036 and SV-037 promoted VDIV, VNEG and VABS, respectively, to mandatory status. The current deferred candidates are VMIN, VMAX and VFMA. VMAC retains an independent architectural identity. Numeric format compatibility and floating-point operation profiles remain subject to SV-008 and SV-009. This approval establishes operation inventory only and does not authorize opcode allocation, binary encoding, RTL implementation, RTL qualification, physical implementation or synthesis.

- SV-033: Vector arithmetic execution semantics for VADD, VSUB, VMUL and VMAC, including logical element correspondence, VLEN interaction, explicit predication, tail preservation, coherent operand snapshots, register aliasing, VMAC accumulation using the pre-instruction destination value, atomic destination commitment, dependencies, exception behavior, concurrency and determinism. VMAC retains its independent architectural identity. Numeric formats, precision, overflow, saturation, rounding and numerical exception behavior remain subject to SV-008, SV-009 and the applicable Numeric Operation Profiles. This approval establishes semantic execution requirements only and does not authorize opcode allocation, binary encoding, RTL implementation, RTL qualification, physical implementation or synthesis.

- SV-034: Vector minimum and maximum operation semantics for VMIN and VMAX, including element-wise execution, signed and unsigned integer comparison, floating-point numeric authority, selected operand preservation, VLEN, explicit predication, tail preservation, coherent operand snapshots, register aliasing, atomic destination commitment, precise exception behavior, dependencies, concurrency, deterministic execution and mandatory independent verification. Floating-point behavior remains subject to SV-008, SV-009 and the applicable Numeric Operation Profiles. This approval establishes semantic execution requirements only and does not authorize opcode allocation, binary encoding, RTL implementation, RTL qualification, physical implementation or synthesis.

- SV-035: Mixed-width vector operation semantics, including VLEN interpretation, effective operation capacity, logical lane domains, mixed-width operand correspondence, physical lane separation, mask and tail interaction, configuration validation, operand snapshots, destination commitment, dependencies, concurrency, determinism and mandatory independent verification. This approval establishes semantic approval only and does not authorize opcode allocation, binary encoding, RTL implementation, RTL qualification, physical implementation or synthesis.

- SV-036: Vector division operation semantics for mandatory element-wise VDIV, including operand correspondence, numeric-profile authority, VLEN, masks, tails, aliasing, dependencies, exception determinism, atomic destination commitment, concurrency and verification. This approval establishes semantic approval only and does not authorize opcode allocation, binary encoding, RTL implementation, RTL qualification, physical implementation or synthesis.

- SV-037: Vector unary arithmetic semantics for mandatory VNEG and VABS, including integer and floating-point numeric-profile authority, VLEN, masks, tails, operand snapshots, aliasing, dependencies, exceptions, atomic destination commitment, concurrency, determinism and mandatory verification. This approval establishes semantic approval only and does not authorize opcode allocation, binary encoding, RTL implementation, RTL qualification, physical implementation or synthesis.

- SV-038: Widening vector arithmetic semantics, establishing mandatory widening addition, widening subtraction and widening multiplication, with explicit 2× and 4× result-width ratios; one architectural 512-bit destination register per instruction; Numeric Operation Profile authority for legal format combinations and numerical behavior; effective operation capacity; VLEN, mask and tail interaction; source snapshots; register aliasing; atomic destination commitment; precise exceptions; dependency ordering; concurrency; determinism; and mandatory independent verification. Widening multiply-accumulate and multi-register or extended-width results remain excluded. This approval establishes semantic approval only and does not authorize opcode allocation, binary encoding, RTL implementation, RTL qualification, physical implementation or synthesis.

Approval of SV-010 through SV-038 establishes semantic approval only. Retain the existing restrictions on binary encoding, opcode allocation, RTL implementation, RTL qualification, implementation verification, physical implementation and synthesis authorization.

SV-015 approval establishes the initial architectural requirements for VPERM, VGATHER, VSLIDEUP, VSLIDEDOWN, VCOMPRESS, and VEXPAND.

SV-015 does not establish opcode allocation, binary encoding, RTL implementation, or implementation verification.

SV-024 closes the semantic definition of the initial VSHUFFLE operation patterns. VSHUFFLE is no longer classified as a candidate awaiting semantic closure.

SV-024 does not establish opcode allocation, binary encoding, RTL implementation, RTL qualification, implementation verification, physical implementation, or synthesis authorization.

SV-017 establishes explicit 2× and 4× conversion ratios, segment selection, integer widening and narrowing modes, floating-point conversion authority, mask and VLEN behavior, atomic destination updates, and precise exception requirements.

SV-017 does not approve every possible source/destination format combination. Each conversion combination requires an explicitly approved Numeric Operation Profile.

SV-017 does not establish widening arithmetic semantics, multi-register conversion results, opcode allocation, binary encoding, RTL implementation, or implementation verification.

SV-030 closes the initial semantic definition of VSLIDEUP and VSLIDEDOWN. It does not modify the previously approved VPERM or VGATHER contracts.

SV-030 does not establish opcode allocation, binary encoding, RTL implementation, RTL qualification, implementation verification, physical implementation, or synthesis authorization.

SV-031 closes the initial semantic definition of VCOMPRESS and VEXPAND. It does not modify the previously approved semantics of VPERM, VGATHER, VSLIDEUP, or VSLIDEDOWN.

SV-031 does not establish opcode allocation, binary encoding, RTL implementation, RTL qualification, implementation verification, physical implementation, or synthesis authorization.

## 43.3 Implementation Status

This document does not certify the existing RTL implementation.

It does not establish:

- Complete 512-bit vector execution.
- Fully functional tensor execution.
- Functional DMA data movement.
- Complete memory transaction support.
- Full ISA v3.0.0 implementation.
- Full architectural conformance.

These capabilities require separate implementation and verification evidence.

## 43.4 Authorization Status

**Normative approval:** PENDING  
**RTL implementation qualification:** PENDING  
**Synthesis authorization:** NOT APPROVED  
**300 MHz target:** NOT YET ACHIEVED

No synthesis or physical-design authorization is granted by completion of this document.

## 43.5 Final Document Marker

**END OF N200 ISA v3.0.0 SPECIFICATION — VERSION 0.19.0 — PROPOSED BASELINE**
