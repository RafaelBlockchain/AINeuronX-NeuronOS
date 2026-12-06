
# AINeuronX N200 - ICS55 v2 - 2x2x2 Cluster Architecture

## 1. Objective

Define and verify the N200 logical 3D cluster topology using the
ICS55 v2 PDK as the target technology for independent 2D cluster
evaluation.

This architecture does not claim a physically stacked 3D chip.

## 2. Approved Configuration

| Parameter | Value |
|---|---:|
| Cluster grid X | 2 |
| Cluster grid Y | 2 |
| Cluster grid Z | 2 |
| Total clusters | 8 |
| Internal array per cluster | 32x32 |
| Tiles per cluster | 1,024 |
| Total virtual tiles | 8,192 |
| Data width | 16 bits |
| Accumulator width | 32 bits |
| Vector lanes | 4 |
| PDK | ICS55 v2 |
| Target frequency | 75 MHz |
| Target clock period | 13.333 ns |

## 3. Cluster Identification

Cluster coordinates are represented as:

- X: 0 to 1
- Y: 0 to 1
- Z: 0 to 1

Cluster IDs use deterministic row-major ordering:

`cluster_id = x + GRID_X*y + GRID_X*GRID_Y*z`

The resulting IDs range from 0 to 7.

## 4. Neighbor Topology

Each cluster supports up to 26 possible neighbor directions.

The 26 directions are generated from:

- dx in {-1, 0, 1}
- dy in {-1, 0, 1}
- dz in {-1, 0, 1}

The center direction (0,0,0) is excluded.

Only coordinates inside the configured grid are valid neighbors.

For a 2x2x2 grid:

- Every cluster has 7 valid neighbors.
- Directed neighbor relationships: 56.
- Undirected connections: 28.

The topology module generates neighbor metadata only.
It does not implement a 26-port packet router or data transport network.

## 5. Logical and Physical Separation

The architecture has two independent levels.

### Logical 3D topology

The eight clusters form a 2x2x2 logical grid.

The topology describes cluster coordinates, neighbor IDs,
valid neighbor directions, and boundary conditions.

### Physical 2D evaluation

Each cluster uses the existing N200 32x32 systolic array RTL.

The physical evaluation target is one 32x32 cluster block at a time.

The 3D topology module is not part of the 2D cluster synthesis
boundary.

No physical 3D stacking is assumed.

## 6. Existing RTL Reuse

The following existing modules remain the compute foundation:

- `src/AINeuronX_N200_CORE.SV`
- `src/tiles/AINeuronX_TILE_XY.sv`
- `src/array/AINeuronX_N200_SYSTOLIC_NXN.sv`

The existing 32x32 functional test is reused:

- `verification/ics55/tb_n200_systolic_32x32_ics55.sv`

The new topology module is:

- `src/topology/AINeuronX_N200_CLUSTER_GRID_3D.sv`

## 7. Verification Plan

The 2x2x2 topology test must verify:

1. Exactly eight clusters.
2. Seven valid neighbors per cluster.
3. Valid neighbor IDs.
4. No self-neighbor relationships.
5. No duplicate neighbors.
6. Reciprocal neighbor relationships.
7. Exactly 56 directed relationships.
8. Exactly 28 undirected connections.

The 32x32 cluster functional test must verify:

1. All 1,024 tile results.
2. Four vector lanes.
3. Input propagation.
4. Output propagation.
5. Backpressure behavior.
6. Output recovery.
7. Eight complete test transactions.

## 8. ICS55 v2 Environment

Target PDK repository:

`https://github.com/openecos-projects/icsprout55-pdk`

Target release:

`v2-2026.10.28`

Target standard-cell library:

`ICsprout55_SC9T_BASIC_SVT`

The environment audit checks that the release can be downloaded
and that Liberty and GDS library files are present.

## 9. Physical Implementation Status

The following activities are not considered complete by the
topology and environment audit:

- Synthesis
- Static timing analysis
- Floorplanning
- Placement
- Clock-tree synthesis
- Routing
- DRC
- LVS
- GDS generation
- Foundry physical sign-off

These activities require a separately configured and validated
physical implementation flow.

## 10. Acceptance Criteria

The initial 2x2x2 architecture milestone is accepted only when:

- The topology test passes.
- The existing 32x32 functional test passes.
- The ICS55 v2 PDK release is retrieved successfully.
- The target SVT library is found.
- The workflow artifacts are generated.

A successful audit does not constitute physical sign-off.

## 11. Architectural Principle

AINeuronX N200 2x2x2 is a scalable logical 3D cluster
architecture composed of eight independent 2D compute blocks.

Logical topology, data transport, compute execution, and
physical implementation remain separate engineering concerns.
