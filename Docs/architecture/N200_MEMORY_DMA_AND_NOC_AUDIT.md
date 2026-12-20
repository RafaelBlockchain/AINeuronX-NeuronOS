N200 MEMORY, DMA AND NoC AUDIT

Document Version: 1.0.0
Project: AINeuronX N200 AI-NATIVE
Repository: RafaelBlockchain/AINeuronX-NeuronOS
Branch: main
Audited Commit: "4537329edddde9a7e80dc8c68157b6b8b408251d"
Status: AUDIT COMPLETED — REDESIGN REQUIRED

1. PURPOSE

This audit evaluates the N200 memory subsystem, scratchpad architecture, DMA implementations, global memory interface, memory controller, and network-on-chip data movement.

The objective is to establish whether the current RTL can transport complete 512-bit architectural vector registers between compute units and memory without truncation, transaction loss, or reliance on simulated transfers.

2. ARCHITECTURAL REQUIREMENTS

The redesigned N200 memory subsystem must provide:

- Complete 64-byte vector load and store semantics.
- Transaction-based DMA with actual data movement.
- Address, length, direction and transfer-size control.
- Byte-enable and alignment support.
- Defined response and error behavior.
- Backpressure and transaction ordering.
- Memory arbitration.
- Banked local storage.
- Scalar, vector and tensor access.
- NoC transport with valid flow control.
- Reproducible functional verification.

The architectural transfer width is 512 bits. The physical memory organization may use banked or segmented transfers.

3. AUDITED SOURCE FILES

File| Blob SHA| Finding
"src/core_dma/dma_engine.sv"| "e5b48b8e90bd2566f7d2340d48d2acef359508a7"| Simulated DMA state machine; no data interface.
"RTL/dma_engine.sv"| "88a045efb9608772c5d58692090147d9a1da03c8"| Simplified data output logic, not a transaction-based DMA.
"RTL/memory/dma_engine.sv"| "105754158468c63694970975583a07a7ae87d72a"| Latency counter, not actual memory transfer.
"src/tiles/memory/tile_scratchpad.sv"| "0ee58d90f3786cd753bcca1d35f8f91de0b8d51b"| Eight-bank scratchpad, 16-bit default data width.
"src/tiles/memory/tile_spad_bank.sv"| "0a903555bd35b4c3b94bc628e8dbee9f14465567"| Individual bank with 16-bit default data width.
"src/tiles/memory/tile_spad_arbiter.sv"| "a9d5d64f66f6b4f6f253f39bc68d52d93559bf02"| Three-request arbitration.
"src/tiles/tile_dma.sv"| "03ee8516bfea22b28763cf126aa376810dfac228"| Narrow NoC-to-scratchpad adapter.
"src/memory/AINeuronX_CLUSTER_SRAM.sv"| "63a3f1adbd5c8a6649553e79aaf530bbc9ad6d6c"| Eight banks, 128-bit default data width.
"src/memory/AINeuronX_GLOBAL_MEM_IF.sv"| "22be9da155ceccfa2456977eeebace5000d8fb30"| 128-bit request pipeline without a complete memory transaction implementation.
"src/tiles/tile_mem.sv"| "ee25290230dee8abc9e49b1cf8249b615938f654"| Simple 64-bit memory array.
"RTL/memory_controller.sv"| "ea0244627b8e08eb1372711848c15b40915055ac"| Simplified controller with placeholder read behavior.
"src/noc/noc_params.sv"| "1fbc1dd89827dc7c3b1ee684756f455a94b1050c"| 64-bit default flit width.
"src/noc/mesh_noc.sv"| "6a683a0690643fe474cfbf88a2fc44491d28a4f7"| Router instances connected to constant inputs.
"src/noc/tile_router_v2.sv"| "f3affe17349b0d2ed3549c05011c8c14c2699b4d"| Direct input-to-output wiring; not a functional routed mesh.
"src/core_noc/mesh_noc.sv"| "e26afe1bdb49cd0e300fd7bd7c700d4ec8901bd6"| Separate XY mesh implementation; requires integration and interface review.
"src/core_noc/tile_router_v2.sv"| "23c3db41218dfbfea9fdbb0097c3e3a19ee339c0"| FIFO-based router with incomplete output arbitration and crossbar behavior.

4. DMA AUDIT

4.1 Primary DMA

"src/core_dma/dma_engine.sv" exposes:

- Start signal.
- Source address.
- Destination address.
- Completion signal.

It does not expose:

- Read request.
- Write request.
- Read data.
- Write data.
- Transfer length.
- Memory handshake.
- Burst control.
- Error reporting.

Its BUSY state lasts a fixed state transition and does not move actual data.

Classification: SIMULATED DMA — NOT FUNCTIONAL DATA MOVEMENT.

4.2 Alternative DMA implementations

The repository contains multiple modules named "dma_engine".

The RTL implementations are not interchangeable:

- One generates a simplified output value.
- One counts latency.
- One simulates completion.
- The tile DMA forwards narrow requests to scratchpad.

They must be preserved until dependency and verification reviews are complete.

The redesign must establish one canonical DMA implementation.

5. SCRATCHPAD AUDIT

"tile_scratchpad.sv" contains:

- Eight banks by default.
- Three request sources.
- Tensor, DMA/NoC and scalar ports.
- 16-bit default data width.
- One selected bank and offset per arbitration decision.

The current structure does not demonstrate complete 512-bit vector transactions.

The bank implementation uses a narrow data word and synchronous read behavior.

The scratchpad requires a new banking and transaction strategy.

6. CLUSTER SRAM AUDIT

"AINeuronX_CLUSTER_SRAM.sv" defaults to:

- 128-bit data width.
- Eight banks.
- 4096 words per bank.
- Independent read and write request interfaces.

This is a potentially reusable storage foundation.

However, the current module does not demonstrate:

- Full vector transfer assembly.
- Byte-enable behavior.
- Defined same-address read/write collision semantics.
- Complete transaction ordering.
- Integration with the canonical vector subsystem.
- Qualified physical SRAM implementation.

Classification: REUSE CANDIDATE — INTEGRATION AND REDESIGN REQUIRED.

7. GLOBAL MEMORY INTERFACE AUDIT

"AINeuronX_GLOBAL_MEM_IF.sv" uses a parameterized request pipeline with 128-bit default data width.

The current pipeline does not provide a complete memory controller.

Observed limitations include:

- No backing memory implementation in the module.
- No complete read/write response distinction.
- No transaction identifier.
- No response backpressure.
- No downstream pipeline stall mechanism.
- No complete address and command propagation through the NoC interface.
- No demonstrated 64-byte vector transfer.

Classification: PIPELINE PROTOTYPE — REDESIGN REQUIRED.

8. MEMORY CONTROLLER AUDIT

"RTL/memory_controller.sv" uses a 16-bit default data width.

Its read behavior derives output data from the address and is explicitly a placeholder.

It does not demonstrate access to actual DRAM or a qualified memory interface.

Classification: PLACEHOLDER — REPLACEMENT REQUIRED.

9. NoC AUDIT

The repository contains multiple NoC implementations.

9.1 "src/noc/mesh_noc.sv"

This mesh instantiates routers with constant-zero input data and valid signals.

It does not demonstrate useful traffic movement.

9.2 "src/noc/tile_router_v2.sv"

This implementation forwards input data directly to corresponding output ports. It does not perform destination-based routing or arbitration.

9.3 "src/core_noc/mesh_noc.sv"

This implementation includes XY mesh wiring between router instances and is a more useful structural candidate.

However, its router implementation must be evaluated for:

- Correct input/output arbitration.
- Crossbar selection.
- FIFO behavior.
- Destination routing.
- Backpressure.
- Congestion.
- Deadlock avoidance.
- Transaction integrity.

The reviewed "src/core_noc/tile_router_v2.sv" uses FIFOs and destination-based route selection but explicitly lacks a complete crossbar.

Multiple NoC implementations must not be assumed compatible merely because their module names match.

10. REQUIRED MEMORY TRANSACTION CONTRACT

The canonical memory transaction must define:

- Address.
- Read/write operation.
- Transfer size.
- Byte enables.
- Source identifier.
- Destination identifier.
- Transaction identifier.
- Request valid.
- Request ready.
- Response valid.
- Response ready.
- Response data.
- Error status.
- Ordering requirements.

The contract must support transfers up to 64 bytes for complete architectural vector operations.

Larger or segmented transfers must be explicitly specified.

11. PROPOSED MEMORY ARCHITECTURE

N200_Memory_Subsystem
├── n200_memory_transaction_engine
├── n200_vector_memory_adapter
├── n200_scratchpad_controller
├── n200_scratchpad_bank
├── n200_memory_arbiter
├── n200_dma_engine
├── n200_dma_descriptor
├── n200_memory_controller
├── n200_noc_router
└── n200_noc_mesh

This is a proposed architecture. It does not claim that these modules already exist.

12. PHYSICAL DATA ORGANIZATION

The architecture requires 512-bit vector semantics, not necessarily a 512-bit physical SRAM port.

Potential organizations include:

- Eight 64-bit banks.
- Four 128-bit banks.
- Multiple independently scheduled memory banks.
- Segmented transfers with transaction assembly and completion tracking.

The selected organization must be justified using:

- Area.
- Timing.
- Power.
- Energy per transferred byte.
- Bank conflicts.
- Sustained bandwidth.
- Arbitration overhead.
- Buffer requirements.

No organization is selected as final by this audit.

13. IMPLEMENTATION SEQUENCE

1. Define the canonical memory transaction protocol.
2. Define the vector memory adapter.
3. Establish scratchpad bank organization.
4. Implement bank arbitration and response handling.
5. Implement real DMA transactions.
6. Implement transfer descriptors and completion reporting.
7. Consolidate the NoC router architecture.
8. Integrate the mesh and tile interfaces.
9. Connect cluster SRAM and global memory.
10. Integrate vector LOAD/STORE.
11. Add tensor and scalar memory paths.
12. Build end-to-end memory verification.

14. REQUIRED VERIFICATION

The verification program must include:

- 64-byte vector load.
- 64-byte vector store.
- Full data integrity across all bytes.
- Unaligned access behavior according to ISA rules.
- Partial writes and byte enables.
- Multiple outstanding transactions.
- DMA source and destination validation.
- Transfer lengths and boundaries.
- Scratchpad bank conflicts.
- Simultaneous scalar, tensor and DMA requests.
- Arbitration fairness.
- Backpressure.
- NoC routing and delivery.
- FIFO full and empty conditions.
- Congestion and recovery.
- Transaction ordering.
- Error propagation.
- Reset during active transactions.
- No lost, duplicated or silently truncated data.

15. PERFORMANCE REQUIREMENTS

The memory subsystem must be evaluated for:

- Sustained vector bandwidth.
- DMA throughput.
- Read latency.
- Write latency.
- Arbitration latency.
- Bank conflict rate.
- NoC congestion.
- Energy per transferred byte.
- Interaction with the 300 MHz design target.

The 300 MHz target is not an achieved frequency.

16. ACCEPTANCE CRITERIA

The subsystem can only be classified as implemented after:

1. A canonical transaction protocol exists.
2. Real DMA data movement is demonstrated.
3. Complete vector memory transfers work.
4. Scratchpad banking and arbitration are verified.
5. Cluster SRAM integration is verified.
6. Global memory responses are correct.
7. NoC transfers are routed and delivered.
8. Backpressure and error handling work.
9. No data loss or truncation occurs.
10. End-to-end verification passes reproducibly.

17. SYNTHESIS AND IMPLEMENTATION STATUS

- Functional DMA: NOT DEMONSTRATED.
- Complete 64-byte vector transfers: NOT DEMONSTRATED.
- Canonical memory transaction protocol: NOT ESTABLISHED.
- Scratchpad integration: NOT VERIFIED.
- Global memory integration: NOT VERIFIED.
- Functional NoC mesh: NOT VERIFIED.
- End-to-end memory conformance: NOT VERIFIED.
- 300 MHz achievement: NOT CLAIMED.
- Synthesis execution: NOT PERFORMED.
- Synthesis authorization: NOT APPROVED.

Document Status: AUDIT COMPLETED — REDESIGN REQUIRED.
