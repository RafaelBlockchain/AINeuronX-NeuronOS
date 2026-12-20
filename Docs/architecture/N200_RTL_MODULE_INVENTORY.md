N200 RTL MODULE INVENTORY

Document ID: N200-RTL-INVENTORY-001
Version: 1.0.0
Status: INITIAL REPOSITORY INVENTORY — DEEP MODULE REVIEW PENDING
Repository: RafaelBlockchain/AINeuronX-NeuronOS
Branch: main
Audited Commit: bf09712a976ae9c8feb393ec4773a74a9d61f495
Architecture Target: N200 AI-NATIVE — 512-bit functional vector execution
Frequency Objective: 300 MHz — NOT YET VERIFIED
Synthesis Authorization: NOT APPROVED

---

1. PURPOSE

This document establishes the initial technical inventory of the N200 RTL repository.

Its purpose is to identify:

- Existing RTL modules.
- Parallel and duplicated architectural implementations.
- Existing compute, memory, tensor, DMA, NoC, and control components.
- Candidate canonical modules.
- Modules requiring redesign.
- Modules requiring integration.
- Historical and experimental implementations.
- Verification dependencies.
- Missing architectural components.

This inventory is the baseline for the N200 RTL Architecture Consolidation Plan.

It does not authorize modification or deletion of existing source files.

2. REPOSITORY SNAPSHOT

The audit was performed against the following repository state:

Property| Observed value
Repository| RafaelBlockchain/AINeuronX-NeuronOS
Branch| main
Commit| bf09712a976ae9c8feb393ec4773a74a9d61f495
Git tree entries| 820
Regular files| 643
Verilog/SystemVerilog files| 314
RTL candidates outside recognized test directories| 211

The 211 candidate count is a preliminary file-path classification, not a count of confirmed synthesizable modules. It includes at least one clearly named testbench outside the usual test directories. The final synthesizable-module count must be established through source inspection and compilation.

2.1 RTL distribution

Area| Files
RTL/| 69
src/| 136
dft/| 2
metrics/| 3
Root-level RTL candidate| 1
Total| 211

The repository also contains dedicated test and verification trees. These are not included in the 211 candidate count.

3. STATUS CLASSIFICATION

Each module will receive one of these classifications.

Status| Meaning
INSPECTED| Source and principal interfaces reviewed.
PARTIAL| Some functionality exists, but requirements are incomplete.
REDESIGN REQUIRED| Existing implementation cannot satisfy the target architecture without substantial changes.
INTEGRATION REVIEW| Potentially reusable, but dependencies and integration are not yet established.
DUPLICATE CANDIDATE| Similar functionality exists elsewhere in the repository.
LEGACY CANDIDATE| Historical or parallel implementation requiring preservation and disposition.
MISSING| Required architectural component has not been identified.
NOT INSPECTED| File identified, but implementation has not yet been examined individually.
VERIFIED| Required behavior has passed the applicable verification process.

A file being present does not mean its functionality is implemented.

A module compiling does not mean it is architecturally conformant.

4. CRITICAL MODULES ALREADY INSPECTED

4.1 Compute hierarchy

File| Observed implementation| Initial disposition
src/core_compute/N200_Top.sv| Default DATA_WIDTH=16, LANES=4. Vector input is 64 bits. Uses two 32-bit words per vector operand.| REDESIGN REQUIRED
src/core_compute/Tile_Core_Compute.sv| Connects vector and systolic units. Default vector interface is 64 bits.| REDESIGN REQUIRED
src/core_compute/vector/vector_unit.sv| Functional arithmetic for four 16-bit lanes by default. ADD, MUL, MAC.| REDESIGN REQUIRED
src/core/AINeuronX_N200_CORE.sv| Four-lane 16-bit vector addition by default.| LEGACY CANDIDATE
src/tiles/AINeuronX_N200_TILE.sv| 16-lane, 16-bit default interface; local buffers and placeholder scheduling.| REDESIGN REQUIRED
RTL/compute/vector_unit.sv| Latency counter; no functional vector arithmetic.| LEGACY CANDIDATE

4.2 Tensor and systolic hierarchy

File| Observed implementation| Initial disposition
src/core_compute/tensor/systolic_array.sv| Parameterized systolic array using DATA_WIDTH and ACC_WIDTH.| INTEGRATION REVIEW
src/core_compute/tensor/systolic_pe.sv| Systolic processing element.| INTEGRATION REVIEW
src/core_compute/tensor/systolic_buffer.sv| Matrix input buffering.| REDESIGN / INTEGRATION REVIEW
src/core_compute/tensor/systolic_ctrl.sv| Tensor execution control.| REDESIGN / INTEGRATION REVIEW

These components are potentially reusable.

They are not yet demonstrated as an integrated 512-bit AI execution subsystem.

4.3 ISA and decoder

File| Observed implementation| Initial disposition
src/isa/ax_isa_defs.sv| N200 ISA v2.0.0 package and architectural definitions.| REDESIGN / INTEGRATION REVIEW
src/isa/ax_instruction.sv| Packed instruction representation. Header describes ISA v1.| LEGACY / REVIEW
RTL/decoder/isa_decoder.sv| 32-bit decoder with 5-bit register fields and legality checks.| REDESIGN REQUIRED
RTL/top/tile_top.sv| Uses a different decoder interface with 4-bit register fields and ".class".| LEGACY / INTEGRATION REVIEW

The decoder interfaces are not currently consistent.

The difference between ".class" and ".domain", register field widths, and illegal-instruction signaling must be reconciled before integration.

4.4 Memory and DMA

File| Observed implementation| Initial disposition
src/core_dma/dma_engine.sv| Simulated transfer state machine; no actual data movement.| REDESIGN REQUIRED
src/tiles/tile_dma.sv| Narrow NoC-to-scratchpad interface, default 16-bit data.| REDESIGN REQUIRED
src/tiles/memory/tile_scratchpad.sv| Eight banks by default, 16-bit data, three request sources.| REDESIGN REQUIRED
src/tiles/memory/tile_spad_bank.sv| Parameterized bank, default 16-bit data.| INTEGRATION REVIEW
src/tiles/memory/tile_spad_arbiter.sv| Three-request arbitration.| INTEGRATION REVIEW
src/memory/AINeuronX_CLUSTER_SRAM.sv| Default 128-bit data width and eight banks.| INTEGRATION REVIEW
src/memory/AINeuronX_GLOBAL_MEM_IF.sv| Default 128-bit request and response data width.| REDESIGN / INTEGRATION REVIEW
src/tiles/tile_mem.sv| Default 64-bit memory word.| INTEGRATION REVIEW

A 512-bit architectural transfer does not require every SRAM macro to be 512 bits wide.

It does require complete, correct 64-byte vector transfers through the memory hierarchy.

4.5 NoC and interconnect

File| Observed implementation| Initial disposition
src/core_noc/mesh_noc.sv| 8×8 default mesh and 64-bit flits.| INTEGRATION REVIEW
src/core_noc/tile_router.sv| Simple router implementation.| LEGACY CANDIDATE
src/noc/mesh_top.sv| 8×8 default mesh and 128-bit flits.| DUPLICATE CANDIDATE
src/noc/noc_params.sv| 4×4 default mesh and 64-bit flits.| INTEGRATION REVIEW

The repository contains multiple NoC implementations with different default widths and topologies.

A single authoritative interconnect contract is required.

4.6 Software stack

Component| Observed implementation| Initial disposition
runtime/n200_virtual_engine/src/compute_engine.rs| Functional INT16 arithmetic and four-lane vector operations.| REDESIGN REQUIRED
runtime/n200_virtual_engine/src/config.rs| N200_DATA_WIDTH=16 and N200_VECTOR_LANES=4.| REDESIGN REQUIRED
compiler/isa_n200.py| N200 ISA v2.0.0 instruction definitions and encoding.| REDESIGN REQUIRED
emulator/core/isa.py| N200 ISA v2.0.0 decoder and instruction validation.| REDESIGN REQUIRED
emulator/core/emulator.py| Basic tile-step execution loop.| INTEGRATION REVIEW

The software stack is not yet aligned with the proposed ISA v3.0.0 baseline.

5. INITIAL RTL FILE INVENTORY

The following is the repository-path inventory captured from the audited Git tree.

Files not explicitly inspected in Section 4 remain NOT INSPECTED.

5.1 RTL/

Top-level and system

- RTL/aineuronx.sv
- RTL/aineuronx_chip.sv
- RTL/aineuronx_core.sv
- RTL/compute_cluster.sv
- RTL/crossbar_network.sv
- RTL/nvlink_pcie_link.sv

Compute

- RTL/compute/compute_top.sv
- RTL/compute/scalar_unit.sv
- RTL/compute/scheduler/dispatch.sv
- RTL/compute/scheduler/scoreboard.sv
- RTL/compute/tensor_core/accumulator.sv
- RTL/compute/tensor_core/fp8_convert.sv
- RTL/compute/tensor_core/fp8_e4m3.sv
- RTL/compute/tensor_core/fp8_e5m2.sv
- RTL/compute/tensor_core/fp8_unit.sv
- RTL/compute/tensor_core/mac_array.sv
- RTL/compute/tensor_core/pipeline_ctrl.sv
- RTL/compute/tensor_core/rounding_unit.sv
- RTL/compute/tensor_core/tensor_top.sv
- RTL/compute/tensor_unit.sv
- RTL/compute/vector_core/alu.sv
- RTL/compute/vector_core/simd_lane.sv
- RTL/compute/vector_core/vector_ctrl.sv
- RTL/compute/vector_core/vector_top.sv
- RTL/compute/vector_unit.sv

Core and decoder

- RTL/core/scoreboard.sv
- RTL/decoder/isa_decoder.sv
- RTL/decoder/opcode_decode.sv

DMA and memory

- RTL/dma_engine.sv
- RTL/l1_cache_adaptive.sv
- RTL/l2_cache.sv
- RTL/memory/cache/cache_l1.sv
- RTL/memory/dma_engine.sv
- RTL/memory/prefetch/prefetch_unit.sv
- RTL/memory/sram/sram_block.sv
- RTL/memory/sram_if.sv
- RTL/memory_controller.sv

NoC

- RTL/noc/mesh_noc.sv
- RTL/noc/noc_channel.sv
- RTL/noc/noc_mesh.sv
- RTL/noc/noc_regs.sv
- RTL/noc/noc_router.sv
- RTL/noc/noc_wb_if.sv
- RTL/noc/power_aware/noc_power_aware.sv
- RTL/noc/qos/noc_qos.sv
- RTL/noc/router.sv
- RTL/noc/routing/noc_routing.sv

Power, clock, debug and monitoring

- RTL/debug/trace_export.sv
- RTL/error_injection.sv
- RTL/power_clock/clock_domains/clock_domain_ctrl.sv
- RTL/power_clock/power_gating/power_gating_cell.sv
- RTL/power_model.sv

Tensor

- RTL/tensor_core_array.sv
- RTL/tensor_subarray.sv

Tiles and top-level

- RTL/tiles/Tile_Top.sv
- RTL/tiles/compute/Tile_Core_Compute_v1.sv
- RTL/tiles/frontend/tile_cmd_ctrl.sv
- RTL/tiles/frontend/tile_cmd_decode.sv
- RTL/tiles/frontend/tile_cmd_fetch.sv
- RTL/tiles/memory/tile_tensor_table.DISABLED.sv
- RTL/tiles/metrics/tile_metrics.DISABLED.sv
- RTL/tiles/routing/Tile_Router.sv
- RTL/tiles/tile_control.sv
- RTL/tiles/tile_if.sv
- RTL/tiles/tile_metric_export.sv
- RTL/tiles/tile_tensor.sv
- RTL/tiles/tile_vector.sv
- RTL/top/aineuronx_top.sv
- RTL/top/tile_top.sv

5.2 src/

3D architecture

- src/3d/AINeuronX_N200_3D_ROUTER.sv
- src/3d/AINeuronX_N200_3D_TILE.sv
- src/3d/cardinal/AINeuronX_N200_3D_CARDINAL_2X2X2.sv
- src/3d/cardinal/AINeuronX_N200_3D_CARDINAL_4X2X2.sv
- src/3d/cardinal/AINeuronX_N200_3D_CARDINAL_4X4X2.sv
- src/3d/cardinal/AINeuronX_N200_3D_CARDINAL_4X4X4.sv
- src/3d/cardinal/AINeuronX_N200_3D_CARDINAL_ROUTER.sv
- src/3d/compute/AINeuronX_N200_3D_COMPUTE_MESH_4X4X4.sv
- src/3d/compute/AINeuronX_N200_3D_COMPUTE_NODE.sv
- src/3d/compute/AINeuronX_N200_3D_COMPUTE_TILE.sv
- src/3d/compute/AINeuronX_N200_3D_ROUTER_COMPUTE_TILE.sv

Arrays and systolic systems

- src/array/AINeuronX_ARRAY.sv
- src/array/AINeuronX_ARRAY_16x16.sv
- src/array/AINeuronX_ARRAY_16x16_NOC.sv
- src/array/AINeuronX_ARRAY_2x2.sv
- src/array/AINeuronX_ARRAY_32x32_NOC.sv
- src/array/AINeuronX_ARRAY_64x64_NOC.sv
- src/array/AINeuronX_N200_CLUSTER_GRID_2X2.sv
- src/array/AINeuronX_N200_CLUSTER_GRID_MXN.sv
- src/array/AINeuronX_N200_SYSTOLIC_2X2.sv
- src/array/AINeuronX_N200_SYSTOLIC_4X4.sv
- src/array/AINeuronX_N200_SYSTOLIC_NXN.sv

CDC and common infrastructure

- src/cdc/cdc_async_fifo.sv
- src/cdc/cdc_sync_2ff.sv
- src/common/AINeuronX_CLK_GATE.sv
- src/common/fifo_async.sv
- src/common/fifo_sync.sv
- src/common/flit_defs.sv
- src/common/utils.sv

Compute and control

- src/compute/compute_tile_top.sv
- src/compute/tensor_core_wrapper.sv
- src/compute/vector_core_top.sv
- src/control/AINeuronX_CLUSTER_DISPATCHER.sv
- src/core/AINeuronX_N200_CORE.sv
- src/core_compute/N200_Top.sv
- src/core_compute/Tile_Core.sv
- src/core_compute/Tile_Core_Compute.sv

Arithmetic

- src/core_compute/arithmetic/fp16_to_fp32.sv
- src/core_compute/arithmetic/fp32_align_add.sv
- src/core_compute/arithmetic/fp32_classify.sv
- src/core_compute/arithmetic/fp32_fma.sv
- src/core_compute/arithmetic/fp32_multiplier.sv
- src/core_compute/arithmetic/fp32_normalize.sv
- src/core_compute/arithmetic/fp32_round_rne.sv
- src/core_compute/arithmetic/fp8_to_fp32.sv
- src/core_compute/arithmetic/int16_mac.sv

Tensor and vector

- src/core_compute/tensor/systolic_array.sv
- src/core_compute/tensor/systolic_buffer.sv
- src/core_compute/tensor/systolic_ctrl.sv
- src/core_compute/tensor/systolic_pe.sv
- src/core_compute/vector/vector_unit.sv

Core control and DMA

- src/core_control/global_barrier_ctrl.sv
- src/core_control/n200_barrier_subsystem.sv
- src/core_control/n200_logical_execution_scheduler.sv
- src/core_control/n200_regional_drain_ctrl.sv
- src/core_control/tile_core_control.sv
- src/core_dma/dma_engine.sv
- src/core_fp8/AINeuronX_FP8_MAC.sv

Core NoC

- src/core_noc/Tile_Arbiter.sv
- src/core_noc/Tile_Metrics.sv
- src/core_noc/Tile_Power.sv
- src/core_noc/mesh_noc.sv
- src/core_noc/noc_types.sv
- src/core_noc/route_xy.sv
- src/core_noc/tile_fifo.sv
- src/core_noc/tile_noc_adapter.sv
- src/core_noc/tile_router.sv
- src/core_noc/tile_router_v2.sv

Floating point

- src/fp/AINeuronX_FP16_MUL.sv
- src/fp/AINeuronX_FP16_NORMALIZE.sv
- src/fp/AINeuronX_FP16_RNE.sv
- src/fp/AINeuronX_FP8_BOOTH_RECODE.sv
- src/fp/AINeuronX_FP8_MUL.sv
- src/fp/AINeuronX_FP8_MUL_REAL.sv
- src/fp/AINeuronX_FP8_PP_LUT.sv

ISA

- src/isa/ax_instruction.sv
- src/isa/ax_isa_defs.sv

Memory and mesh

- src/memory/AINeuronX_CLUSTER_SRAM.sv
- src/memory/AINeuronX_GLOBAL_MEM_IF.sv
- src/mesh/Mesh_Top.sv

NoC implementation

- src/noc/AINeuronX_LOCAL_ARB.sv
- src/noc/AINeuronX_NOC_ROUTER.sv
- src/noc/AINeuronX_NOC_ROUTER_XY.sv
- src/noc/compute_noc_adapter.sv
- src/noc/input_buffer.sv
- src/noc/mesh_4x4_cabled_top.sv
- src/noc/mesh_4x4_top.sv
- src/noc/mesh_noc.sv
- src/noc/mesh_top.sv
- src/noc/noc_clock_gater.sv
- src/noc/noc_dma_throttle.sv
- src/noc/noc_latency_monitor.sv
- src/noc/noc_link_simple.sv
- src/noc/noc_metrics_counter.sv
- src/noc/noc_output_arbiter_qos.sv
- src/noc/noc_params.sv
- src/noc/noc_power_domain_ctrl.sv
- src/noc/noc_router_2x2.sv
- src/noc/noc_vc_buffer_2flit.sv
- src/noc/noc_xy_router_vc.sv
- src/noc/output_buffer.sv
- src/noc/router_arbiter.sv
- src/noc/tile_injector.sv
- src/noc/tile_router_v2.sv
- src/noc/vc_allocator.sv

Power, runtime and scheduler

- src/power/AINeuronX_CLK_GATE.sv
- src/runtime/ax_command_queue.sv
- src/runtime/ax_completion_fifo.sv
- src/runtime/ax_runtime_ctrl.sv
- src/scheduler/scheduler_policy.sv
- src/telemetry/AINeuronX_TILE_METRICS.sv

Tiles and memory

- src/tiles/AINeuronX_L1_SRAM.sv
- src/tiles/AINeuronX_N200_TILE.sv
- src/tiles/AINeuronX_TILE.sv
- src/tiles/AINeuronX_TILE_DMA.sv
- src/tiles/AINeuronX_TILE_VECTOR_MAC.sv
- src/tiles/AINeuronX_TILE_XY.sv
- src/tiles/memory/tile_scratchpad.sv
- src/tiles/memory/tile_spad_arbiter.sv
- src/tiles/memory/tile_spad_bank.sv
- src/tiles/power/tile_clock_gating.sv
- src/tiles/power/tile_dvfs_if.sv
- src/tiles/power/tile_power_ctrl.sv
- src/tiles/scheduler/tensor_scheduler.sv
- src/tiles/thermal/tile_thermal.sv
- src/tiles/tile_compute.sv
- src/tiles/tile_control.sv
- src/tiles/tile_core_compute.sv
- src/tiles/tile_dma.sv
- src/tiles/tile_mem.sv
- src/tiles/tile_noc_adapter.sv
- src/tiles/tile_top.sv

Top-level and topology

- src/top/AINeuronX_N200_8x8_TOP.sv
- src/top/AINeuronX_N200_TOP.sv
- src/top/soc_top.sv
- src/topology/AINeuronX_N200_CLUSTER_GRID_3D.sv

5.3 DFT and metrics

- dft/bist/bist_controller.sv
- dft/scan/scan_chain.sv
- metrics/latency.sv
- metrics/power_proxy.sv
- metrics/throughput.sv

5.4 Root-level candidate requiring classification

- tb_tensor_core_wrapper.sv

This file is clearly testbench-named and must be classified as verification infrastructure rather than production RTL.

---

6. ARCHITECTURAL FINDINGS

6.1 Vector execution

The inspected canonical candidate currently defaults to four lanes of 16 bits.

[
4 \times 16 = 64\text{ bits}
]

The required architectural width is:

[
32 \times 512 = 16,384\text{ bits per context}
]

The repository does not yet demonstrate the complete architectural vector register file and full-width execution path.

6.2 Memory

Current inspected widths include:

- 16-bit scratchpad.
- 64-bit tile memory.
- 128-bit cluster SRAM.
- 128-bit global memory interface.

The architecture must establish a 64-byte vector transaction contract, with explicit banking and width conversion.

6.3 DMA

The inspected core DMA engine does not implement actual data movement.

It requires a transaction-based redesign with source, destination, length, data path, arbitration, completion, and error reporting.

6.4 NoC

Several NoC and mesh implementations coexist.

Their widths, topologies, flow-control semantics, and router interfaces require a comparative audit before selecting a canonical implementation.

6.5 Software

Compiler, emulator, and runtime are based on ISA v2.0.0 and narrow execution assumptions.

They must be migrated only after ISA v3.0.0 engineering closure.

---

7. MISSING ARCHITECTURAL COMPONENTS

The initial inspection has not identified a demonstrated canonical implementation of:

1. 32 × 512-bit vector register file.
2. Architectural scalar register file.
3. Architectural vector mask register file.
4. VLEN controller.
5. Full-width vector operand routing.
6. Complete 512-bit vector writeback.
7. Full-width vector memory transaction controller.
8. Complete ISA v3.0.0 decode and execution pipeline.
9. Integrated functional DMA.
10. Unified canonical N200 top-level.

These are classified as MISSING or NOT DEMONSTRATED until source-level inspection and verification establish otherwise.

---

8. REQUIRED NEXT AUDIT PHASE

The next phase must inspect each candidate module individually.

For every module, record:

Field| Required information
Module name| Exact SystemVerilog module name
Repository path| Exact file path
Source SHA| Git blob SHA
Parameters| Defaults and constraints
Clock/reset| Domain and reset behavior
Input interfaces| Names, widths, protocol
Output interfaces| Names, widths, protocol
Dependencies| Instantiated modules and packages
Architectural ownership| Canonical subsystem
Current functionality| Implemented behavior
Known limitations| Width, timing, logic, protocol
Disposition| KEEP, INTEGRATE, REDESIGN, LEGACY
Verification| Existing testbench and results
Required action| Exact engineering work

A path-only inventory is not sufficient for final architectural approval.

8.1 Review order

The deep review must follow this priority:

1. ISA definitions and decoder.
2. Top-level and core integration.
3. Scalar and vector register architecture.
4. Vector execution and numeric units.
5. Tensor and systolic execution.
6. Memory, scratchpad, and DMA.
7. NoC and interconnect.
8. Control, pipeline, and scheduling.
9. Tile and 3D hierarchy.
10. Runtime, compiler, emulator, and verification integration.

8.2 Source preservation

No source file may be deleted, overwritten, or moved during this inventory phase.

Any future migration must preserve historical implementations and their verification evidence.

---

9. CURRENT ENGINEERING STATUS

Requirement| Status
Repository tree inventory| COMPLETED
Candidate RTL path inventory| COMPLETED
Critical compute source inspection| COMPLETED
Critical ISA source inspection| COMPLETED
Critical memory source inspection| COMPLETED
Critical DMA source inspection| COMPLETED
Critical NoC source inspection| PARTIAL
Full 211-file individual review| PENDING
Canonical module ownership| PENDING
Complete dependency graph| PENDING
512-bit implementation| NOT VERIFIED
300 MHz achievement| NOT VERIFIED
Synthesis authorization| NOT APPROVED

---

10. FINAL STATEMENT

This inventory establishes the repository baseline for the N200 architectural consolidation.

The repository contains substantial reusable engineering work, but the existence of multiple RTL hierarchies and narrow default datapaths prevents treating the current codebase as one coherent, fully implemented 512-bit AI processor.

The immediate objective is not to maximize the number of modules retained.

The objective is to identify the best reusable implementation, eliminate architectural ambiguity, and establish one coherent N200 execution hierarchy.

All historical and experimental implementations must remain traceable.

N200 RTL INVENTORY: INITIAL BASELINE ESTABLISHED
FULL MODULE-LEVEL REVIEW: PENDING
512-BIT FUNCTIONAL EXECUTION: NOT VERIFIED
300 MHz ACHIEVEMENT: NOT VERIFIED
SYNTHESIS AUTHORIZATION: NOT APPROVED
END OF DOCUMENT
