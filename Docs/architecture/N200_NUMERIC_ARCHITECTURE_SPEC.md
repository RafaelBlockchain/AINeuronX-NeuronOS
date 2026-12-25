
# N200 NUMERIC ARCHITECTURE SPECIFICATION

- Document ID: `N200-NUMERIC-ARCH-001`
- Document Version: `0.1.1`
- Architecture: AINeuronX N200 AI-NATIVE
- Architecture Target: N200 ISA v3.0.0
- Status: `PROPOSED — ARCHITECTURAL BASELINE DEFINED; NUMERIC DECISIONS PENDING`
- Document Authority: LEVEL 3 — NORMATIVE SUBSYSTEM SPECIFICATION (PROPOSED)
- Parent Governance:
  `Docs/architecture/N200_ARCHITECTURE_DOCUMENT_HIERARCHY_AND_GOVERNANCE.md`
- Parent Requirements:
  `Docs/architecture/N200_HIGH_LEVEL_AI_NATIVE_ARCHITECTURE_REQUIREMENTS.md`
- Parent Architecture:
  `Docs/architecture/N200_AI_NATIVE_300_MASTER_ARCHITECTURE.md`
- Related Specifications:
  - N200 ISA v3.0.0 Specification
  - N200 Scalar Architecture Specification
  - N200 Vector Architecture Specification
  - N200 Tensor Architecture Specification
- Target Implementation Platform: ASAP7 v1.7
- Target Frequency: 300 MHz — NOT YET ACHIEVED
- Synthesis Authorization: NOT APPROVED

---

## 1. PURPOSE

This document establishes the proposed global numeric architecture for the AINeuronX N200 AI-NATIVE processor.

The numeric architecture defines the arithmetic representation, precision, conversion, accumulation, rounding, overflow, exception and verification contracts shared by the N200 execution subsystems.

The objective is to establish one coherent numeric contract for:

- Scalar execution.
- Vector execution.
- Tensor execution.
- Matrix and systolic computation.
- Multiply-accumulate operations.
- Numeric conversion operations.
- Architectural result generation.
- Runtime and emulator behavior.
- Independent arithmetic reference models.

The numeric architecture must prevent different execution units from silently implementing incompatible interpretations of the same numeric format or arithmetic operation.

A numeric format declaration alone does not establish complete arithmetic support.

Every format and operation profile must have explicitly defined semantics and reproducible verification evidence before it can be considered architecturally approved or implementation-qualified.

This document is an architectural proposal.

It does not independently authorize RTL implementation, synthesis, physical design or performance claims.

The seven formats identified in this specification constitute an architectural evaluation baseline. They do not imply that all formats, operations or format combinations are approved for implementation.

---

## 2. ARCHITECTURAL AUTHORITY

### 2.1 Document hierarchy

This specification operates under the N200 architecture hierarchy.

Its authority is subordinate to:

1. `Docs/architecture/N200_ARCHITECTURE_DOCUMENT_HIERARCHY_AND_GOVERNANCE.md`
2. `Docs/architecture/N200_HIGH_LEVEL_AI_NATIVE_ARCHITECTURE_REQUIREMENTS.md`
3. `Docs/architecture/N200_AI_NATIVE_300_MASTER_ARCHITECTURE.md`

The numeric architecture is a Level 3 subsystem specification.

It must remain consistent with the approved Level 1 requirements and the Level 2 master architecture.

### 2.2 Relationship with ISA v3.0.0

The N200 ISA v3.0.0 specification owns:

- Instruction encoding.
- Numeric operation identification at instruction level.
- Architectural operand references.
- Architectural destination references.
- Instruction-level conversion behavior.
- Instruction-level rounding control, if exposed.
- Instruction-level exception behavior.
- Architectural state transitions.
- Instruction retirement semantics.

This numeric specification owns the arithmetic semantics that ISA instructions invoke.

It must not independently allocate opcodes, instruction encodings or reserved instruction fields.

The ISA must identify which numeric operation profiles are available to each instruction.

A profile defined here does not automatically create an instruction or make that profile accessible through the ISA.

### 2.3 Relationship with subsystem specifications

The numeric architecture is shared by:

- N200 Scalar Architecture Specification.
- N200 Vector Architecture Specification.
- N200 Tensor Architecture Specification.
- N200 Memory Architecture Specification, where data representation and conversion are relevant.
- N200 DMA Architecture and Descriptor Specification, where numeric metadata is transported without reinterpretation.

Subsystem specifications may define local execution requirements.

They must not redefine the global meaning of an approved numeric format or arithmetic primitive.

Subsystems must reference the applicable numeric operation profile rather than independently inventing precision, rounding or exception rules.

### 2.4 Conflict resolution

If a numeric behavior conflicts with a higher-authority document, the conflict must be recorded and resolved through the established architecture governance process.

No subsystem may silently override a global numeric rule.

Where a conflict exists, the affected profile must remain pending until the conflict is resolved.

### 2.5 Historical compatibility

N200 ISA v2.0.0 and historical RTL implementations are references for analysis only.

Historical encodings and implementation assumptions must not be reused as implicit definitions for ISA v3.0.0.

Historical arithmetic behavior does not establish N200 v3 numeric conformance.

---

## 3. ARCHITECTURAL OBJECTIVES

### 3.1 Unified semantics

The same arithmetic operation must have consistent mathematical and bit-level meaning across scalar, vector and tensor execution, subject to explicitly documented differences in operation semantics.

### 3.2 Explicit precision

The architecture must distinguish:

- Operand storage precision.
- Operand interpretation.
- Internal product precision.
- Intermediate precision.
- Accumulator precision.
- Result precision.
- Conversion precision.

These properties must be defined independently.

### 3.3 Deterministic behavior

Arithmetic results must not depend on undocumented implementation choices, synthesis optimizations or execution-unit organization.

### 3.4 Verifiable arithmetic

Every approved operation profile must be testable against an independent reference model.

### 3.5 Controlled conversion

Conversions must define rounding, exceptional-value handling, overflow and underflow behavior.

### 3.6 Explicit accumulation

Integer and floating-point accumulation must have independently defined contracts.

### 3.7 Implementation independence

The architectural result must remain identical when the physical implementation changes its internal datapath width, pipeline depth, resource sharing or execution organization, provided the implementation conforms to the specified numeric profile.

### 3.8 AI workload suitability

The numeric architecture must support the N200 AI-NATIVE objectives, including:

- Vector arithmetic.
- Matrix multiplication.
- Multiply-accumulate workloads.
- Mixed-precision computation.
- Tensor operations.
- Neural-network-oriented numeric workloads.
- Memory-backed numerical data movement.

---

## 4. NUMERIC ARCHITECTURE PRINCIPLES

### 4.1 Architectural precision is not physical datapath width

A 512-bit vector register does not imply that every arithmetic operation must use a 512-bit internal arithmetic unit.

The vector register width defines architectural storage capacity.

The numeric operation defines the interpretation and precision of its elements.

### 4.2 Storage format and accumulator format are independent

The format used to store operands does not automatically determine the precision of intermediate products or accumulation.

Every arithmetic operation must identify its applicable precision contract.

### 4.3 No implicit numeric transformations

An implementation must not silently introduce:

- Unspecified truncation.
- Unspecified saturation.
- Unspecified intermediate rounding.
- Unspecified operand conversion.
- Unspecified precision reduction.
- Unspecified signedness changes.
- Unspecified reinterpretation of floating-point bit patterns.

### 4.4 No implementation-dependent arithmetic semantics

The architecture must not leave externally observable arithmetic behavior to implementation-dependent interpretation.

### 4.5 Explicit legal combinations

The existence of two supported formats does not imply that every operation between those formats is legal.

Legal operand, accumulator and result combinations must be explicitly defined by an approved numeric operation profile.

### 4.6 Reproducibility

The same architectural operation, input bit patterns and defined execution state must produce the same specified result and exception behavior.

Where an operation is intentionally permitted to have multiple results, the permitted result set and conditions must be explicitly specified.

### 4.7 Separation of arithmetic and transport

Memory, DMA, NoC and register transport must preserve numeric bit patterns unless an explicitly defined conversion operation is invoked.

Transport must not silently normalize, round, saturate or reinterpret numeric values.

### 4.8 Separation of architectural and implementation status

The architecture must distinguish the following states:

1. Evaluated: included in architectural research.
2. Proposed: a candidate definition exists but is not approved.
3. Specified: complete semantics have been documented.
4. Approved: formally accepted through architecture governance.
5. Implemented: present in a traceable implementation.
6. Functionally verified: passed the required functional verification.
7. Bit-exactly verified: passed complete bit-level verification where required.
8. Product-qualified: passed the applicable release qualification gates.

No capability may advance to a higher status without the required evidence and approval.

---

## 5. NUMERIC FORMAT ARCHITECTURE

### 5.1 Architectural evaluation set

The N200 redesign baseline includes the following seven formats for architectural evaluation:

| Format | Element Width | Category |
|---|---:|---|
| INT8 | 8 bits | Signed integer candidate |
| INT16 | 16 bits | Signed integer candidate |
| FP8 E4M3FN | 8 bits | Floating point |
| FP8 E5M2 | 8 bits | Floating point |
| FP16 | 16 bits | Floating point |
| BF16 | 16 bits | Floating point |
| FP32 | 32 bits | Floating point |

The seven formats constitute the global architectural evaluation set inherited from the Level 1 and Level 2 architecture documents.

Their inclusion does not independently prove implementation, verification or release support.

Each format must have an independently defined representation and arithmetic contract.

### 5.2 Format identity

FP8 E4M3FN and FP8 E5M2 are distinct numeric formats.

They must never be treated as interchangeable merely because both occupy eight bits.

FP16 and BF16 are also distinct formats.

Their encodings, precision characteristics, exceptional values and conversion semantics must be defined independently.

### 5.3 Integer format identity

INT8 and INT16 are signed integer format candidates.

The proposed default signed representation is two's complement.

Its normative adoption requires consistency with ISA v3.0.0 architectural state and operand interpretation.

The numeric architecture must define:

- Signed representation.
- Operand interpretation.
- Sign extension.
- Integer multiplication behavior.
- Integer addition and subtraction behavior.
- Overflow behavior.
- Conversion behavior.
- Accumulation behavior.
- Result narrowing behavior.

The use of an unsigned bit-vector for transport or intermediate representation must not change the architectural signed interpretation.

### 5.4 Floating-point format identity

Each floating-point format must define:

- Sign representation.
- Exponent representation.
- Significand or fraction representation.
- Exponent bias.
- Normalized number representation.
- Subnormal representation, where applicable.
- Zero representation.
- Infinity representation, where applicable.
- NaN representation, where applicable.
- Exceptional-value behavior.
- Rounding behavior.
- Overflow behavior.
- Underflow behavior.
- Conversion semantics.

### 5.5 Format-specific definition requirement

A format must not be declared fully specified until its complete encoding and arithmetic behavior have been documented.

A format name or element width is insufficient evidence of architectural completeness.

### 5.6 No implicit format equivalence

Two formats with the same storage width must not be assumed to have equivalent arithmetic behavior.

Any conversion between formats must be an explicitly defined numeric operation or an explicitly defined operation-level conversion behavior.

### 5.7 Format support classification

The architecture and implementation records must distinguish:

1. Architecturally evaluated.
2. Architecturally proposed.
3. Architecturally specified.
4. Architecturally approved.
5. Implemented.
6. Functionally verified.
7. Bit-exactly verified.
8. Approved for product release.

A format must not advance to a higher support classification without the required specification, evidence and approval.

---

## 6. INTEGER NUMERIC ARCHITECTURE

### 6.1 Integer operand interpretation

Integer operations must define operand width and signedness.

For INT8 and INT16, the proposed default interpretation is signed two's complement.

The exact normative interpretation must be coordinated with ISA v3.0.0.

The architectural operation must identify whether each source operand is signed or unsigned.

The physical representation of an operand must not be used to infer signedness.

### 6.2 Integer addition and subtraction

Integer addition and subtraction must define:

- Operand widths.
- Operand signedness.
- Result width.
- Sign interpretation.
- Carry behavior.
- Overflow behavior.
- Destination conversion or narrowing.
- Exception behavior, if any.

The architecture must distinguish arithmetic overflow from address arithmetic overflow and control-flow exceptions.

The result width must be explicitly identified by the operation profile.

### 6.3 Integer multiplication

Integer multiplication must define:

- Operand signedness.
- Operand widths.
- Mathematical product width.
- Product representation.
- Destination width.
- Result narrowing behavior.
- Overflow behavior.

The mathematical full-width product must be distinguished from any architecturally retained truncated result.

The implementation must not silently discard product bits before the specified result or accumulation stage.

### 6.4 Integer multiply-accumulate

Integer MAC must define:

- Multiplicand interpretation.
- Multiplier interpretation.
- Product precision.
- Accumulator width.
- Accumulator signedness.
- Accumulation operation.
- Overflow behavior.
- Result extraction.
- Result conversion.
- Destination writeback.

The accumulator width must not be inferred from the operand width.

Product formation and accumulator addition must be treated as distinct semantic stages unless an approved operation profile explicitly defines another behavior.

### 6.5 Integer overflow

The architecture must explicitly select the overflow model for every integer operation class.

Candidate models include:

- Modular wraparound.
- Saturation.
- Defined overflow exception.
- Full-width result without narrowing.

These models are not interchangeable.

No global integer overflow policy is approved merely by listing these candidates.

### 6.6 Proposed modular behavior

Modular arithmetic may be selected for specific integer operations.

Where selected, the operation must define its exact arithmetic width and modulus.

For an unsigned bit-vector representation of width W:

    result_bits = mathematical_result mod 2^W

For signed two's-complement interpretation, the resulting bit pattern must be interpreted according to the specified signed representation.

The applicable width W must be defined by the operation profile.

The equation defines a candidate bit-vector operation. It does not independently establish modular overflow for every N200 integer operation.

### 6.7 Saturating arithmetic

Saturating arithmetic must be explicitly identified as a distinct operation or operation mode.

It must define:

- Minimum representable result.
- Maximum representable result.
- Positive overflow behavior.
- Negative overflow behavior.
- Signedness.
- Result width.
- Interaction with accumulation.

No implicit saturation is permitted.

### 6.8 Integer accumulation width

The Level 2 master architecture requires evaluation of:

- INT32 accumulation.
- FP32 accumulation.
- Wider internal accumulation where justified.

The global integer accumulator width remains an open architectural decision.

The tensor proposal's 64-bit modular accumulator is a candidate for evaluation, not an approved global N200 rule.

The final decision must account for:

- INT8 operand products.
- INT16 operand products.
- Maximum supported reduction lengths.
- Worst-case positive accumulation.
- Worst-case negative accumulation.
- Required modular or saturating semantics.
- Scalar and vector compatibility.
- Tensor and systolic resource cost.
- Verification complexity.

No subsystem may independently declare a global accumulator width before this analysis is completed.

---

## 7. CROSS-FORMAT NUMERIC OPERATION RULES

### 7.1 Purpose

This section defines the common architectural rules governing numeric operands and results across the N200 execution architecture.

These rules establish consistency between scalar, vector and tensor operations.

They complement the integer-specific requirements in Section 6 and the floating-point requirements in Section 8.

### 7.2 Explicit Numeric Interpretation

Every arithmetic operation shall define the numeric interpretation of its operands.

The architecture shall distinguish:

- Signed integer operands.
- Unsigned integer operands, where supported.
- Floating-point operands.
- Accumulator representations.
- Result representations.

An operand's bit width alone shall not determine its numeric interpretation.

The interpretation shall be established by the operation's architectural definition and, where applicable, the ISA specification.

### 7.3 Mixed-Format Operations

Mixed-format arithmetic shall be permitted only when the corresponding operation profile explicitly defines it.

For each supported mixed-format operation, the specification shall establish:

- Source operand formats.
- Operand conversion requirements.
- Internal evaluation precision.
- Product precision, where applicable.
- Accumulator format, where applicable.
- Destination format.
- Rounding and exceptional-value behavior.

An implementation shall not silently promote, truncate, reinterpret, or convert operands to make an otherwise unsupported combination executable.

### 7.4 Explicit Conversion Requirements

Numeric conversion shall be treated as an explicitly defined architectural operation or as a conversion step expressly specified by an approved arithmetic profile.

Conversions shall define:

- Source format.
- Destination format.
- Sign interpretation.
- Precision loss.
- Rounding mode.
- Overflow behavior.
- Underflow behavior.
- Saturation behavior, where applicable.
- NaN and infinity handling, where applicable.

Bit reinterpretation and numeric conversion shall remain distinct operations.

### 7.5 Widening and Narrowing

Widening and narrowing conversions shall have explicitly defined semantics.

Widening shall not automatically imply exact preservation unless the source and destination representations guarantee it.

Narrowing shall specify how information loss is handled.

No execution unit shall introduce undocumented narrowing or widening stages.

### 7.6 Integer and Floating-Point Separation

Integer and floating-point representations shall remain architecturally distinct.

An integer bit pattern shall not be interpreted as a floating-point value without an explicitly defined conversion or reinterpretation operation.

Likewise, a floating-point representation shall not be treated as an integer numeric value merely because both occupy the same
number of bits.

### 7.7 Operation Profile Compatibility

Each supported arithmetic operation shall have an approved numeric profile.

A profile shall identify the legal combinations of:

- Operand formats.
- Operand signedness, where applicable.
- Result formats.
- Product precision.
- Intermediate precision.
- Accumulator precision.
- Rounding behavior.
- Overflow and underflow behavior.
- Exceptional-value behavior.
- Conversion requirements.

The architecture shall not assume that every possible combination of the seven baseline numeric formats is supported.

Unsupported combinations shall be rejected or handled according to explicitly defined architectural behavior.

### 7.8 Cross-Unit Consistency

Equivalent scalar, vector, and tensor operations shall implement consistent numeric semantics.

Where a subsystem requires specialized execution behavior, its specification shall explicitly identify the differences and demonstrate that they remain compatible with the global numeric contract.

A difference in execution topology, parallelism, pipeline depth, or internal datapath width shall not independently authorize a change in numeric semantics.

### 7.9 No Implicit Numeric Behavior

The following behaviors are prohibited unless explicitly authorized by an approved numeric profile:

- Implicit format conversion.
- Implicit signedness changes.
- Undocumented intermediate rounding.
- Undocumented saturation.
- Undocumented overflow handling.
- Implementation-dependent NaN propagation.
- Implementation-dependent subnormal handling.
- Silent loss of accumulator precision.

### 7.10 Verification Requirement

Cross-format numeric behavior shall be verified using reference models and deterministic test vectors.

Verification shall cover:

- Legal and illegal operand combinations.
- Widening and narrowing conversions.
- Signed and unsigned interpretation, where supported.
- Integer and floating-point separation.
- Scalar, vector, and tensor consistency.
- Boundary values and exceptional cases.

No numeric operation profile shall be considered implementation-qualified solely because its datapath has been implemented.


## 8. FLOATING-POINT NUMERIC ARCHITECTURE

### 8.1 General Requirements

The N200 architecture shall define deterministic floating-point behavior across scalar, vector, and tensor execution.

Each supported floating-point format shall specify:

- Exact bit-level representation.
- Sign, exponent, and fraction fields.
- Exponent bias.
- Normal and subnormal representations.
- Positive and negative zero.
- Infinity representation, where supported.
- NaN representation and propagation.
- Rounding behavior.
- Overflow behavior.
- Underflow behavior.
- Conversion semantics.
- Product precision.
- Accumulator compatibility.
- Result representation.

The architecture shall distinguish format encoding from arithmetic operation semantics.

A format definition alone does not establish support for every arithmetic operation.

### 8.2 FP8 E4M3FN

#### 8.2.1 Format Definition

FP8 E4M3FN is an 8-bit finite-oriented floating-point format.

| Property | Definition |
|---|---|
| Total width | 8 bits |
| Sign width | 1 bit |
| Exponent width | 4 bits |
| Fraction width | 3 bits |
| Exponent bias | 7 |
| Exponent field | 4 bits |
| Fraction field | 3 bits |
| Infinity | Not represented |
| NaN | Supported |
| Subnormal values | Supported |
| Maximum finite magnitude | 448 |

The proposed encoding follows the commonly used E4M3FN finite-number convention.

#### 8.2.2 Field Interpretation

The 8-bit representation is divided into:

- One sign bit.
- Four exponent bits.
- Three fraction bits.

For normal finite values, the exponent field is interpreted using bias 7.

The mathematical value is:

    value = (-1)^sign * 2^(exponent - 7) * (1 + fraction / 8)

For subnormal values, the exponent field is zero and the significand does not include the implicit leading one:

    value = (-1)^sign * 2^(1 - 7) * (fraction / 8)

The all-zero exponent and all-zero fraction encodings represent signed zero.

#### 8.2.3 Exceptional Encoding

E4M3FN does not represent positive or negative infinity.

The exponent-all-ones region is not interpreted as an IEEE binary floating-point infinity region.

The reserved NaN encoding shall follow the selected E4M3FN reference convention.

The exact NaN bit pattern, signaling behavior, payload preservation, and canonicalization policy must be frozen in the N200 bit-level format profile before normative approval.

No implementation may infer infinity from an E4M3FN bit pattern.

#### 8.2.4 Overflow

The maximum finite magnitude is 448 under the proposed encoding.

An arithmetic result outside the representable finite range requires an explicitly approved overflow policy.

Possible policies include:

- Conversion to the maximum finite magnitude.
- Conversion to NaN.
- A defined overflow exception or status.
- Another explicitly specified result policy.

These alternatives are not interchangeable.

The N200 architecture has not yet approved a global E4M3FN overflow policy.

#### 8.2.5 Required Verification

Verification shall include:

- All 256 possible bit patterns.
- Positive and negative zero.
- Normal values.
- Subnormal values.
- Maximum finite values.
- Reserved NaN encoding.
- Rounding boundaries.
- Overflow boundaries.
- Conversion to and from other supported formats.

### 8.3 FP8 E5M2

#### 8.3.1 Format Definition

FP8 E5M2 is an 8-bit floating-point format.

| Property | Definition |
|---|---|
| Total width | 8 bits |
| Sign width | 1 bit |
| Exponent width | 5 bits |
| Fraction width | 2 bits |
| Exponent bias | 15 |
| Infinity | Supported |
| NaN | Supported |
| Subnormal values | Supported |

The proposed encoding follows the IEEE-754-like binary floating-point representation used by the E5M2 format family.

#### 8.3.2 Field Interpretation

The 8-bit representation contains:

- One sign bit.
- Five exponent bits.
- Two fraction bits.

For normal finite values:

    value = (-1)^sign * 2^(exponent - 15) * (1 + fraction / 4)

For subnormal values:

    value = (-1)^sign * 2^(1 - 15) * (fraction / 4)

The all-zero exponent and fraction fields represent positive or negative zero according to the sign bit.

The all-ones exponent field with zero fraction represents positive or negative infinity.

The all-ones exponent field with nonzero fraction represents NaN.

#### 8.3.3 Exceptional Values

The architecture shall distinguish:

- Positive zero.
- Negative zero.
- Positive infinity.
- Negative infinity.
- Quiet NaN.
- Signaling NaN, if supported by the selected profile.
- Normal finite values.
- Subnormal finite values.

The exact NaN payload and signaling behavior remain subject to the global floating-point policy.

#### 8.3.4 Required Verification

Verification shall cover:

- All 256 bit patterns.
- Normal and subnormal values.
- Signed zero.
- Infinity.
- NaN.
- Rounding boundaries.
- Overflow and underflow.
- Conversion to and from other supported formats.

### 8.4 FP16

#### 8.4.1 Format Definition

FP16 shall use the IEEE 754 binary16 representation.

| Property | Definition |
|---|---|
| Total width | 16 bits |
| Sign width | 1 bit |
| Exponent width | 5 bits |
| Fraction width | 10 bits |
| Exponent bias | 15 |
| Infinity | Supported |
| NaN | Supported |
| Subnormal values | Supported |

#### 8.4.2 Field Interpretation

For normal finite values:

    value = (-1)^sign * 2^(exponent - 15) * (1 + fraction / 1024)

For subnormal values:

    value = (-1)^sign * 2^(1 - 15) * (fraction / 1024)

The exponent-all-ones encoding distinguishes infinity and NaN according to the binary16 representation.

The exponent-zero encoding distinguishes signed zero and subnormal values.

#### 8.4.3 Arithmetic Precision

FP16 storage precision shall remain independent of internal arithmetic precision.

An operation using FP16 operands may use a wider product or accumulator representation only when its numeric operation profile explicitly defines that behavior.

The architecture shall not assume FP16 accumulation merely because operands are FP16.

#### 8.4.4 Required Verification

Verification shall include:

- All representable encoding classes.
- Normal values.
- Subnormal values.
- Signed zero.
- Infinity.
- NaN.
- Overflow.
- Underflow.
- Rounding.
- Conversion boundaries.
- Arithmetic result precision.

### 8.5 BF16

#### 8.5.1 Format Definition

BF16 shall use the bfloat16 representation.

| Property | Definition |
|---|---|
| Total width | 16 bits |
| Sign width | 1 bit |
| Exponent width | 8 bits |
| Fraction width | 7 bits |
| Exponent bias | 127 |
| Infinity | Supported |
| NaN | Supported |
| Subnormal values | Supported |

#### 8.5.2 Field Interpretation

For normal finite values:

    value = (-1)^sign * 2^(exponent - 127) * (1 + fraction / 128)

For subnormal values:

    value = (-1)^sign * 2^(1 - 127) * (fraction / 128)

The exponent-all-ones encoding distinguishes infinity and NaN according to the selected BF16 representation convention.

The exponent-zero encoding distinguishes signed zero and subnormal values.

#### 8.5.3 Arithmetic Precision

BF16 shall remain distinct from FP16.

Its exponent range and fraction precision differ from binary16.

BF16 storage precision shall not determine accumulator precision.

The accumulator format must be specified by the applicable arithmetic profile.

#### 8.5.4 Required Verification

Verification shall include:

- Normal values.
- Subnormal values.
- Signed zero.
- Infinity.
- NaN.
- Rounding boundaries.
- Overflow and underflow.
- Conversion to and from FP32.
- Arithmetic and accumulation precision.

### 8.6 FP32

#### 8.6.1 Format Definition

FP32 shall use the IEEE 754 binary32 representation.

| Property | Definition |
|---|---|
| Total width | 32 bits |
| Sign width | 1 bit |
| Exponent width | 8 bits |
| Fraction width | 23 bits |
| Exponent bias | 127 |
| Infinity | Supported |
| NaN | Supported |
| Subnormal values | Supported |

#### 8.6.2 Field Interpretation

For normal finite values:

    value = (-1)^sign * 2^(exponent - 127) * (1 + fraction / 2^23)

For subnormal values:

    value = (-1)^sign * 2^(1 - 127) * (fraction / 2^23)

The exponent-all-ones encoding distinguishes infinity and NaN according to binary32.

The exponent-zero encoding distinguishes signed zero and subnormal values.

#### 8.6.3 Architectural Role

FP32 is included as a candidate:

- Operand format.
- Intermediate format.
- Accumulator format.
- Result format.
- Conversion destination.

Its use in each execution subsystem must be explicitly defined by the corresponding approved operation profile.

The inclusion of FP32 does not automatically authorize every scalar, vector or tensor operation to use FP32.

### 8.7 Floating-Point Format Summary

| Format | Width | Exponent | Fraction | Bias | Subnormal | Infinity |
|---|---:|---:|---:|---:|---|---|
| FP8 E4M3FN | 8 | 4 | 3 | 7 | Yes | No |
| FP8 E5M2 | 8 | 5 | 2 | 15 | Yes | Yes |
| FP16 | 16 | 5 | 10 | 15 | Yes | Yes |
| BF16 | 16 | 8 | 7 | 127 | Yes | Yes |
| FP32 | 32 | 8 | 23 | 127 | Yes | Yes |

### 8.8 Format Encoding Freeze

Before normative approval, each floating-point format shall have a frozen bit-level profile.

The profile shall identify:

- Reference format convention.
- Exact encoding.
- Reserved encodings.
- NaN representation.
- NaN payload policy.
- Signaling behavior.
- Signed-zero behavior.
- Subnormal behavior.
- Infinity behavior.
- Rounding requirements.
- Overflow and underflow behavior.

Any deviation from a referenced format convention must be explicitly documented.

A format shall not be described as IEEE 754 compliant unless the applicable requirements and conformance scope have been established.

### 8.9 Floating-Point Exceptional-Value Policy

The global floating-point policy shall define the behavior of:

- NaN operands.
- Infinity operands.
- Zero operands.
- Positive and negative zero.
- Invalid operations.
- Division by zero, if division is supported.
- Overflow.
- Underflow.
- Subnormal inputs and outputs.

The policy must define which conditions produce:

- A numeric result.
- NaN.
- Infinity.
- A status flag.
- An architectural exception.

The policy must distinguish a representable exceptional value from an execution exception.

No global exception-flag architecture is approved by this section.

### 8.10 Floating-Point Verification Requirement

Each format shall be verified independently using an authoritative bit-level reference model.

Verification shall include:

- Exhaustive input encoding tests where practical.
- Boundary-value tests.
- Normal and subnormal cases.
- Signed zero.
- Infinity and NaN.
- Rounding modes.
- Overflow and underflow.
- Conversion behavior.
- Operation-specific product precision.
- Accumulator precision.
- Result encoding.

Cross-format verification shall be performed only for combinations explicitly defined by approved operation profiles.

---

## 9. FLOATING-POINT ROUNDING ARCHITECTURE

### 9.1 General Requirement

Floating-point rounding shall be deterministic and explicitly specified.

No execution unit may select an undocumented rounding mode.

Rounding behavior must be defined independently for:

- Arithmetic results.
- Product formation.
- Accumulation.
- Format conversion.
- Result narrowing.
- Intermediate precision reduction.

### 9.2 Candidate Rounding Modes

The architecture shall evaluate the following rounding modes:

1. Round to nearest, ties to even (RNE).
2. Round toward zero (RTZ).
3. Round toward positive infinity (RUP).
4. Round toward negative infinity (RDN).
5. Round to nearest, ties away from zero, if justified by workload and compatibility requirements.

The candidate set does not mean that all modes must be implemented in hardware.

The final supported modes must be selected through architecture governance.

### 9.3 Rounding Profile

Each approved floating-point operation profile shall identify:

- Input precision.
- Exact or intermediate operation precision.
- Rounding mode.
- Rounding point.
- Destination precision.
- Tie handling.
- Overflow interaction.
- Underflow interaction.
- Exceptional-value interaction.

### 9.4 Intermediate Rounding

Intermediate rounding shall not be introduced unless required by the approved operation profile.

An implementation shall not change the architectural result by adding undocumented intermediate precision reduction.

### 9.5 Conversion Rounding

Every floating-point conversion shall specify its rounding mode.

If the ISA exposes a rounding control, the ISA specification shall define its encoding and architectural state behavior.

This document defines the arithmetic meaning of the selected mode, not its instruction encoding.

### 9.6 Rounding Determinism

For a given operation profile and identical input bit patterns, rounding shall produce the same specified result across conforming implementations.

### 9.7 Rounding Verification

Verification shall include:

- Exact representable results.
- Values between adjacent representable numbers.
- Halfway cases.
- Positive and negative values.
- Tie cases.
- Values near zero.
- Values near maximum finite magnitude.
- Overflow and underflow boundaries.
- Conversion between all approved format pairs.

### 9.8 Pending Approval

No global rounding mode is approved by this document revision.

RNE remains a candidate requiring explicit approval.

---

## 10. FLOATING-POINT OVERFLOW AND UNDERFLOW

### 10.1 General Requirement

Floating-point overflow and underflow behavior shall be explicitly defined for every approved operation profile.

The architecture shall distinguish:

- Arithmetic overflow.
- Conversion overflow.
- Arithmetic underflow.
- Conversion underflow.
- Intermediate overflow.
- Accumulator overflow.

### 10.2 Overflow

Overflow occurs when the exact or specified intermediate result exceeds the representable range of the destination format under the applicable operation semantics.

The overflow policy must define:

- Result representation.
- Infinity generation, where supported.
- Maximum finite result behavior.
- NaN behavior, where applicable.
- Status or exception behavior.
- Interaction with rounding mode.

E4M3FN requires a format-specific policy because it does not represent infinity.

### 10.3 Underflow

Underflow behavior must define:

- Subnormal result generation.
- Rounding near zero.
- Signed-zero generation.
- Whether subnormal results are preserved.
- Whether any flush-to-zero mode is supported.
- Status or exception behavior.

Subnormal input handling and subnormal output handling must be specified separately.

### 10.4 Flush-to-Zero

Flush-to-zero (FTZ) and denormals-are-zero (DAZ) are not assumed to be enabled.

If either behavior is supported, its scope and control mechanism must be explicitly defined.

No execution unit may silently flush subnormal values.

### 10.5 Pending Approval

The global overflow, underflow, FTZ and DAZ policies remain pending.

Their final definitions must be consistent across scalar, vector and tensor execution.

---


## 11. ACCUMULATOR ARCHITECTURE

### 11.1 Accumulator Independence

Accumulator precision shall be architecturally independent of:

- Scalar register width.
- Vector register width.
- Input operand width.
- Tensor processing element width.
- Memory transaction width.
- Physical datapath width.

A 512-bit vector register does not imply a 512-bit arithmetic accumulator.

Likewise, a 16-bit input format does not imply a 16-bit accumulation path.

Accumulator representation and precision shall be defined by the approved numeric operation profile.

### 11.2 Integer Accumulator Candidates

The architecture shall evaluate the following accumulator classes:

- INT32.
- Wider internal integer accumulation where justified by the operation and workload.

The tensor specification's proposed 64-bit modular accumulator remains a candidate for evaluation.

It is not a globally approved N200 accumulator rule.

The final selection shall consider:

- INT8 operand products.
- INT16 operand products.
- Maximum reduction lengths.
- Worst-case positive accumulation.
- Worst-case negative accumulation.
- Required overflow semantics.
- Scalar and vector compatibility.
- Tensor and systolic resource requirements.
- Verification complexity.

No subsystem shall independently establish a global accumulator width.

### 11.3 Floating-Point Accumulator Candidates

The architecture shall evaluate:

- FP32 accumulation.
- Wider internal floating-point accumulation where justified.

The selection shall consider:

- Input format.
- Product precision.
- Maximum reduction length.
- Numerical error.
- Throughput.
- Hardware complexity.
- Reproducibility requirements.
- Cross-subsystem consistency.

The architecture shall not assume that every floating-point operation uses the same accumulator format.

### 11.4 Accumulator Operation Contract

Each approved accumulation profile shall define:

1. Input operand formats.
2. Product representation.
3. Accumulator representation.
4. Accumulation operation.
5. Intermediate precision.
6. Intermediate rounding, if any.
7. Overflow and underflow behavior.
8. Final conversion.
9. Destination representation.
10. Writeback behavior.

An implementation shall not introduce undocumented precision reduction or intermediate rounding.

### 11.5 Accumulator Initialization

Every accumulation operation shall define how its accumulator is initialized.

The operation profile shall specify whether initialization uses:

- An explicit source operand.
- An architectural accumulator value.
- A defined numeric identity.
- Another explicitly specified initialization mechanism.

The initialization mechanism shall not be inferred from an implementation's reset value.

### 11.6 Accumulator Overflow

Integer and floating-point accumulator overflow shall follow their respective approved numeric policies.

The architecture shall distinguish:

- Product overflow.
- Intermediate accumulation overflow.
- Final result overflow.
- Destination conversion overflow.

No accumulator implementation may silently substitute saturation for modular arithmetic, or modular arithmetic for saturation.

### 11.7 Final Conversion and Writeback

Accumulation and destination conversion shall be separate architectural stages.

The operation profile shall identify:

- Accumulator format.
- Accumulated value.
- Final rounding mode.
- Destination format.
- Overflow and underflow handling.
- Writeback representation.

The implementation shall preserve the specified result through the complete writeback path.

---

## 12. FUSED MULTIPLY-ADD ARCHITECTURE

### 12.1 Definition

Fused Multiply-Add (FMA) is a candidate arithmetic primitive:

    R = A × B + C

Its defining property is that multiplication and addition are evaluated as a fused operation with a single final rounding at the specified result precision.

This differs from independently rounding the multiplication result before performing the addition.

### 12.2 FMA Operation Contract

Every approved FMA profile shall define:

- Input formats for A, B, and C.
- Operand interpretation.
- Product evaluation precision.
- Accumulator precision.
- Destination format.
- Rounding mode.
- Overflow behavior.
- Underflow behavior.
- NaN and infinity behavior.
- Signed-zero behavior.

### 12.3 Fused and Non-Fused Semantics

The architecture shall preserve the distinction between:

- Fused multiplication and addition.
- Independently rounded multiplication followed by addition.

These operations shall not be treated as automatically equivalent.

An implementation shall not silently fuse or unfuse an operation when doing so changes the architectural result.

### 12.4 Cross-Subsystem Consistency

Scalar, vector, and tensor FMA implementations shall follow the same approved numeric profile whenever they implement the same architectural operation.

A tensor processing element shall not independently choose:

- Different product precision.
- Different accumulator precision.
- Different rounding behavior.
- Different exceptional-value semantics.

Any intentional difference shall be explicitly defined and approved.

### 12.5 FMA Qualification

FMA shall remain a proposed capability until:

1. Its numeric semantics are approved.
2. Supported format combinations are specified.
3. Product and accumulator precision are established.
4. An independent reference model is available.
5. Bit-exact or explicitly bounded verification is completed.
6. Scalar, vector, and tensor consistency is demonstrated.

This section does not assign instruction encodings or authorize an FMA instruction in ISA v3.

---

## 13. NUMERIC CONVERSION ARCHITECTURE

### 13.1 General Requirements

Numeric conversions shall be deterministic and explicitly defined.

Every approved conversion profile shall specify:

- Source format.
- Destination format.
- Source interpretation.
- Destination interpretation.
- Precision preservation or loss.
- Rounding mode.
- Overflow behavior.
- Underflow behavior.
- Exceptional-value handling.
- Saturation behavior, where applicable.

Conversions shall not depend on undocumented implementation details.

### 13.2 Integer-to-Integer Conversion

Integer conversions shall explicitly define source and destination widths and signedness.

The architecture shall distinguish:

- Widening conversions.
- Narrowing conversions.
- Signed-to-unsigned conversions.
- Unsigned-to-signed conversions, where supported.
- Bit-preserving reinterpretation.

Widening a signed integer shall preserve its numeric value through the approved sign-extension semantics.

Widening an unsigned integer shall preserve its numeric value through the approved zero-extension semantics.

Narrowing conversions shall specify whether the result uses:

- Modular truncation.
- Saturation.
- A defined exception.
- Another explicitly approved rule.

No narrowing behavior shall be assumed globally.

### 13.3 Floating-Point-to-Floating-Point Conversion

Floating-point conversions shall explicitly define:

- Source format.
- Destination format.
- Rounding mode.
- Overflow behavior.
- Underflow behavior.
- NaN conversion behavior.
- Infinity conversion behavior.
- Signed-zero preservation.
- Subnormal handling.

Conversion between FP8 E4M3FN, FP8 E5M2, FP16, BF16, and FP32 shall not be assumed to be lossless.

The implementation shall not silently substitute a different destination format.

### 13.4 Integer-to-Floating-Point Conversion

Integer-to-floating-point conversion shall define:

- Integer signedness.
- Integer source width.
- Floating-point destination format.
- Rounding mode.
- Behavior when the integer cannot be represented exactly.
- Overflow behavior, if applicable.

The conversion shall preserve the numeric value to the maximum extent permitted by the destination format and selected rounding mode.

### 13.5 Floating-Point-to-Integer Conversion

Floating-point-to-integer conversion shall define:

- Destination integer width.
- Destination signedness.
- Fractional-value handling.
- Rounding or truncation behavior.
- NaN handling.
- Infinity handling.
- Out-of-range behavior.

The architecture shall not assume that floating-point-to-integer conversion automatically truncates toward zero.

Invalid or out-of-range conversions shall follow an explicitly approved architectural policy.

### 13.6 Bit Reinterpretation

Bit reinterpretation shall preserve the original bit pattern without performing numeric conversion.

It shall remain distinct from arithmetic conversion.

Every reinterpretation operation shall identify:

- Source representation.
- Destination representation.
- Width requirements.
- Permitted use.
- Architectural result.

A bit reinterpretation shall not perform rounding, saturation, normalization, or numeric range conversion.

### 13.7 Conversion Composition

When multiple conversions occur in one execution path, their order shall be defined.

The architecture shall not assume that two consecutive conversions are equivalent to a direct conversion between the original and final formats.

Where intermediate rounding changes the result, the execution contract shall preserve that distinction.

### 13.8 Conversion Compatibility

A conversion shall be considered architecturally supported only when its complete conversion profile is defined and approved.

The existence of source and destination formats does not automatically establish a legal conversion path.

### 13.9 Transport Versus Conversion

Memory, DMA, NoC, register files, and internal transport interfaces shall preserve numeric bit patterns.

Transport shall not perform implicit numeric conversion.

Any conversion occurring during loading, execution, or writeback shall be an explicitly defined architectural operation or an approved operation-profile stage.

---

## 14. EXCEPTIONAL FLOATING-POINT VALUE SEMANTICS

### 14.1 General Requirement

The numeric architecture shall define deterministic handling of exceptional floating-point values.

These include:

- Positive infinity.
- Negative infinity.
- NaN.
- Positive zero.
- Negative zero.
- Invalid arithmetic conditions.
- Division by zero, if division is supported.

The exact behavior shall be defined by format and operation profile.

### 14.2 Infinity

Infinity shall be supported only by formats whose representation explicitly provides it.

The proposed baseline distinguishes:

- FP8 E5M2: infinity representation available.
- FP16: infinity representation available.
- BF16: infinity representation available.
- FP32: infinity representation available.
- FP8 E4M3FN: infinity representation unavailable.

Operations producing an infinite mathematical result in E4M3FN require an explicitly approved destination overflow policy.

No implementation may encode infinity into E4M3FN by assuming IEEE binary floating-point infinity semantics.

### 14.3 NaN Recognition

Every approved floating-point format shall define its NaN encodings.

The architecture shall establish:

- Which bit patterns represent NaN.
- Whether quiet and signaling NaNs are distinguished.
- Whether signaling NaNs are supported.
- Whether NaN payloads are preserved.
- Whether NaNs are canonicalized.
- How NaNs are converted between formats.

For E4M3FN, the reserved NaN encoding shall follow the selected finite-only format convention.

The exact bit-level NaN policy remains pending approval.

### 14.4 NaN Propagation

NaN propagation shall be deterministic for each approved operation profile.

The profile shall define:

- Result when one operand is NaN.
- Result when multiple operands are NaN.
- Payload selection, if applicable.
- Sign handling, if applicable.
- Signaling behavior, if applicable.
- Conversion behavior.

The architecture shall not assume identical NaN payload preservation across different formats.

### 14.5 Signed Zero

Positive and negative zero shall remain distinguishable where supported by the format.

Each approved operation profile shall define whether the sign of zero is:

- Preserved.
- Changed according to the mathematical operation.
- Determined by the rounding mode.
- Ignored for that operation.

Conversions shall define whether signed-zero information is preserved.

An implementation shall not normalize negative zero to positive zero without explicit authorization.

### 14.6 Invalid Operations

Invalid arithmetic conditions shall have explicitly defined results and status behavior.

Examples include:

- Zero divided by zero, if division is supported.
- Infinity multiplied by zero.
- Invalid infinity arithmetic.
- Operations involving signaling NaNs, if supported.

This list is illustrative. It does not establish an instruction set or mandate operations not otherwise approved.

### 14.7 Exception Visibility

The architecture shall determine which exceptional conditions are:

- Architecturally visible.
- Recorded in status state.
- Handled internally.
- Permitted to propagate as numeric results.

The final exception mechanism shall be coordinated with the global N200 architectural state and ISA specifications.

This numeric specification does not independently define exception register layouts, instruction encodings, or retirement behavior.

### 14.8 Exceptional-Value Determinism

Equivalent operations using the same approved profile and identical input bit patterns shall follow the same exceptional-value rules across scalar, vector, and tensor execution.

Any permitted difference shall be explicitly specified and verified.

---

## 15. NUMERIC FORMAT COMPATIBILITY MATRIX

### 15.1 Purpose

The N200 architecture shall maintain an explicit compatibility matrix for supported numeric operation profiles.

The existence of two formats in the architectural evaluation set does not automatically establish that operations between them are supported.

### 15.2 Required Matrix Dimensions

The compatibility matrix shall identify:

- Source operand A format.
- Source operand B format.
- Source operand C format, where applicable.
- Operation class.
- Product precision.
- Intermediate precision.
- Accumulator format.
- Result format.
- Conversion requirements.
- Rounding mode.
- Overflow behavior.
- Underflow behavior.
- Exceptional-value behavior.
- Verification status.

### 15.3 Compatibility Status

Each combination shall be classified as one of the following:

| Status | Meaning |
|---|---|
| Evaluated | Identified for architectural analysis |
| Proposed | Under architectural consideration |
| Specified | Complete operation semantics documented |
| Approved | Authorized through architecture governance |
| Unsupported | Explicitly excluded |
| Pending | Requires further specification or approval |

A combination shall not be classified as approved solely because its component formats are present in this document.

### 15.4 Initial Compatibility Baseline

At document version 0.1.1, the seven numeric formats constitute an architectural evaluation baseline.

No complete cross-format compatibility matrix is approved.

In particular:

- Not every FP8-to-FP32 combination is authorized.
- Not every mixed integer/floating-point operation is authorized.
- Not every format is required to support every arithmetic operation.
- No universal accumulator width is established.
- No universal product precision is established.
- No universal conversion path is established.

### 15.5 Operation-Specific Compatibility

Compatibility shall be established independently for each operation class.

Examples include:

- Addition.
- Subtraction.
- Multiplication.
- Multiply-accumulate.
- Fused multiply-add.
- Reduction.
- Numeric conversion.
- Comparison, where supported.

Each operation shall have its own approved operand, intermediate, accumulator, and result requirements.

### 15.6 Compatibility Matrix Approval

The compatibility matrix shall be completed before implementation qualification.

Every approved entry shall reference:

- Its numeric operation profile.
- Its applicable rounding policy.
- Its overflow and underflow policy.
- Its exceptional-value policy.
- Its reference model.
- Its verification evidence.

Unsupported combinations shall have explicit rejection or architectural handling semantics.

---

## 16. NUMERIC OPERATION PROFILE ARCHITECTURE

### 16.1 Purpose

An operation profile is the authoritative definition of the numeric behavior of a specific arithmetic operation and format combination.

The operation profile connects global numeric rules to scalar, vector, and tensor execution.

It prevents an execution subsystem from independently selecting precision, rounding, or conversion behavior.

### 16.2 Required Profile Fields

Every operation profile shall specify:

1. Unique profile identifier.
2. Operation class.
3. Applicable execution subsystems.
4. Source operand formats.
5. Source operand interpretation.
6. Product precision, where applicable.
7. Intermediate precision.
8. Accumulator representation, where applicable.
9. Accumulation semantics, where applicable.
10. Rounding mode.
11. Rounding points.
12. Overflow behavior.
13. Underflow behavior.
14. Exceptional-value behavior.
15. Result format.
16. Final conversion semantics.
17. Writeback representation.
18. Verification requirements.
19. Approval status.

### 16.3 Profile Completeness

A profile shall not be approved while any behavior affecting an architecturally observable result remains undefined.

An implementation shall not fill missing profile fields using undocumented defaults.

### 16.4 Scalar, Vector, and Tensor Application

A profile may be shared across multiple execution subsystems.

Where the same arithmetic operation is implemented in scalar, vector, and tensor execution, the same numeric contract shall apply unless a documented and approved distinction exists.

Differences in execution topology, parallelism, pipeline depth, or physical datapath width shall not independently authorize different numeric results.

### 16.5 Unsupported Profiles

If an operation and format combination lacks an approved profile, it shall not be treated as an available architectural capability.

The applicable ISA and subsystem specifications shall define how unsupported operations are rejected or otherwise handled.

### 16.6 Profile Versioning

Operation profiles shall be version-controlled.

A change affecting operand interpretation, product precision, accumulation, rounding, conversion, overflow, underflow, or exceptional values shall require:

- Profile revision.
- Compatibility analysis.
- Reference-model update.
- Verification impact assessment.
- Architecture approval where required.

---

## 17. ACCUMULATION ORDER AND NUMERIC REPRODUCIBILITY

### 17.1 General Requirement

Operations involving multiple accumulated terms shall define their accumulation semantics.

The numeric result shall not depend on undocumented execution scheduling or resource organization.

### 17.2 Reduction Order

Each approved reduction profile shall define whether the accumulation order is:

- Fixed and deterministic.
- Defined by an architectural reduction tree.
- Permitted to vary within an explicitly approved numerical equivalence bound.

No unspecified reduction ordering is permitted where it can change an architecturally observable result.

### 17.3 Parallel Accumulation

Parallel tensor execution may process multiple terms concurrently.

However, concurrency shall not silently change:

- Product precision.
- Accumulator precision.
- Rounding points.
- Overflow behavior.
- Exceptional-value behavior.
- Final result conversion.

The numeric contract shall remain independent of the number of physical processing elements unless the approved profile explicitly defines otherwise.

### 17.4 Reproducibility Classes

Every approved accumulation profile shall identify its reproducibility requirement.

Candidate classes include:

| Class | Requirement |
|---|---|
| Bit-exact | Identical input bits and architectural state produce identical result bits |
| Deterministic | Result is repeatable under the specified execution configuration |
| Bounded numerical equivalence | Result may vary only within an explicitly defined numerical bound |

These classes are alternatives requiring operation-specific selection.

No global reproducibility class is approved by this section.

### 17.5 Numerical Equivalence. 

Where bounded numerical equivalence is permitted, the profile shall define:

- Absolute error bound.
- Relative error bound.
- ULP-based bound, if applicable.
- Exceptional-value comparison rules.
- Signed-zero comparison rules.
- Applicable input domain.
- Applicable execution configurations.

A statement such as "numerically close" is not a valid verification criterion.

### 17.6 Cross-Configuration Consistency

Verification shall compare approved operations across relevant execution configurations.

For tensor execution, this may include:

- Different tile dimensions.
- Different processing-element counts.
- Different legal reduction partitions.
- Different supported execution schedules.

Any permitted numerical variation shall remain within the approved profile.

### 17.7 Qualification Requirement

Accumulation and reduction behavior shall not be considered qualified until:

1. The operation profile is approved.
2. Reduction semantics are fully specified.
3. An independent reference model exists.
4. Directed and randomized tests pass.
5. Reproducibility requirements are demonstrated.
6. Scalar, vector, and tensor consistency is established where applicable.

---


## 18. NUMERIC VERIFICATION ARCHITECTURE

### 18.1 Verification Objectives

The N200 numeric architecture shall be verified through deterministic, reproducible, and independently referenceable tests.

Verification shall establish that scalar, vector, and tensor execution paths implement their approved numeric operation profiles correctly.

A passing test suite shall not be interpreted as proof of:

- Physical timing.
- Synthesis quality.
- Physical-design closure.
- Silicon readiness.
- Achievement of the 300 MHz target.

### 18.2 Independent Reference Models

Each approved numeric operation profile shall have an independent reference model.

Reference models shall define:

- Input interpretation.
- Intermediate precision.
- Operation semantics.
- Product precision, where applicable.
- Accumulator behavior.
- Rounding.
- Overflow.
- Underflow.
- Exceptional values.
- Result representation.
- Final conversion.

Reference models shall not simply reproduce the implementation's internal algorithm when that algorithm is the subject of verification.

The reference model shall be independently reviewable and reproducible.

### 18.3 Bit-Exact Verification

Where the architectural contract requires bit-exact results, verification shall compare the complete result bit pattern.

This includes:

- Sign.
- Exponent.
- Fraction.
- Integer result bits.
- Signed-zero representation.
- NaN representation where canonicalization is specified.
- Architectural status results where applicable.

Numerical closeness alone shall not satisfy a bit-exact requirement.

### 18.4 Boundary Testing

Every approved numeric profile shall include boundary tests covering:

- Minimum and maximum representable values.
- Positive and negative zero.
- Integer overflow boundaries.
- Floating-point overflow boundaries.
- Normal/subnormal transitions.
- Rounding ties.
- Conversion boundaries.
- NaN and infinity cases where supported.
- Accumulator limits.
- Reduction-length boundaries.

### 18.5 Directed and Randomized Testing

Verification shall combine:

- Directed test vectors.
- Boundary-focused test vectors.
- Randomized operand generation.
- Differential testing against independent reference models.
- Regression testing.
- Cross-configuration testing.

Randomized testing shall use reproducible seeds and retain sufficient execution information to reproduce failures.

### 18.6 Scalar Verification

Scalar verification shall establish correctness of every approved scalar numeric operation and conversion.

It shall cover:

- Operand interpretation.
- Arithmetic results.
- Product precision.
- Conversion behavior.
- Rounding.
- Overflow and underflow.
- Exceptional values.
- Accumulation semantics.
- Result representation.

### 18.7 Vector Verification

Vector verification shall establish that every active lane follows the approved numeric profile.

It shall include:

- Supported element formats.
- Lane independence.
- Masked execution.
- Tail handling.
- Accumulation.
- Result writeback.
- Boundary conditions across lanes.
- Consistency with scalar reference results.
- Correct preservation of inactive lanes where required by the vector architecture.

The 512-bit vector register architecture shall not be considered numerically qualified merely because a 512-bit datapath exists.

### 18.8 Tensor Verification

Tensor verification shall establish correctness across complete tensor operations.

It shall include:

- Operand format compatibility.
- Product precision.
- Accumulator precision.
- FMA behavior where supported.
- Reduction ordering.
- Accumulation boundaries.
- Result conversion.
- Writeback correctness.
- Numerical consistency across execution configurations.
- General matrix and tensor inputs.

Verification shall not rely exclusively on identity matrices, zero matrices, or trivial examples.

### 18.9 Cross-Unit Consistency

Equivalent operations executed through scalar, vector, and tensor paths shall be compared against their approved reference profiles.

Where bit-exact equality is required, complete bit patterns shall match.

Where different reduction structures are explicitly permitted, the applicable operation profile shall define the numerical equivalence criterion before implementation qualification.

### 18.10 Verification Evidence

Every approved numeric operation profile shall have:

- A defined test suite.
- An independent reference model.
- Reproducible test inputs.
- Expected outputs.
- Execution logs.
- Pass/fail results.
- Traceable implementation version.
- Documented verification coverage.
- Reviewable evidence of unresolved failures, if any.

Changes to numeric semantics shall require corresponding reference-model and regression updates.

### 18.11 Verification Classification

Verification evidence shall distinguish:

1. Specification review completed.
2. Reference model completed.
3. Directed verification completed.
4. Randomized verification completed.
5. Regression verification completed.
6. Bit-exact verification completed, where required.
7. Cross-subsystem verification completed.
8. Product qualification completed.

Completion of one stage shall not imply completion of subsequent stages.

---

## 19. RELATIONSHIP WITH N200 ISA V3

### 19.1 Separation of Responsibilities

This document defines the global numeric architecture.

The ISA specification defines the architectural instruction interface and its operation-level requirements.

Subsystem specifications define how the numeric contract applies to their execution structures.

RTL implementation realizes the approved architectural requirements.

These responsibilities shall remain separate.

### 19.2 ISA Numeric References

ISA v3 shall reference the numeric profiles defined in this specification.

For every arithmetic instruction, the ISA shall identify or reference:

- Operand interpretation.
- Supported operand formats.
- Result format.
- Product precision, where applicable.
- Accumulator behavior, where applicable.
- Rounding requirements.
- Overflow and underflow behavior.
- Exceptional-value behavior.
- Conversion semantics.
- Architectural exception behavior, where applicable.

### 19.3 No Opcode Assignment

This document does not define:

- Opcode values.
- Instruction encodings.
- Instruction field layouts.
- Instruction binary formats.
- Decoder implementation.
- Reserved instruction fields.

Those responsibilities belong to the N200 ISA v3 specification.

### 19.4 No Implicit ISA Authorization

A numeric format being defined in this document does not automatically authorize an instruction using that format.

Likewise, an operation profile being proposed does not automatically establish instruction availability.

Instruction availability shall be established through ISA v3 and the relevant subsystem specifications.

### 19.5 ISA and Numeric Consistency

ISA v3 shall not introduce numeric behavior that conflicts with an approved global numeric rule.

Any required deviation or change shall be recorded and resolved through the architecture governance process.

### 19.6 Architectural State Coordination

Any instruction-visible rounding control, numeric status state, exception state, or conversion control shall be coordinated with the ISA architectural-state definition.

This specification defines the numeric behavior to which such controls refer.

It does not independently allocate architectural registers or instruction fields.

---

## 20. IMPLEMENTATION REQUIREMENTS AND RESTRICTIONS

### 20.1 Numeric Datapath Implementation

RTL implementations shall preserve approved numeric semantics.

Implementation choices may differ in:

- Pipeline depth.
- Internal datapath organization.
- Resource sharing.
- Parallel execution.
- Physical partitioning.
- Internal representation.
- Arithmetic unit organization.

These differences shall not silently alter architectural numeric results.

### 20.2 Scalar, Vector, and Tensor Integration

The numeric architecture shall be implemented consistently across:

- Scalar execution units.
- Vector execution units.
- Tensor processing elements.
- Accumulator structures.
- Conversion units.
- Register interfaces.
- Memory interfaces.
- DMA data paths where numeric metadata is relevant.

Each subsystem shall reference this global specification and its approved operation profiles.

### 20.3 Internal Precision

Internal precision may exceed architectural operand or result precision when justified by the approved operation profile.

However, the implementation shall document:

- Internal representation.
- Product precision.
- Intermediate precision.
- Accumulator width and format.
- Rounding locations.
- Conversion boundaries.
- Overflow detection.
- Exceptional-value handling.

Undocumented internal precision changes are prohibited.

### 20.4 Transport Integrity

Memory, DMA, NoC, and register interfaces shall preserve numeric bit patterns unless an explicitly authorized numeric conversion occurs.

Transport verification shall establish:

- Correct bit preservation.
- Correct element ordering.
- Correct transaction boundaries.
- Correct destination placement.
- No unintended truncation.
- No unintended extension.
- No unintended numeric reinterpretation.

Transport integrity shall be verified independently from arithmetic correctness.

### 20.5 Implementation Evidence

Implementation qualification shall require evidence that the actual RTL behavior matches the approved numeric operation profiles.

Evidence shall include:

- RTL review.
- Independent reference-model comparison.
- Directed verification.
- Randomized verification.
- Regression results.
- Cross-subsystem consistency results.
- Documented coverage.
- Traceable source revisions.
- Resolved or formally accepted deviations.

### 20.6 Historical RTL Restrictions

Historical RTL implementations shall not be considered conforming implementations solely because they exist in the repository or previously passed limited tests.

Their use as implementation candidates requires:

- Source inspection.
- Interface compatibility review.
- Numeric behavior review.
- Verification against the approved profiles.
- Explicit architectural acceptance.

Historical implementation behavior shall not override this specification.

### 20.7 Synthesis Restriction

This specification does not authorize synthesis.

Synthesis, PPA evaluation, and physical implementation remain subject to the separate N200 qualification gates and explicit authorization.

No proposed numeric capability shall be reported as physically implemented or validated without corresponding evidence.

### 20.8 Frequency Qualification

The N200 target frequency remains 300 MHz.

This numeric specification does not establish timing closure or demonstrate achievement of that target.

Frequency qualification requires separate implementation and physical-design evidence.

---

## 21. ARCHITECTURAL DECISIONS PENDING APPROVAL

The following items remain open and shall be resolved through the N200 architecture governance process.

| ID | Decision | Current status |
|---|---|---|
| NUM-001 | Final approval of the seven numeric formats | Proposed |
| NUM-002 | Exact E4M3FN bit-level exceptional-value behavior | Pending |
| NUM-003 | Global floating-point rounding policy | Proposed |
| NUM-004 | Supported rounding modes and selection mechanism | Pending |
| NUM-005 | Integer accumulator widths by operation | Pending |
| NUM-006 | Floating-point accumulator profiles | Pending |
| NUM-007 | Product precision by operand combination | Pending |
| NUM-008 | FMA availability and semantics by format | Proposed |
| NUM-009 | NaN propagation, payload, and canonicalization | Pending |
| NUM-010 | Subnormal handling and optional FTZ/DAZ | Pending |
| NUM-011 | Floating-point overflow and underflow policy | Pending |
| NUM-012 | Integer saturation availability and semantics | Pending |
| NUM-013 | Mixed-format operation compatibility matrix | Pending |
| NUM-014 | Exception visibility and status mechanism | Pending |
| NUM-015 | Bit-exact versus bounded-equivalence requirements | Pending |
| NUM-016 | Accumulation initialization semantics | Pending |
| NUM-017 | Reduction ordering and reproducibility profiles | Pending |
| NUM-018 | Complete conversion compatibility profiles | Pending |
| NUM-019 | Operation-specific intermediate rounding points | Pending |
| NUM-020 | Numeric behavior for all approved scalar, vector, and tensor operations | Pending |

### 21.1 Decision Closure Requirements

Each pending decision shall have:

- A uniquely identifiable decision record.
- The alternatives considered.
- Technical justification.
- Affected architecture documents.
- Affected execution subsystems.
- Verification impact.
- Implementation impact.
- Approval authority.
- Final disposition.

### 21.2 No Implicit Approval

A pending decision shall not be treated as approved merely because:

- It appears in a proposal.
- It is implemented in historical RTL.
- A testbench assumes it.
- A subsystem specification references it.
- An implementation uses it internally.

No implementation team shall treat a pending decision as an approved architectural requirement.

### 21.3 Decision Traceability

Approved decisions shall be traceable to the governing architecture record and reflected consistently in this specification and all affected subsystem documents.

---

## 22. APPROVAL AND QUALIFICATION CRITERIA

### 22.1 Architectural Approval

This specification may become normative only after:

1. Consistency review against Level 1 requirements.
2. Consistency review against Level 2 master architecture.
3. Review against the N200 ISA v3 specification.
4. Review against scalar, vector, and tensor specifications.
5. Resolution or explicit acceptance of pending numeric decisions.
6. Completion of the required numeric operation profiles.
7. Review of the format compatibility matrix.
8. Approval through the established architecture governance process.

Until these conditions are satisfied, this document remains a proposed architectural specification.

### 22.2 Implementation Qualification

Implementation qualification shall require:

1. Approved numeric operation profiles.
2. Complete independent reference models.
3. Defined verification coverage.
4. Passing directed tests.
5. Passing randomized and regression tests.
6. Cross-unit consistency evidence.
7. Traceable RTL implementation.
8. Documented deviations, if any, with explicit approval.
9. Review of transport integrity where applicable.

### 22.3 Product Qualification

Product qualification shall additionally require:

- Complete supported-format declarations.
- Complete supported-operation declarations.
- Reproducible verification evidence.
- Documented limitations.
- Versioned implementation artifacts.
- Release-level regression.
- Explicit product qualification approval.

A format or operation shall not be advertised as product-supported without the corresponding evidence.

### 22.4 Physical Qualification

Physical qualification is a separate process.

It shall require the applicable:

- Synthesis authorization.
- Synthesis evidence.
- Timing analysis.
- Physical-design evidence.
- PPA evaluation.
- Qualification-gate approval.

The presence of a complete numeric specification does not establish that the N200 implementation meets its 300 MHz design target.

### 22.5 No Automatic Promotion

Passing architectural review does not automatically qualify RTL.

Passing RTL verification does not automatically qualify physical implementation.

Passing physical qualification does not automatically authorize commercial release.

Each qualification stage shall retain its own evidence and approval record.

### 22.6 Synthesis Authorization

Synthesis remains NOT APPROVED under the current N200 governance state.

This specification does not grant permission to execute synthesis or physical-design workflows.

Any future authorization must be explicit and issued through the applicable governance process.

---

## 23. CHANGE CONTROL AND DOCUMENT MAINTENANCE

### 23.1 Change Control

Changes to this specification shall follow the N200 architecture document hierarchy and governance process.

Every substantive change shall identify:

- Modified requirement.
- Reason for change.
- Affected numeric operation profiles.
- Affected subsystems.
- Compatibility impact.
- Verification impact.
- Implementation impact.
- Approval status.

### 23.2 Cross-Document Consistency

Changes shall be reviewed against:

- `N200_ARCHITECTURE_DOCUMENT_HIERARCHY_AND_GOVERNANCE.md`
- `N200_HIGH_LEVEL_AI_NATIVE_ARCHITECTURE_REQUIREMENTS.md`
- `N200_AI_NATIVE_300_MASTER_ARCHITECTURE.md`
- N200 ISA v3 specification.
- N200 scalar architecture specification.
- N200 vector architecture specification.
- N200 tensor architecture specification.
- N200 memory architecture specification.
- N200 DMA architecture specification.

A change shall not be considered complete until affected documents have been identified and consistency requirements have been addressed.

### 23.3 Historical Implementations

Historical RTL implementations and numeric behavior shall not be treated as normative merely because they exist in the repository.

They may be retained as:

- Implementation history.
- Research material.
- Migration references.
- Verification comparison targets.

Historical behavior shall not silently become the definition of an N200 ISA v3 numeric operation.

### 23.4 Versioning

This specification shall use explicit semantic versioning.

Changes affecting architectural numeric behavior shall require:

- A documented version update.
- Compatibility review.
- Impact assessment.
- Approval according to architecture governance.

Editorial corrections that do not alter requirements shall be identified separately from semantic changes.

### 23.5 Decision and Evidence Records

Numeric decisions, verification evidence, and implementation qualification results shall remain traceable to the exact specification version against which they were reviewed.

No evidence shall be presented as qualification evidence for a different specification version without an explicit compatibility assessment.

---

## 24. FINAL ARCHITECTURAL STATEMENT

The N200 numeric architecture establishes a unified numeric contract for scalar, vector, and tensor execution.

Its purpose is to ensure that every approved arithmetic operation has explicit, deterministic, and reproducible semantics, independently of the physical execution structure.

The seven numeric formats form the architectural evaluation baseline inherited from the Level 1 and Level 2 architecture documents.

Their inclusion does not independently authorize implementation or product support.

Accumulator precision remains independent of operand width and architectural register width.

Conversions, rounding, overflow, underflow, saturation, exceptional values, accumulation, reduction ordering, and fused operations shall be explicitly specified by approved numeric operation profiles.

No numeric format, operation combination, or implementation capability shall be considered approved solely because it appears in this document.

The architecture shall advance from proposed definition to normative approval only through documented review and governance.

Implementation qualification shall require independent reference models, deterministic verification, cross-subsystem consistency, and traceable evidence.

Physical qualification and the 300 MHz target remain separate engineering gates.

This specification does not authorize synthesis, physical implementation, or commercial release.

---

## 25. DOCUMENT STATUS

**Document:** N200 Numeric Architecture Specification

**Document ID:** N200-NUMERIC-ARCH-001

**Version:** 0.1.1

**Architecture Level:** Level 3 — Subsystem and Cross-Subsystem Specification

**Status:** PROPOSED — ARCHITECTURAL BASELINE DEFINED; NUMERIC DECISIONS PENDING

**Scope:** Global numeric contract for scalar, vector, and tensor execution.

**Architectural baseline:** Seven numeric formats inherited from Level 1 and Level 2 requirements.

**ISA relationship:** Defines numeric semantics; does not assign opcodes or instruction encodings.

**Operation profiles:** Proposed framework; final profiles and compatibility matrix pending approval.

**Implementation status:** Not established by this document.

**RTL qualification:** NOT ESTABLISHED.

**Synthesis authorization:** NOT APPROVED.

**Physical qualification:** NOT ESTABLISHED.

**300 MHz qualification:** NOT ESTABLISHED.

**Normative approval:** PENDING.

**Next required action:** Complete-document consistency audit against Level 1, Level 2, ISA v3, and the N200 scalar, vector, tensor, memory, and DMA specifications.

---

END OF DOCUMENT — N200 NUMERIC ARCHITECTURE SPECIFICATION v0.1.1
