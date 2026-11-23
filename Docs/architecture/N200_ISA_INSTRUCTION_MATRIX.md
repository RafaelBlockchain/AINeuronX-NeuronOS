N200 ISA Instruction Matrix
Document: N200-ISA-MATRIX-001
Status: Working draft --- not frozen
Architecture decision: N200 uses an AINeuronX-owned ISA, designed specifically for N200.
Initial instruction width: 32 bits, candidate format pending architecture review.
Source of truth: This matrix is an inventory and reconciliation document, not yet the normative ISA specification.
1. Governing decisions
N200 has its own instruction set. It is not a derivative or compatibility implementation of CUDA, ARM, RISC-V, or another ISA.
The initial design target is a 32-bit instruction word. The final bit layout is not yet approved.
The ISA is divided into five domains: Scalar, Vector, Tensor, DMA, and Synchronization.
docs/architecture/N200_ISA_SPEC.md will become the normative source of truth once approved.
Compiler, emulator, RTL decoder, execution units, and verification tests must implement the same normative specification.
Existing source declarations are evidence of current code, not proof that an instruction is implemented or correct.
No existing encoding is selected as canonical until the architecture review resolves the incompatible formats.
2. Evidence reviewed
The following repository files were inspected for this draft:
compiler/isa_n200.py
emulator/core/isa.py
emulator/core/instruction.py
src/isa/ax_isa_defs.sv
src/isa/ax_instruction.sv
RTL/decoder/isa_decoder.sv
RTL/decoder/opcode_decode.sv
RTL/compute/vector_unit.sv
RTL/compute/tensor_unit.sv
src/core_dma/dma_engine.sv
src/core_control/tile_core_control.sv
src/core_compute/arithmetic/int16_mac.sv
src/core_compute/arithmetic/fp16_to_fp32.sv
src/core_compute/arithmetic/fp8_to_fp32.sv
src/core_compute/vector/vector_unit.sv
src/core_compute/tensor/systolic_array.sv
A declaration, module, or name in one of these files does not establish a complete instruction path from compiler through emulator to RTL.
3. Candidate instruction inventory
The names below are normalized working names. They are not final mnemonics or opcode assignments.
Domain            Candidate         Existing evidence Status mnemonic
Scalar            SC_ADD            Emulator opcode   Candidate; SC_ADD            execution path not established
Scalar            SC_SUB            Emulator opcode   Candidate; SC_SUB            execution path not established
Scalar            SC_BRANCH         Emulator opcode   Candidate; SC_BRANCH         execution path not established
Vector            V_LOAD            Compiler VLOAD;   Reconcile encoding emulator V_LOAD;  and memory path RTL vector unit
exists
Vector            V_STORE           Compiler VSTORE;  Reconcile encoding emulator V_STORE  and memory path
Vector            V_ADD             Compiler VADD;    Reconcile semantics emulator V_ADD;   and decode RTL vector
operation code
Vector            V_MUL             Compiler VMUL;    Reconcile semantics emulator V_MUL;   and decode RTL vector
operation code
Vector            V_MAC             RTL vector unit   Candidate; no has MAC operation matching code              compiler/emulator opcode found
Vector            V_REDUCE          Compiler VREDUCE  Candidate; execution path not established
Tensor            T_LOAD            Compiler TLOAD;   Reconcile with RTL package       emulator and RTL T_LOAD            path
Tensor            T_STORE           Compiler TSTORE;  Reconcile with RTL package       emulator and RTL T_STORE           path
Tensor            T_MATMUL          Compiler TMATMUL; Reconcile mnemonic, emulator          encoding, and T_MATMUL; RTL     semantics package T_MMA
Tensor            T_CONV            Compiler TCONV    Candidate; execution path not established
Tensor            T_ACT             Compiler TACT     Candidate; execution path not established
DMA               DMA_LOAD          Emulator DMA_LOAD Candidate; compiler naming and RTL path unresolved
DMA               DMA_STORE         Emulator          Candidate; compiler DMA_STORE         naming and RTL path unresolved
DMA               DMA_WAIT          Emulator DMA_WAIT Candidate; compiler naming and RTL path unresolved
DMA               DMA_SEND          Compiler DMA_SEND Candidate; execution path not established
DMA               DMA_RECV          Compiler DMA_RECV Candidate; execution path not established
Synchronization   SYNC              Compiler SYNC;    Define scope and tensor package    semantics T_SYNC
Synchronization   BARRIER           Compiler BARRIER; Reconcile names and emulator          scope SC_BARRIER; RTL
barrier
controller
Synchronization   SYNC_DMA          Compiler SYNC_DMA Candidate; execution path not established
Synchronization   SEND              Compiler SEND     Candidate; execution path not established
Synchronization   RECV              Compiler RECV     Candidate; execution path not established
4. Known encoding conflict
Two incompatible 32-bit layouts currently exist in the repository.
Layout A --- src/isa/ax_instruction.sv
Bits    Field       Width
31:28   Domain          4 27:24   Opcode          4 23:16   Flags           8 15:0    Operand        16
Layout B --- RTL/decoder/isa_decoder.sv
Bits    Field                             Width
31:26   Opcode                                6 25:22   Class                                 4 21:18   Destination                           4 17:14   Source 0                              4 13:10   Source 1                              4 9:8     Unassigned in decoder outputs         2 7:0     Immediate                             8
These layouts cannot both be the canonical encoding. The architecture review must select or redesign the format after defining register model, operand forms, immediate ranges, memory addressing, instruction families, and future extension requirements.
5. Other reconciliation findings
Compiler enum names use forms such as TMATMUL, VADD, and DMA_SEND.
Emulator opcode names include T_MATMUL, T_REDUCE, DMA_LOAD, DMA_STORE, and SC_BRANCH.
RTL package uses a 4-bit opcode enum whose values are reused across domains; domain context is therefore significant.
The RTL decoder extracts a 6-bit opcode and a 4-bit class, which does not match Layout A.
opcode_decode.sv currently classifies instruction class, but does not validate each opcode against a legal per-class opcode table.
The emulator latency table is not an architectural timing specification. Latency and ordering rules must be defined separately.
The presence of arithmetic/vector/tensor/DMA modules does not by itself establish instruction decode, issue, execution, retirement, or precise exception behavior.
6. Required architectural definitions
Before freezing the ISA, the normative specification must define:
Architectural register files, register widths, special registers, and register counts.
Instruction formats, field meanings, reserved bits, alignment, and illegal encodings.
Scalar arithmetic, comparisons, branches, and control-flow behavior.
Vector lane count model, data types, signedness, masking, tail handling, and reduction order.
Tensor dimensions, layouts, accumulation widths, supported data types, rounding, saturation, and overflow behavior.
Memory spaces, address model, alignment, access permissions, and load/store ordering.
DMA descriptors, transfer sizes, completion, errors, and memory visibility.
Synchronization scope, barriers, fences, send/receive, and deadlock rules.
Exceptions, reset state, traps or error reporting, and deterministic behavior.
Versioning, feature discovery, reserved opcode policy, and forward compatibility.
Architectural versus microarchitectural timing guarantees.
ABI, calling convention, binary format, and compiler-visible constraints.
7. Required conformance evidence
Each instruction must have all of the following before it can be marked conformant:
Normative semantic definition and encoding.
Compiler assembler/emitter support and negative tests.
Golden emulator implementation with boundary and exceptional-value tests.
RTL decoder legality checks and execution implementation.
RTL testbench coverage for normal, boundary, and illegal cases.
Differential tests proving bit-exact agreement between emulator and RTL.
Reproducible CI evidence tied to a commit SHA.
8. Status vocabulary
PROPOSED: candidate instruction or feature only.
SPECIFIED: semantics and encoding approved in the normative specification.
IMPLEMENTED: code exists in the relevant component.
TESTED: tests have executed and passed for the stated scope.
CONFORMANT: compiler, emulator, and RTL agree under reproducible differential verification.
FROZEN: approved for the named ISA version; changes require versioned governance.
Never use these statuses interchangeably.
9. Next steps
Define the architectural register model and operand classes.
Define instruction format families and evaluate the two conflicting layouts.
Build the normative N200_ISA_SPEC.md from approved decisions.
Generate compiler, emulator, RTL decode tables, and conformance tests from the same machine-readable opcode definition where practical.
Do not delete or rewrite legacy definitions until the replacement is reviewed and a migration plan is approved.
