
# N200 NUMERIC ARCHITECTURE SPECIFICATION

- Document ID: `N200-NUMERIC-ARCH-001`
- Document Version: `0.1.0`
- Architecture: AINeuronX N200 AI-NATIVE
- Architecture Target: N200 ISA v3.0.0
- Status: `PROPOSED — ARCHITECTURAL DEFINITION COMPLETE; NORMATIVE APPROVAL PENDING`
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

This document establishes the proposed global numeric architecture
for the AINeuronX N200 AI-NATIVE processor.

The numeric architecture defines the arithmetic representation,
precision, conversion, accumulation, rounding, overflow, exception
and verification contracts shared by the N200 execution subsystems.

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

The numeric architecture must prevent different execution units
from silently implementing incompatible interpretations of the
same numeric format or arithmetic operation.

A numeric format declaration alone does not establish complete
arithmetic support.

Every supported format and operation combination must have
explicitly defined semantics and reproducible verification evidence.

This document is an architectural proposal.

It does not independently authorize RTL implementation,
synthesis, physical design or performance claims.

---

## 2. ARCHITECTURAL AUTHORITY

### 2.1 Document hierarchy

This specification operates under the N200 architecture hierarchy.

Its authority is subordinate to:

1. `Docs/architecture/N200_ARCHITECTURE_DOCUMENT_HIERARCHY_AND_GOVERNANCE.md`
2. `Docs/architecture/N200_HIGH_LEVEL_AI_NATIVE_ARCHITECTURE_REQUIREMENTS.md`
3. `Docs/architecture/N200_AI_NATIVE_300_MASTER_ARCHITECTURE.md`

The numeric architecture is a Level 3 subsystem specification.

It must remain consistent with the approved Level 1 requirements
and the Level 2 master architecture.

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

This numeric specification owns the arithmetic semantics
that ISA instructions invoke.

It must not independently allocate opcodes, instruction encodings
or reserved instruction fields.

### 2.3 Relationship with subsystem specifications

The numeric architecture is shared by:

- N200 Scalar Architecture Specification.
- N200 Vector Architecture Specification.
- N200 Tensor Architecture Specification.
- N200 Memory Architecture Specification, where data representation
  and conversion are relevant.
- N200 DMA Architecture and Descriptor Specification, where numeric
  metadata is transported without reinterpretation.

Subsystem specifications may define local execution requirements.

They must not redefine the global meaning of an approved numeric
format or arithmetic primitive.

### 2.4 Conflict resolution

If a numeric behavior conflicts with a higher-authority document,
the conflict must be recorded and resolved through the established
architecture governance process.

No subsystem may silently override a global numeric rule.

### 2.5 Historical compatibility

N200 ISA v2.0.0 and historical RTL implementations are references
for analysis only.

Historical encodings and implementation assumptions must not be
reused as implicit definitions for ISA v3.0.0.

---

## 3. ARCHITECTURAL OBJECTIVES

### 3.1 Unified semantics

The same arithmetic operation must have consistent mathematical
and bit-level meaning across scalar, vector and tensor execution,
subject to explicitly documented differences in operation semantics.

### 3.2 Explicit precision

The architecture must distinguish:

- Operand storage precision.
- Operand interpretation.
- Internal product precision.
- Intermediate precision.
- Accumulator precision.
- Result precision.
- Conversion precision.

### 3.3 Deterministic behavior

Arithmetic results must not depend on undocumented implementation
choices, synthesis optimizations or execution-unit organization.

### 3.4 Verifiable arithmetic

Every supported operation must be testable against an independent
reference model.

### 3.5 Controlled conversion

Conversions must define rounding, exceptional-value handling,
overflow and underflow behavior.

### 3.6 Explicit accumulation

Integer and floating-point accumulation must have independently
defined contracts.

### 3.7 Implementation independence

The architectural result must remain identical when the physical
implementation changes its internal datapath width, pipeline depth,
resource sharing or execution organization, provided the
implementation conforms to the specification.

### 3.8 AI workload suitability

The numeric architecture must support the N200 AI-NATIVE objectives,
including:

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

A 512-bit vector register does not imply that every arithmetic
operation must use a 512-bit internal arithmetic unit.

The vector register width defines architectural storage capacity.

The numeric operation defines the interpretation and precision
of its elements.

### 4.2 Storage format and accumulator format are independent

The format used to store operands does not automatically determine
the precision of intermediate products or accumulation.

Every arithmetic operation must identify its applicable precision
contract.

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

The architecture must not leave externally observable arithmetic
behavior to implementation-dependent interpretation.

### 4.5 Explicit legal combinations

The existence of two supported formats does not imply that every
operation between those formats is legal.

Legal operand, accumulator and result combinations must be
explicitly defined.

### 4.6 Reproducibility

The same architectural operation, input bit patterns and defined
execution state must produce the same specified result and
exception behavior.

Where an operation is intentionally permitted to have multiple
results, the permitted result set and conditions must be explicitly
specified.

### 4.7 Separation of arithmetic and transport

Memory, DMA, NoC and register transport must preserve numeric
bit patterns unless an explicitly defined conversion operation
is invoked.

Transport must not silently normalize, round, saturate or
reinterpret numeric values.

---

## 5. NUMERIC FORMAT ARCHITECTURE

### 5.1 Architectural evaluation set

The N200 redesign baseline includes the following seven formats
for architectural evaluation:

| Format | Element Width | Category |
|---|---:|---|
| INT8 | 8 bits | Signed integer candidate |
| INT16 | 16 bits | Signed integer candidate |
| FP8 E4M3FN | 8 bits | Floating point |
| FP8 E5M2 | 8 bits | Floating point |
| FP16 | 16 bits | Floating point |
| BF16 | 16 bits | Floating point |
| FP32 | 32 bits | Floating point |

The seven formats constitute the global architectural evaluation
set inherited from the Level 1 and Level 2 architecture documents.

Their inclusion does not independently prove implementation,
verification or release support.

### 5.2 Format identity

FP8 E4M3FN and FP8 E5M2 are distinct numeric formats.

They must never be treated as interchangeable merely because
both occupy eight bits.

FP16 and BF16 are also distinct formats.

Their encodings, precision characteristics, exceptional values
and conversion semantics must be defined independently.

### 5.3 Integer format identity

INT8 and INT16 are signed integer format candidates.

Their exact architectural encoding and interpretation must be
specified explicitly.

The numeric architecture must define:

- Signed representation.
- Operand interpretation.
- Sign extension.
- Integer multiplication behavior.
- Integer addition and subtraction behavior.
- Overflow behavior.
- Conversion behavior.
- Accumulation behavior.

The default signed representation is proposed to be two's
complement.

Its normative adoption requires consistency with the ISA v3.0.0
architectural state and operand interpretation.

### 5.4 Floating-point format identity

Each floating-point format must define:

- Sign representation.
- Exponent representation.
- Significand or fraction representation.
- Bias.
- Normalized number representation.
- Subnormal representation, where applicable.
- Zero representation.
- Infinity representation, where applicable.
- NaN representation, where applicable.
- Exceptional-value behavior.
- Rounding behavior.

### 5.5 Format-specific definition requirement

A format must not be declared fully supported until its complete
encoding and arithmetic behavior have been specified.

A format name or element width is insufficient evidence
of architectural completeness.

### 5.6 No implicit format equivalence

Two formats with the same storage width must not be assumed
to have equivalent arithmetic behavior.

Any conversion between formats must be an explicitly defined
numeric operation or an explicitly defined operation-level
conversion behavior.

### 5.7 Format support classification

The architecture and implementation records must distinguish:

1. Architecturally evaluated.
2. Architecturally specified.
3. Implemented.
4. Functionally verified.
5. Bit-exactly verified.
6. Approved for product release.

A format must not advance to a higher support classification
without the required specification and evidence.

---

## 6. INTEGER NUMERIC ARCHITECTURE

### 6.1 Integer operand interpretation

Integer operations must define operand width and signedness.

For INT8 and INT16, the proposed default interpretation is signed
two's complement.

The exact normative interpretation must be coordinated with
ISA v3.0.0.

### 6.2 Integer addition and subtraction

Integer addition and subtraction must define:

- Operand widths.
- Result width.
- Sign interpretation.
- Carry behavior.
- Overflow behavior.
- Destination conversion or narrowing.
- Exception behavior, if any.

The architecture must distinguish arithmetic overflow from
address arithmetic overflow and control-flow exceptions.

### 6.3 Integer multiplication

Integer multiplication must define:

- Operand signedness.
- Operand widths.
- Mathematical product width.
- Product representation.
- Destination width.
- Result narrowing behavior.
- Overflow behavior.

The mathematical full-width product must be distinguished
from any architecturally retained truncated result.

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

### 6.5 Integer overflow

The architecture must explicitly select the overflow model
for every integer operation class.

Candidate models include:

- Modular wraparound.
- Saturation.
- Defined overflow exception.
- Full-width result without narrowing.

These models are not interchangeable.

No global integer overflow policy is approved merely by listing
these candidates.

### 6.6 Proposed modular behavior

Modular arithmetic may be selected for specific integer operations.

Where selected, the operation must define its exact arithmetic
width and modulus.

For an unsigned bit-vector representation of width W:

    result = (mathematical_result) mod 2^W

For signed two's-complement interpretation, the resulting bit
pattern must be interpreted according to the specified signed
representation.

The applicable width W must be defined by the operation contract.

### 6.7 Saturating arithmetic

Saturating arithmetic must be explicitly identified as a distinct
operation or operation mode.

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

The global integer accumulator width remains an open architectural
decision.

The tensor proposal's 64-bit modular accumulator is a candidate
for evaluation, not an approved global N200 rule.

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

No subsystem may independently declare a global accumulator
width before this analysis is completed.

---

## 7. Cross-Format Numeric Operation Rules

### 7.1 Purpose

This section defines the common architectural rules governing numeric operands and results across the N200 execution architecture.

These rules establish consistency between scalar, vector, and tensor operations.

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

Likewise, a floating-point representation shall not be treated as an integer numeric value merely because both occupy the same number of bits.

### 7.7 Operation Profile Compatibility

Each supported arithmetic operation shall have an approved numeric profile.

A profile shall identify the legal combinations of:

- Operand formats.
- Result formats.
- Intermediate precision.
- Accumulator precision.
- Rounding behavior.
- Overflow and underflow behavior.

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

---


## 8. Floating-Point Numeric Architecture

### 8.1 General Requirements

The N200 numeric architecture shall define deterministic floating-point behavior across scalar, vector, and tensor execution.

Every supported floating-point format shall specify:

- Bit-level representation.
- Sign, exponent, and significand fields.
- Exponent bias.
- Normal and subnormal representations.
- Zero representation.
- NaN representation and propagation.
- Infinity representation, where supported.
- Rounding behavior.
- Overflow and underflow behavior.
- Conversion semantics.
- Operation result precision.
- Accumulator compatibility.

Floating-point behavior shall not depend on undocumented implementation choices.

The formats defined in this section form the architectural evaluation baseline. Their inclusion does not automatically authorize every possible combination of input, output, and accumulator formats.

### 8.2 FP8 E4M3FN

**Proposed format definition**

| Property | Definition |
|---|---|
| Total width | 8 bits |
| Sign | 1 bit |
| Exponent | 4 bits |
| Fraction | 3 bits |
| Exponent bias | 7 |
| Subnormal values | Supported |
| Infinity | Not supported |
| NaN | Supported |
| Maximum finite magnitude | 448 |

E4M3FN is a finite-oriented 8-bit floating-point format.

Its representation shall distinguish:

- Positive and negative zero.
- Normal finite values.
- Subnormal finite values.
- NaN encoding.

The exponent-all-ones region shall follow the finite-only encoding convention: finite values remain representable in that region except for the reserved NaN encoding.

Infinity shall not be generated as a representable E4M3FN value.

Operations producing a result outside the representable finite range require an explicitly defined overflow policy.

**Status:** Proposed architectural baseline. Exact NaN propagation and overflow conversion rules remain subject to global floating-point policy approval.

### 8.3 FP8 E5M2

**Proposed format definition**

| Property | Definition |
|---|---|
| Total width | 8 bits |
| Sign | 1 bit |
| Exponent | 5 bits |
| Fraction | 2 bits |
| Exponent bias | 15 |
| Subnormal values | Supported |
| Infinity | Supported |
| NaN | Supported |

E5M2 shall use an IEEE-754-like binary floating-point representation.

The architecture shall preserve the distinction between:

- Normal finite values.
- Subnormal values.
- Positive and negative zero.
- Positive and negative infinity.
- NaN values.

The precise NaN canonicalization and propagation rules shall be defined globally rather than independently by each execution unit.

**Status:** Proposed architectural baseline.

### 8.4 FP16

**Proposed format definition**

| Property | Definition |
|---|---|
| Total width | 16 bits |
| Sign | 1 bit |
| Exponent | 5 bits |
| Fraction | 10 bits |
| Exponent bias | 15 |
| Subnormal values | Supported |
| Infinity | Supported |
| NaN | Supported |

FP16 shall use the IEEE 754 binary16 representation.

The implementation shall define deterministic behavior for:

- Arithmetic operations.
- Conversion to and from other supported formats.
- Subnormal input and output handling.
- Overflow and underflow.
- NaN and infinity propagation.
- Rounding.

The architectural specification shall distinguish FP16 storage precision from the precision used internally by arithmetic and accumulation units.

### 8.5 BF16

**Proposed format definition**

| Property | Definition |
|---|---|
| Total width | 16 bits |
| Sign | 1 bit |
| Exponent | 8 bits |
| Fraction | 7 bits |
| Exponent bias | 127 |
| Subnormal values | Supported |
| Infinity | Supported |
| NaN | Supported |

BF16 shall use the IEEE-754-like binary floating-point representation with an 8-bit exponent and 7-bit fraction.

BF16 shall be treated as an independent numeric format, not as an alternative name for FP16.

Its arithmetic, conversion, rounding, and accumulation rules shall be explicitly defined.

The architecture shall not assume that BF16 operands necessarily require BF16 accumulation.

### 8.6 FP32

**Proposed format definition**

| Property | Definition |
|---|---|
| Total width | 32 bits |
| Sign | 1 bit |
| Exponent | 8 bits |
| Fraction | 23 bits |
| Exponent bias | 127 |
| Subnormal values | Supported |
| Infinity | Supported |
| NaN | Supported |

FP32 shall use the IEEE 754 binary32 representation.

FP32 is included as a candidate operand, result, and accumulation format.

Its use in any specific execution path shall be explicitly established by the relevant architectural specification and verified implementation.

### 8.7 Floating-Point Format Summary

| Format | Width | Exponent | Fraction | Bias | Infinity |
|---|---:|---:|---:|---:|---|
| FP8 E4M3FN | 8 | 4 | 3 | 7 | No |
| FP8 E5M2 | 8 | 5 | 2 | 15 | Yes |
| FP16 | 16 | 5 | 10 | 15 | Yes |
| BF16 | 16 | 8 | 7 | 127 | Yes |
| FP32 | 32 | 8 | 23 | 127 | Yes |

All five formats shall be covered by bit-level reference tests before being declared implementation-qualified.

---

## 9. Floating-Point Operation Semantics

### 9.1 General Rule

A floating-point operation shall have an explicitly defined:

1. Input format.
2. Internal evaluation precision.
3. Result format.
4. Rounding mode.
5. Exceptional-value behavior.
6. Overflow behavior.
7. Underflow behavior.

The architecture shall not permit an execution unit to silently select a different numeric contract.

### 9.2 Operand Precision and Result Precision

Operand representation and result representation are separate architectural properties.

An operation may consume operands in one supported format and produce a result in another format only when that conversion and operation combination is explicitly supported.

The specification shall distinguish:

- Source operand precision.
- Product precision.
- Intermediate precision.
- Accumulator precision.
- Destination precision.

A wider intermediate representation shall not automatically imply a wider architectural destination.

### 9.3 Product Precision

For multiplication and multiply-accumulate operations, the implementation shall define the precision used to represent the product before accumulation.

The product precision shall be sufficient to implement the approved numeric contract for the corresponding operand formats.

No assumption shall be made that the product is rounded to the input format before accumulation.

The distinction between exact product evaluation and rounded product evaluation shall be documented for each approved operation profile.

### 9.4 Arithmetic Determinism

Equivalent operations executed through scalar, vector, or tensor paths shall produce results consistent with their approved numeric profiles.

Where execution structures differ, the architecture shall specify whether bit-identical results are mandatory or whether a defined numerical equivalence criterion applies.

Unspecified differences caused by execution-unit implementation choices are prohibited.

---

## 10. Accumulator Architecture

### 10.1 Accumulator Independence

Accumulator precision shall be independent of:

- Vector register width.
- Scalar register width.
- Input operand width.
- Tensor processing element width.
- Memory transaction width.

A 512-bit vector register does not imply a 512-bit arithmetic accumulator.

Likewise, a 16-bit input format does not imply a 16-bit accumulation path.

### 10.2 Integer Accumulator Candidates

The following accumulator classes shall be evaluated:

- INT32.
- Wider internal integer accumulation where justified by the operation and workload.

The architecture shall evaluate accumulator width based on:

- Operand ranges.
- Number of accumulated terms.
- Overflow requirements.
- Tensor dimensions.
- Reduction length.
- Required numerical correctness.

The existing tensor specification's 64-bit modular accumulation proposal remains a subsystem candidate. It is not a globally approved N200 integer accumulator rule.

### 10.3 Floating-Point Accumulator Candidates

The following accumulation profiles shall be evaluated:

- FP32 accumulation.
- Wider internal floating-point accumulation where justified.

The selection of an accumulator format shall consider:

- Input format.
- Product precision.
- Maximum reduction length.
- Numerical error.
- Throughput and implementation complexity.
- Required reproducibility.

The architecture shall not assume that every floating-point operation must accumulate in the same format.

### 10.4 Accumulation and Final Conversion

Accumulation and destination conversion shall be separate, explicitly specified stages.

The architectural contract shall identify:

1. The accumulator representation.
2. The accumulation operation.
3. Intermediate rounding, if any.
4. The final conversion operation.
5. The destination representation.

An implementation shall not introduce an undocumented intermediate rounding stage.

### 10.5 Reduction Order

For operations involving multiple accumulated terms, the execution model shall define whether reduction order is fixed, implementation-defined within an approved numerical bound, or otherwise constrained.

Where bitwise reproducibility is required, the reduction order and intermediate precision shall be deterministic.

Parallel tensor execution shall not silently change the numeric contract merely because terms are processed concurrently.

---

## 11. Fused Multiply-Add (FMA)

### 11.1 Definition

Fused Multiply-Add is a candidate arithmetic primitive:

\[
R = A \times B + C
\]

Its defining property is that multiplication and addition are evaluated as a fused operation, with a single final rounding at the specified result precision, rather than requiring an independently rounded product followed by an addition.

### 11.2 Architectural Requirements

For every approved FMA profile, the specification shall define:

- Input formats for A, B, and C.
- Product evaluation precision.
- Accumulator precision.
- Destination format.
- Rounding mode.
- Overflow and underflow behavior.
- NaN and infinity behavior.
- Signed-zero behavior.

### 11.3 FMA Consistency

Scalar, vector, and tensor FMA implementations shall follow the same approved numeric profile whenever they implement the same architectural operation.

A tensor processing element shall not silently use different rounding or intermediate precision rules from the scalar or vector arithmetic architecture.

### 11.4 Non-Fused Operations

A separate multiply followed by an add shall not automatically be treated as equivalent to FMA.

The architecture shall preserve the distinction between:

- Independently rounded multiplication and addition.
- Fused multiplication and addition.

The ISA specification shall eventually identify the operation semantics and instruction availability. This document does not assign instruction encodings.

### 11.5 Qualification Requirement

FMA shall remain a proposed capability until:

- Its numeric semantics are approved.
- Supported format combinations are specified.
- Reference-model behavior is established.
- Bit-exact or explicitly bounded verification is completed.
- Scalar, vector, and tensor consistency is demonstrated.

---


## 12. Numeric Conversion Architecture

### 12.1 General Requirements

Numeric conversions shall be deterministic and explicitly defined.

Every conversion profile shall specify:

- Source numeric format.
- Destination numeric format.
- Source interpretation.
- Destination interpretation.
- Precision preservation or loss.
- Rounding mode.
- Overflow behavior.
- Underflow behavior.
- Exceptional-value handling.
- Saturation behavior, where applicable.

Conversions shall not depend on undocumented implementation details.

### 12.2 Integer-to-Integer Conversion

Integer conversions shall explicitly define source and destination widths and signedness.

The architecture shall distinguish:

- Widening conversions.
- Narrowing conversions.
- Signed-to-unsigned conversions.
- Unsigned-to-signed conversions.
- Bit-preserving reinterpretation.

Widening a signed integer shall preserve its numeric value through the approved sign-extension semantics.

Widening an unsigned integer shall preserve its numeric value through the approved zero-extension semantics.

Narrowing conversions shall specify whether the result uses modular truncation, saturation, or another explicitly approved rule.

No narrowing behavior shall be assumed globally without an approved operation profile.

### 12.3 Floating-Point-to-Floating-Point Conversion

Floating-point conversions shall explicitly define:

- Source format.
- Destination format.
- Rounding mode.
- Overflow behavior.
- Underflow behavior.
- NaN conversion behavior.
- Infinity conversion behavior.
- Signed-zero preservation.

Conversion between FP8, FP16, BF16, and FP32 shall not be assumed to be lossless.

The implementation shall not silently substitute a different destination format.

### 12.4 Integer-to-Floating-Point Conversion

Integer-to-floating-point conversion shall preserve the numeric value to the maximum extent permitted by the destination format and the selected rounding mode.

The conversion profile shall specify:

- Integer signedness.
- Integer source width.
- Floating-point destination format.
- Rounding mode.
- Behavior when the integer cannot be represented exactly.

### 12.5 Floating-Point-to-Integer Conversion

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

### 12.6 Bit Reinterpretation

Bit reinterpretation shall preserve the original bit pattern without performing numeric conversion.

It shall be distinct from arithmetic conversion.

Any operation that performs reinterpretation shall explicitly identify the source and destination representation.

### 12.7 Conversion Composition

When multiple conversions occur in one execution path, their order shall be defined.

The architecture shall not assume that two consecutive conversions are equivalent to a direct conversion between the original and final formats.

Where intermediate rounding changes the result, the execution contract shall preserve that distinction.

---

## 13. Rounding Architecture

### 13.1 General Requirement

Rounding behavior shall be explicitly defined for every operation that produces a result with reduced precision.

The architecture shall not permit implicit or implementation-dependent rounding.

### 13.2 Rounding Modes

The following IEEE-754-style rounding modes shall be evaluated for floating-point operations:

- Round to Nearest, Ties to Even (RNE).
- Round Toward Zero (RTZ).
- Round Toward Positive Infinity (RUP).
- Round Toward Negative Infinity (RDN).
- Round to Nearest, Ties Away from Zero (RNA), if required by the approved architecture.

RNE is the proposed default candidate for floating-point operations.

This proposal does not establish that every execution unit must implement every rounding mode.

The supported rounding modes and their architectural selection mechanism shall be established before ISA and implementation qualification.

### 13.3 Integer Rounding

Integer arithmetic shall follow the operation-specific integer rules defined in Section 6.

Floating-point-to-integer conversions shall follow the explicit conversion rules in Section 12.

Integer modular arithmetic shall not be confused with floating-point rounding.

### 13.4 Intermediate Rounding

Intermediate rounding shall occur only when required by the approved operation profile.

An implementation shall not introduce intermediate rounding merely because its physical datapath is narrower than the specified evaluation precision.

Fused operations shall follow their specific single-rounding requirements.

### 13.5 Rounding Consistency

Equivalent scalar, vector, and tensor operations shall use consistent rounding behavior for the same approved numeric profile.

Any permitted difference shall be documented and verified.

---

## 14. Overflow Architecture

### 14.1 General Requirement

Overflow behavior shall be explicitly specified for every numeric operation.

The architecture shall distinguish integer overflow from floating-point overflow.

### 14.2 Integer Overflow

Integer overflow shall follow the operation-specific rules established in Section 6.

Modular arithmetic and saturation shall remain distinct behaviors.

No execution unit shall silently replace one with the other.

### 14.3 Floating-Point Overflow

Floating-point overflow shall be defined for each source and destination format.

The policy shall specify the resulting representation according to:

- Destination format.
- Rounding mode.
- Whether the destination format supports infinity.
- Whether finite-only encoding restrictions apply.

In particular, FP8 E4M3FN shall not represent infinity.

Overflow behavior for E4M3FN shall therefore be explicitly defined without assuming IEEE infinity encoding.

### 14.4 Overflow Detection

The architecture shall define whether overflow information is:

- Returned as an architectural status.
- Recorded in an exception or status mechanism.
- Handled internally without architectural visibility.

The selection shall be consistent with the global execution and exception model.

### 14.5 Overflow Verification

Verification shall cover:

- Maximum positive finite values.
- Maximum negative finite values.
- Values immediately outside the representable range.
- Positive and negative integer limits.
- Rounding-dependent boundary cases.
- E4M3FN finite-only overflow behavior.

---

## 15. Underflow and Subnormal Architecture

### 15.1 General Requirement

Underflow behavior shall be explicitly defined for floating-point operations and conversions.

The architecture shall distinguish:

- Exact subnormal results.
- Inexact subnormal results.
- Results rounded to zero.
- Results below the representable range.

### 15.2 Subnormal Support

The proposed numeric baseline includes subnormal support for:

- FP8 E4M3FN.
- FP8 E5M2.
- FP16.
- BF16.
- FP32.

An implementation shall not silently flush subnormal values to zero unless an explicitly approved execution profile permits that behavior.

### 15.3 Flush-to-Zero and Denormals-Are-Zero

The architecture shall evaluate whether optional execution modes are required for:

- Flush-to-Zero (FTZ).
- Denormals-Are-Zero (DAZ).

Neither behavior is globally approved by this document.

If supported, each mode shall have explicit control, scope, and verification requirements.

### 15.4 Underflow Rounding

Underflow shall follow the selected rounding mode and destination format.

The specification shall define when a result becomes:

- A subnormal value.
- Positive zero.
- Negative zero.

### 15.5 Verification

Underflow verification shall include:

- Smallest positive normal value.
- Smallest positive subnormal value.
- Smallest negative subnormal value.
- Values around the normal/subnormal boundary.
- Values that round to zero.
- Exact and inexact subnormal results.

---

## 16. Exceptional Floating-Point Values

### 16.1 General Requirement

The numeric architecture shall define deterministic handling of exceptional floating-point values.

These include:

- Positive infinity.
- Negative infinity.
- NaN.
- Positive zero.
- Negative zero.
- Invalid arithmetic conditions.
- Division by zero, if division is supported.

### 16.2 Infinity

Infinity shall be supported only by formats whose representation explicitly provides it.

FP8 E5M2, FP16, BF16, and FP32 include infinity representations.

FP8 E4M3FN does not.

Operations that produce an infinite mathematical result in E4M3FN require an explicitly defined destination overflow policy.

### 16.3 NaN

NaN behavior shall be specified for every supported floating-point format.

The global policy shall define:

- NaN recognition.
- Quiet and signaling NaN support, if applicable.
- NaN propagation.
- Canonical NaN selection, if applicable.
- Conversion between formats.
- Invalid-operation results.

The architecture shall not assume identical NaN payload preservation across different formats.

### 16.4 Signed Zero

Positive and negative zero shall remain distinguishable where supported by the format.

The specification shall define whether each operation preserves, changes, or ignores the sign of zero.

Conversions shall define whether signed-zero information is preserved.

### 16.5 Invalid Operations

Invalid arithmetic conditions shall have explicitly defined results and status behavior.

Examples include:

- Zero divided by zero, if division is supported.
- Infinity multiplied by zero.
- Invalid infinity arithmetic.
- Operations involving signaling NaNs, if supported.

This list is illustrative and does not establish an instruction set or mandate unsupported operations.

### 16.6 Exception Visibility

The architecture shall determine which exceptional conditions are:

- Architecturally visible.
- Recorded in status state.
- Handled internally.
- Permitted to propagate as numeric results.

The final exception mechanism shall be coordinated with the global N200 architectural state and ISA specifications.

---

## 17. Numeric Format Compatibility Matrix

### 17.1 Purpose

The N200 architecture shall maintain an explicit compatibility matrix for supported numeric operation profiles.

The existence of two formats in the architecture does not automatically establish that operations between them are supported.

### 17.2 Required Matrix Dimensions

The compatibility matrix shall identify:

- Source operand A format.
- Source operand B format.
- Source operand C format, where applicable.
- Operation class.
- Product precision.
- Accumulator format.
- Result format.
- Conversion requirements.
- Rounding mode.
- Exceptional-value behavior.

### 17.3 Compatibility Status

Each combination shall be classified as one of the following:

- Approved: architecturally specified and authorized for implementation.
- Proposed: under architectural evaluation.
- Unsupported: explicitly excluded.
- Pending: requires further specification or approval.

### 17.4 Initial Compatibility Policy

At this document version, the seven numeric formats constitute an evaluation baseline.

No complete cross-format compatibility matrix is approved.

In particular:

- The architecture does not authorize every FP8-to-FP32 combination.
- The architecture does not authorize every mixed integer/floating-point operation.
- The architecture does not require all formats to support all arithmetic operations.
- The architecture does not establish universal accumulator widths.

A complete operation-profile matrix shall be established before implementation qualification.

---


## 18. Numeric Verification Architecture

### 18.1 Verification Objectives

The N200 numeric architecture shall be verified through deterministic, reproducible, and independently referenceable tests.

Verification shall establish that scalar, vector, and tensor execution paths implement their approved numeric profiles correctly.

A passing test suite shall not be interpreted as proof of physical timing, synthesis quality, or silicon readiness.

### 18.2 Reference Models

Each approved numeric operation profile shall have an independent reference model.

Reference models shall define:

- Input interpretation.
- Intermediate precision.
- Operation semantics.
- Rounding.
- Overflow.
- Underflow.
- Exceptional values.
- Result representation.

Reference models shall not simply reproduce the implementation's internal algorithm when that algorithm is the subject of verification.

### 18.3 Bit-Exact Verification

Where the architectural contract requires bit-exact results, verification shall compare the complete result bit pattern.

This includes:

- Sign.
- Exponent.
- Fraction.
- Integer result bits.
- Signed-zero representation.
- NaN representation where canonicalization is specified.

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

### 18.5 Directed and Randomized Testing

Verification shall combine:

- Directed test vectors.
- Boundary-focused test vectors.
- Randomized operand generation.
- Differential testing against reference models.
- Regression testing.

Randomized testing shall use reproducible seeds and retain sufficient execution information to reproduce failures.

### 18.6 Scalar Verification

Scalar verification shall establish correctness of each approved scalar numeric operation and conversion.

It shall cover:

- Operand interpretation.
- Arithmetic results.
- Conversion behavior.
- Rounding.
- Overflow and underflow.
- Exceptional values.
- Accumulation semantics.

### 18.7 Vector Verification

Vector verification shall establish that every active lane follows the approved numeric profile.

It shall include:

- Multiple supported element formats.
- Lane independence.
- Masked execution.
- Tail handling.
- Accumulation.
- Result writeback.
- Boundary conditions across lanes.
- Consistency with scalar reference results.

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

Verification shall cover general matrix and tensor inputs, not only identity matrices or trivial examples.

### 18.9 Cross-Unit Consistency

Equivalent operations executed through scalar, vector, and tensor paths shall be compared against their approved reference profiles.

Where bit-exact equality is required, complete bit patterns shall match.

Where different reduction structures are explicitly permitted, the specification shall define the numerical equivalence criterion before implementation qualification.

### 18.10 Regression and Evidence

Every approved numeric profile shall have:

- A defined test suite.
- A reference model.
- Reproducible test inputs.
- Expected outputs.
- Execution logs.
- Pass/fail results.
- Traceable implementation version.

Changes to numeric semantics shall require corresponding reference-model and regression updates.

---

## 19. Relationship with ISA v3

### 19.1 Separation of Responsibilities

This document defines the global numeric architecture.

The ISA specification defines the architectural instruction interface and its operation-level requirements.

The RTL implementation realizes those requirements.

These responsibilities shall remain separate.

### 19.2 ISA Numeric References

ISA v3 shall reference the numeric profiles defined in this specification.

For every arithmetic instruction, the ISA shall identify or reference:

- Operand interpretation.
- Supported operand formats.
- Result format.
- Accumulator behavior.
- Rounding requirements.
- Overflow and exceptional-value behavior.

### 19.3 No Opcode Assignment

This document does not define:

- Opcode values.
- Instruction encodings.
- Instruction field layouts.
- Instruction binary formats.
- Decoder implementation.

Those responsibilities belong to the ISA specification.

### 19.4 No Implicit ISA Authorization

A numeric format being defined in this document does not automatically authorize an instruction using that format.

Instruction availability shall be established through ISA v3 and the relevant subsystem specifications.

### 19.5 Architectural Consistency

ISA v3 shall not introduce numeric behavior that conflicts with this specification.

Any required change shall be handled through the architecture governance process.

---

## 20. Implementation Requirements

### 20.1 Numeric Datapath Implementation

RTL implementations shall preserve the approved numeric semantics.

Implementation choices may differ in:

- Pipeline depth.
- Internal datapath organization.
- Resource sharing.
- Parallel execution.
- Physical partitioning.

These differences shall not silently alter architectural numeric results.

### 20.2 Scalar, Vector, and Tensor Integration

The numeric architecture shall be implemented consistently across:

- Scalar execution units.
- Vector execution units.
- Tensor processing elements.
- Accumulator structures.
- Conversion units.
- Memory and register interfaces.

Each subsystem shall reference this global specification.

### 20.3 Internal Precision

Internal precision may exceed architectural operand or result precision when justified.

However, the implementation shall document:

- Internal representation.
- Intermediate precision.
- Rounding locations.
- Accumulator width.
- Conversion boundaries.

Undocumented internal precision changes are prohibited.

### 20.4 Implementation Evidence

Implementation qualification shall require evidence that the actual RTL behavior matches the approved numeric profiles.

Evidence shall include:

- RTL review.
- Reference-model comparison.
- Directed verification.
- Randomized verification.
- Regression results.
- Cross-subsystem consistency results.

### 20.5 Synthesis Restriction

This specification does not authorize synthesis.

Synthesis, PPA evaluation, and physical implementation remain subject to the separate N200 qualification gates and explicit authorization.

No proposed numeric capability shall be reported as physically implemented or validated without corresponding evidence.

---

## 21. Architectural Decisions Pending Approval

The following items remain open and shall be resolved through the N200 architecture governance process.

| ID | Decision | Current status |
|---|---|---|
| NUM-001 | Final approval of the seven numeric formats | Proposed |
| NUM-002 | Exact E4M3FN exceptional-value behavior | Pending |
| NUM-003 | Global floating-point rounding policy | Proposed |
| NUM-004 | Supported rounding modes | Pending |
| NUM-005 | Integer accumulator widths by operation | Pending |
| NUM-006 | Floating-point accumulator profiles | Pending |
| NUM-007 | Product precision by operand combination | Pending |
| NUM-008 | FMA availability and semantics by format | Proposed |
| NUM-009 | NaN propagation and canonicalization | Pending |
| NUM-010 | Subnormal handling and optional FTZ/DAZ | Pending |
| NUM-011 | Floating-point overflow and underflow policy | Pending |
| NUM-012 | Integer saturation availability | Pending |
| NUM-013 | Mixed-format operation compatibility matrix | Pending |
| NUM-014 | Exception visibility and status mechanism | Pending |
| NUM-015 | Bit-exact versus bounded-equivalence requirements | Pending |

No implementation team shall treat a pending decision as an approved architectural requirement.

---

## 22. Approval and Qualification Criteria

### 22.1 Architectural Approval

This specification may become normative only after:

1. Consistency review against Level 1 requirements.
2. Consistency review against Level 2 master architecture.
3. Resolution or explicit acceptance of pending numeric decisions.
4. Review of scalar, vector, and tensor compatibility.
5. Approval through the established architecture governance process.

### 22.2 Implementation Qualification

Implementation qualification shall require:

1. Approved numeric operation profiles.
2. Complete reference models.
3. Defined verification coverage.
4. Passing directed tests.
5. Passing randomized and regression tests.
6. Cross-unit consistency evidence.
7. Traceable RTL implementation.
8. Documented deviations, if any, with explicit approval.

### 22.3 Physical Qualification

Physical qualification is a separate process.

It shall require the applicable synthesis, timing, physical-design, and PPA gates.

The presence of a complete numeric specification does not establish that the N200 implementation meets its 300 MHz design target.

### 22.4 No Automatic Promotion

Passing architectural review does not automatically qualify RTL.

Passing RTL verification does not automatically qualify physical implementation.

Each qualification stage shall retain its own evidence and approval record.

---

## 23. Change Control and Document Maintenance

### 23.1 Change Control

Changes to this specification shall follow the N200 architecture document hierarchy and governance process.

Every substantive change shall identify:

- Modified requirement.
- Reason for change.
- Affected subsystems.
- Compatibility impact.
- Verification impact.
- Approval status.

### 23.2 Cross-Document Consistency

Changes shall be reviewed against:

- N200 high-level AI-native architecture requirements.
- N200 AI-Native 300 master architecture.
- N200 ISA v3.
- N200 vector architecture specification.
- N200 tensor architecture specification.
- N200 memory architecture specification.
- N200 DMA architecture specification.

### 23.3 Historical Implementations

Historical RTL implementations and numeric behavior shall not be treated as normative merely because they exist in the repository.

They may be retained as implementation history, research material, or migration references.

### 23.4 Versioning

This specification shall use explicit semantic versioning.

Changes to architectural numeric behavior shall require a documented version update and compatibility review.

---

## 24. Final Architectural Statement

The N200 numeric architecture establishes a unified numeric contract for scalar, vector, and tensor execution.

Its purpose is to ensure that every approved arithmetic operation has explicit and reproducible semantics, independently of the physical execution structure.

The seven numeric formats form the evaluation baseline.

Accumulator precision remains independent of operand and register width.

Conversions, rounding, overflow, underflow, saturation, exceptional values, and fused operations shall be explicitly specified.

No numeric format, operation combination, or implementation capability shall be considered approved solely because it appears in this document.

The architecture shall advance from proposed definition to normative approval only through documented review and governance.

The final implementation shall be qualified through independent reference models, deterministic verification, cross-unit consistency, and traceable evidence.

---

## 25. Document Status

**Document:** N200 Numeric Architecture Specification

**Version:** 0.1.0

**Architecture Level:** Level 3 — Subsystem and Cross-Subsystem Normative Specifications

**Status:** PROPOSED — ARCHITECTURAL DEFINITION COMPLETE; NORMATIVE APPROVAL PENDING

**Scope:** Global numeric contract for scalar, vector, and tensor execution.

**ISA relationship:** Defines numeric semantics; does not assign opcodes or instruction encodings.

**Implementation status:** Not established by this document.

**Synthesis authorization:** NOT APPROVED.

**300 MHz qualification:** NOT ESTABLISHED.

**Next required action:** Architectural consistency audit and approval review against Level 1, Level 2, and the N200 subsystem specifications.

---

END OF DOCUMENT — N200 NUMERIC ARCHITECTURE SPECIFICATION v0.1.0

