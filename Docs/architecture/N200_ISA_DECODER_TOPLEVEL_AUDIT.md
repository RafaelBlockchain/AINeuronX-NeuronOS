N200 ISA, DECODER AND TOP-LEVEL ARCHITECTURE AUDIT

Document ID: N200-ISA-DECODER-AUDIT-001
Version: 1.0.0
Status: STATIC SOURCE AUDIT — INTEGRATION NOT VERIFIED
Repository: RafaelBlockchain/AINeuronX-NeuronOS
Branch: main
Audited Commit: 711166417c9f727f06ec9719c6eb5d6c847a5396
Target Architecture: N200 AI-NATIVE — Full 512-bit execution
Future ISA Baseline: N200 ISA v3.0.0
Frequency Objective: 300 MHz — NOT YET VERIFIED
Synthesis Authorization: NOT APPROVED

---

1. PURPOSE

This report documents the first deep architectural review of the N200 ISA, decoder, core, and top-level RTL hierarchy.

The objective is to identify:

- Existing instruction architecture definitions.
- Decoder implementation and structural validation.
- Conflicting instruction representations.
- Top-level integration candidates.
- Interface incompatibilities.
- Missing architectural execution connections.
- Required changes before ISA v3.0.0 implementation.

This is a static source inspection.

It does not claim successful full-repository compilation, formal verification, or physical implementation.

2. SOURCE FILES REVIEWED

File| Source SHA| Lines
src/isa/ax_isa_defs.sv| 9d854ebfc0f5fe9a7ae45bfa4250d38fab19bc06| 809
src/isa/ax_instruction.sv| 0b2291d9aa14532e674342f271edccc0d8beef7a| 34
RTL/decoder/isa_decoder.sv| 9ce69489f7283b1fa4f89d4872095ad7a9738647| 61
RTL/decoder/opcode_decode.sv| c51fe28b8c6336e433bec91429b29842898db3e4| 26
RTL/top/tile_top.sv| c040d9a06a5759771552530f1a23d46a88ed06e0| 98
src/top/AINeuronX_N200_TOP.sv| 216cf9c359e1bf33ad07cde1905216337880dd1f| 40
src/top/AINeuronX_N200_8x8_TOP.sv| e05563e1159396e98ccbbfa8b32ca5bbdfed76e5| 40
src/core_compute/N200_Top.sv| e02e088f50191d32e3a3215628fb9a1571c2c38d| 173
src/core_compute/Tile_Core.sv| bf3e1e683aaa8a769b1eaa4269ee2a2faa2346fb| 109
src/core_compute/Tile_Core_Compute.sv| 4deadf030af3a4db5e449c22b72d8f2d02d5f1b8| 165
src/core/AINeuronX_N200_CORE.sv| 5dc9241322bf307f3e581f95f273c5855a6a5501| 39
Docs/architecture/N200_ISA_SPEC.md| c4d4dc5f4fdeeb9e1b9b9bddba4cfd8e78535566| 613

Additional top-level candidates inspected:

- src/top/soc_top.sv
- src/tiles/tile_top.sv
- src/tiles/AINeuronX_TILE.sv
- src/tiles/AINeuronX_TILE_XY.sv
- RTL/top/aineuronx_top.sv
- RTL/aineuronx.sv
- RTL/aineuronx_core.sv
- RTL/compute/compute_top.sv

3. ISA DEFINITION AUDIT

3.1 ax_isa_defs.sv

The file defines package:

"ax_isa_pkg"

It contains:

- 32-bit instruction width.
- Domain and opcode fields.
- Five-bit register identifiers.
- R, M, and S instruction formats.
- Scalar, vector, tensor, DMA, and synchronization domains.
- DType definitions.
- Vector register architectural dimensions.
- VLEN definitions.
- Mask register architectural dimensions.
- Opcode allocations.
- Domain and opcode validation functions.
- Instruction-format selection.
- Structural instruction legality validation.

Initial classification:

PARTIAL — REUSABLE ARCHITECTURAL REFERENCE

The package is a useful source for the v2.0.0 historical baseline.

It is not a complete v3.0.0 architecture implementation.

3.2 Current numeric formats

The inspected package defines five numeric formats:

- INT8
- INT16
- FP8
- FP16
- FP32

FP8 includes E4M3FN and E5M2 subtype selection.

The future v3.0.0 numeric-format architecture must be explicitly finalized rather than inferred from historical definitions.

3.3 Vector architecture definitions

The package declares:

- 32 vector registers.
- 512 bits per vector register.
- 64 bytes per vector register.
- 8 mask registers.
- 64 bits per mask register.
- VLEN width of 7 bits.
- VLEN range of 0–64.

These definitions are architectural declarations.

They do not demonstrate physical RTL register storage or full-width datapath execution.

3.4 Missing architectural access mechanisms

The v2.0.0 package explicitly states that dedicated VLEN and mask-control instruction encodings are not allocated.

The ISA specification mentions scalar-control modification of VLEN, but a complete operational mechanism must be defined.

Required v3.0.0 work:

1. Define VLEN read/write behavior.
2. Define mask register access.
3. Define reset and state-preservation rules.
4. Define exception behavior.
5. Define instruction or control mechanisms.
6. Define compiler and emulator semantics.
7. Define dedicated conformance tests.

No undocumented opcode may be introduced during implementation.

4. DUPLICATE INSTRUCTION REPRESENTATIONS

4.1 ax_instruction.sv

The file declares:

"ax_instr_t"

It is identified as N200 ISA v1.

It independently defines field extraction functions.

4.2 ax_isa_defs.sv

The package defines the v2.0.0 instruction architecture and its own field extraction functions.

4.3 Audit conclusion

Two representations exist:

- Historical v1 instruction structure.
- v2.0.0 architectural package.

The v3.0.0 redesign must establish one authoritative machine-readable ISA definition.

The old representation must be preserved as historical evidence until its dependencies have been identified.

Disposition:

REDESIGN / LEGACY DEPENDENCY REVIEW

5. DECODER AUDIT

5.1 isa_decoder.sv

The decoder exposes:

- instr: 32 bits.
- domain: 4 bits.
- opcode: 6 bits.
- dst: 5 bits.
- src0: 5 bits.
- src1: 5 bits.
- flags: 7 bits.
- imm: 12 bits.
- illegal_instr: 1 bit.

It imports "ax_isa_pkg".

It extracts the instruction fields and calls:

"is_legal_instruction(instr)"

Initial classification:

PARTIAL — REUSABLE DECODER CANDIDATE

The module has a useful structural validation foundation.

It is not yet integrated into a verified execution pipeline.

5.2 opcode_decode.sv

The module uses a four-bit input named "class".

It recognizes:

- Scalar.
- Vector.
- Tensor.
- DMA.

It does not recognize the synchronization domain.

It also does not perform the complete opcode legality validation already available in the ISA package.

Initial classification:

LEGACY / REDUNDANT DECODER CANDIDATE

The future design should avoid maintaining two competing sources of domain legality.

5.3 Decoder architecture recommendation

The canonical decoder should:

1. Extract instruction fields.
2. Identify the architectural domain.
3. Identify the opcode.
4. Determine instruction format.
5. Validate structural legality.
6. Produce a stable decoded instruction record.
7. Generate exception information.
8. Expose control information to issue and execution.
9. Preserve source register identifiers.
10. Preserve destination register identifiers.
11. Distinguish register classes.
12. Avoid implementing runtime execution semantics inside the structural decoder.

The exact interface must be frozen against ISA v3.0.0.

6. CONFIRMED TOP-LEVEL INTERFACE INCOMPATIBILITY

6.1 RTL/top/tile_top.sv

The existing tile top connects to "isa_decoder" using:

- ".class"
- ".opcode"
- ".dst"
- ".src0"
- ".src1"
- ".imm"

However, the inspected "isa_decoder" exposes:

- ".domain"
- ".opcode"
- ".dst"
- ".src0"
- ".src1"
- ".flags"
- ".imm"
- ".illegal_instr"

The top-level also declares four-bit destination and source signals, while the decoder exposes five-bit register indices.

The "class" port does not exist in the inspected decoder definition.

The top-level therefore contains a statically identifiable port and width incompatibility.

This is a source-level finding. A complete compiler/elaboration result has not been produced in this audit.

6.2 Additional issue

"opcode_decode" receives the obsolete "class" signal and provides only four domain classifications.

This creates an unnecessary parallel decoding path.

6.3 Required action

Do not patch the existing connection in isolation.

The complete tile instruction interface must be redesigned against the finalized v3.0.0 decoded-instruction contract.

7. TOP-LEVEL ARCHITECTURE AUDIT

7.1 src/top/AINeuronX_N200_TOP.sv

This module instantiates:

"AINeuronX_ARRAY_32x32_NOC"

It exposes a narrow streaming interface.

It is an array-level wrapper, not a demonstrated architectural instruction-processing top.

Classification:

ARRAY INTEGRATION CANDIDATE

7.2 src/top/AINeuronX_N200_8x8_TOP.sv

This module instantiates the same array implementation with an 8×8 configuration.

Classification:

VALIDATION / ARRAY CONFIGURATION CANDIDATE

7.3 src/core_compute/N200_Top.sv

This module exposes a register-mapped 32-bit bus and instantiates "Tile_Core_Compute".

It contains:

- Two vector operands.
- Matrix A and B storage.
- Vector control.
- Tensor control.
- Result and status registers.

Its default vector width is four lanes × 16 bits.

It is not a complete instruction-fetch/decode architectural top.

Classification:

REUSABLE COMPUTE BLOCK — REDESIGN REQUIRED

7.4 src/core_compute/Tile_Core.sv

This module is a NoC traffic generator.

It does not implement architectural instruction execution.

Classification:

INTERCONNECT TEST / LEGACY CANDIDATE

7.5 src/tiles/tile_top.sv

This module integrates:

- Tile compute.
- Tile DMA.
- Scratchpad memory.

It does not expose the canonical ISA decoder interface.

Its memory data width defaults to 16 bits.

Classification:

TILE SUBSYSTEM CANDIDATE — REDESIGN REQUIRED

7.6 src/top/soc_top.sv

The module instantiates a mesh NoC.

It does not instantiate the complete N200 core or instruction-processing hierarchy.

Classification:

INCOMPLETE SYSTEM WRAPPER

7.7 RTL/top/aineuronx_top.sv

The module instantiates tensor, vector, and control tiles with a NoC.

It does not establish the complete canonical N200 instruction execution path.

Classification:

LEGACY SYSTEM INTEGRATION CANDIDATE

8. CRITICAL ARCHITECTURAL GAP

The inspected sources do not demonstrate a single integrated hierarchy implementing:

"Instruction Fetch → Decode → Register Files → Issue → Execute → Memory → Writeback → Retire"

The existing modules implement portions of this architecture in separate trees.

The redesign must establish one authoritative path.

9. PROPOSED CANONICAL HIERARCHY

The following is a proposed architectural target, not a claim about existing RTL.

N200_Top
|
+-- Instruction Frontend
|   +-- Instruction Fetch
|   +-- Instruction Buffer
|   +-- ISA v3.0 Decoder
|
+-- Architectural State
|   +-- Scalar Register File
|   +-- Vector Register File (32 x 512-bit)
|   +-- Mask Register File (8 x 64-bit)
|   +-- VLEN State
|   +-- Tensor Descriptor Registers
|   +-- DMA Descriptor Registers
|
+-- Issue and Control
|   +-- Instruction Issue
|   +-- Dependency Tracking
|   +-- Scoreboard
|   +-- Hazard Control
|
+-- Execution
|   +-- Scalar Execution Unit
|   +-- 512-bit Vector Execution Unit
|   +-- Tensor/Systolic Execution Unit
|   +-- DMA Engine
|   +-- Synchronization Controller
|
+-- Memory Subsystem
|   +-- Vector Memory Controller
|   +-- Scratchpad
|   +-- SRAM Banking
|   +-- Global Memory Interface
|
+-- Interconnect
|   +-- Canonical NoC
|   +-- Router Hierarchy
|   +-- Tile Interfaces
|
+-- Retirement and Exceptions
    +-- Writeback
    +-- Completion
    +-- Exception Handling

The final hierarchy and module boundaries must be derived from ISA v3.0.0 and the detailed interface audit.

10. REQUIRED ACTIONS

Phase A — ISA v3.0.0 closure

1. Establish one authoritative instruction definition.
2. Finalize instruction formats.
3. Finalize domain and opcode allocation.
4. Define scalar, vector, tensor, DMA, and synchronization state.
5. Define VLEN and mask access mechanisms.
6. Define architectural exceptions.
7. Define register access and writeback behavior.
8. Publish the normative specification.

Phase B — Decoder redesign

1. Establish a canonical decoded-instruction record.
2. Remove the obsolete "class" interface.
3. Use five-bit architectural register indices.
4. Add synchronization-domain support.
5. Centralize opcode legality.
6. Define illegal-instruction and exception outputs.
7. Create instruction-level decoder tests.

Phase C — Top-level consolidation

1. Define "N200_Top" as the canonical integration top.
2. Separate array wrappers from architectural core hierarchy.
3. Define canonical tile interfaces.
4. Integrate architectural register files.
5. Integrate issue and execution control.
6. Establish memory and DMA interfaces.
7. Establish writeback and retirement behavior.

Phase D — Verification

1. Decoder legal-instruction tests.
2. Decoder illegal-instruction tests.
3. Field extraction tests.
4. Register-index boundary tests.
5. Domain and opcode coverage.
6. Instruction format coverage.
7. Top-level integration compilation.
8. Architectural execution tests.
9. Differential tests against the emulator.

11. SOURCE PRESERVATION POLICY

No source file is deleted, moved, or overwritten as part of this audit.

The following remain historical or candidate sources until dependency analysis is complete:

- src/isa/ax_instruction.sv
- src/isa/ax_isa_defs.sv
- RTL/decoder/isa_decoder.sv
- RTL/decoder/opcode_decode.sv
- RTL/top/tile_top.sv
- src/core_compute/N200_Top.sv
- src/top/AINeuronX_N200_TOP.sv
- src/top/AINeuronX_N200_8x8_TOP.sv
- src/tiles/tile_top.sv
- RTL/top/aineuronx_top.sv

12. AUDIT STATUS

Item| Status
ISA package inspection| COMPLETED
Historical instruction structure inspection| COMPLETED
Decoder inspection| COMPLETED
Opcode decoder inspection| COMPLETED
Decoder/top interface comparison| COMPLETED
Core top-level inspection| COMPLETED
Tile and SoC wrapper inspection| COMPLETED
Full compilation of all candidates| PENDING
Canonical top-level selection| PENDING
ISA v3.0.0 specification closure| PENDING
Decoder v3.0.0 implementation| PENDING
Integrated instruction execution| NOT VERIFIED
512-bit architectural execution| NOT VERIFIED
300 MHz achievement| NOT VERIFIED
Synthesis authorization| NOT APPROVED

13. FINAL STATEMENT

The N200 repository contains reusable ISA definitions, structural decoder logic, compute modules, array wrappers, and tile-level infrastructure.

However, these components do not yet form one coherent, verified architectural instruction execution hierarchy.

The most important immediate task is to establish ISA v3.0.0 as the single architectural authority and define the interfaces that every RTL subsystem must implement.

No isolated interface patch should be mistaken for architectural consolidation.

N200 ISA/DECODER AUDIT: COMPLETED — STATIC REVIEW

CANONICAL TOP-LEVEL: NOT YET ESTABLISHED

ISA v3.0.0: NOT YET IMPLEMENTED

512-BIT EXECUTION: NOT VERIFIED

300 MHz ACHIEVEMENT: NOT VERIFIED

SYNTHESIS AUTHORIZATION: NOT APPROVED

END OF DOCUMENT
