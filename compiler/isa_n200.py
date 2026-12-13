
"""AINeuronX N200 ISA v2.0.0
Canonical instruction definitions and strict instruction encoders.
"""

from enum import IntEnum
from typing import Dict


INSTRUCTION_WIDTH = 32
INSTRUCTION_MASK = 0xFFFFFFFF

DOMAIN_SHIFT = 28
OPCODE_SHIFT = 22

DOMAIN_MASK = 0xF
OPCODE_MASK = 0x3F
REGISTER_MASK = 0x1F
FLAGS_MASK = 0x7F
IMMEDIATE_MASK = 0xFFF

MAX_REGISTER_INDEX = 31
MAX_UNSIGNED_IMMEDIATE = 0xFFF


class Domain(IntEnum):
    """Architectural domains encoded in bits [31:28]."""

    SCALAR = 0x0
    VECTOR = 0x1
    TENSOR = 0x2
    DMA = 0x3
    SYNC = 0x4
    RSVD = 0xF


class ISA(IntEnum):
    """Allocated N200 ISA v2.0.0 opcodes."""

    # Scalar domain: 0x0
    SC_NOP = 0x00
    SC_ADD = 0x01
    SC_SUB = 0x02
    SC_BRANCH = 0x03

    # Vector domain: 0x1
    V_LOAD = 0x10
    V_STORE = 0x11
    V_ADD = 0x12
    V_MUL = 0x13
    V_MAC = 0x14
    V_REDUCE = 0x15

    # Tensor domain: 0x2
    T_LOAD = 0x20
    T_STORE = 0x21
    T_MATMUL = 0x22
    T_CONV = 0x23
    T_ACT = 0x24

    # DMA domain: 0x3
    DMA_LOAD = 0x30
    DMA_STORE = 0x31
    DMA_WAIT = 0x32
    DMA_SEND = 0x33
    DMA_RECV = 0x34

    # Synchronization domain: 0x4
    SYNC = 0x38
    BARRIER = 0x39
    SYNC_DMA = 0x3A


class DType(IntEnum):
    """N200 numeric data types encoded in flags[2:0]."""

    INT8 = 0b000
    INT16 = 0b001
    FP8 = 0b010
    FP16 = 0b011
    FP32 = 0b100


class InstructionFormat(IntEnum):
    """Instruction payload formats."""

    INVALID = 0
    R = 1
    M = 2
    S = 3


OPCODE_DOMAIN: Dict[ISA, Domain] = {
    ISA.SC_NOP: Domain.SCALAR,
    ISA.SC_ADD: Domain.SCALAR,
    ISA.SC_SUB: Domain.SCALAR,
    ISA.SC_BRANCH: Domain.SCALAR,

    ISA.V_LOAD: Domain.VECTOR,
    ISA.V_STORE: Domain.VECTOR,
    ISA.V_ADD: Domain.VECTOR,
    ISA.V_MUL: Domain.VECTOR,
    ISA.V_MAC: Domain.VECTOR,
    ISA.V_REDUCE: Domain.VECTOR,

    ISA.T_LOAD: Domain.TENSOR,
    ISA.T_STORE: Domain.TENSOR,
    ISA.T_MATMUL: Domain.TENSOR,
    ISA.T_CONV: Domain.TENSOR,
    ISA.T_ACT: Domain.TENSOR,

    ISA.DMA_LOAD: Domain.DMA,
    ISA.DMA_STORE: Domain.DMA,
    ISA.DMA_WAIT: Domain.DMA,
    ISA.DMA_SEND: Domain.DMA,
    ISA.DMA_RECV: Domain.DMA,

    ISA.SYNC: Domain.SYNC,
    ISA.BARRIER: Domain.SYNC,
    ISA.SYNC_DMA: Domain.SYNC,
}


OPCODE_FORMAT: Dict[ISA, InstructionFormat] = {
    ISA.SC_NOP: InstructionFormat.R,
    ISA.SC_ADD: InstructionFormat.R,
    ISA.SC_SUB: InstructionFormat.R,

    ISA.SC_BRANCH: InstructionFormat.S,

    ISA.V_LOAD: InstructionFormat.M,
    ISA.V_STORE: InstructionFormat.M,
    ISA.V_ADD: InstructionFormat.R,
    ISA.V_MUL: InstructionFormat.R,
    ISA.V_MAC: InstructionFormat.R,
    ISA.V_REDUCE: InstructionFormat.R,

    ISA.T_LOAD: InstructionFormat.M,
    ISA.T_STORE: InstructionFormat.M,
    ISA.T_MATMUL: InstructionFormat.R,
    ISA.T_CONV: InstructionFormat.R,
    ISA.T_ACT: InstructionFormat.R,

    ISA.DMA_LOAD: InstructionFormat.M,
    ISA.DMA_STORE: InstructionFormat.M,
    ISA.DMA_WAIT: InstructionFormat.M,
    ISA.DMA_SEND: InstructionFormat.M,
    ISA.DMA_RECV: InstructionFormat.M,

    ISA.SYNC: InstructionFormat.S,
    ISA.BARRIER: InstructionFormat.S,
    ISA.SYNC_DMA: InstructionFormat.S,
}


def _require_int(name: str, value: int) -> int:
    if isinstance(value, bool) or not isinstance(value, int):
        raise TypeError(f"{name} must be an integer.")
    return value


def _require_unsigned(name: str, value: int, width: int) -> int:
    value = _require_int(name, value)

    if not isinstance(width, int) or width <= 0:
        raise ValueError("width must be a positive integer.")

    maximum = (1 << width) - 1

    if value < 0 or value > maximum:
        raise ValueError(
            f"{name} must be in range 0..{maximum}; received {value}."
        )

    return value


def _require_opcode(op: ISA) -> ISA:
    if isinstance(op, bool):
        raise TypeError("Opcode must be an ISA member.")

    try:
        opcode = ISA(op)
    except (TypeError, ValueError):
        raise ValueError(f"Unallocated N200 opcode: {op!r}.") from None

    if opcode not in OPCODE_DOMAIN:
        raise ValueError(f"Unallocated N200 opcode: {opcode!r}.")

    return opcode


def get_domain(op: ISA) -> Domain:
    """Return the architectural domain assigned to an opcode."""
    return OPCODE_DOMAIN[_require_opcode(op)]


def get_format(op: ISA) -> InstructionFormat:
    """Return the canonical instruction format for an opcode."""
    return OPCODE_FORMAT[_require_opcode(op)]


def encode_r(
    op: ISA,
    dst: int = 0,
    src0: int = 0,
    src1: int = 0,
    flags: int = 0,
) -> int:
    """Encode a Format R instruction."""

    opcode = _require_opcode(op)

    if get_format(opcode) != InstructionFormat.R:
        raise ValueError(f"{opcode.name} is not a Format R instruction.")

    dst = _require_unsigned("dst", dst, 5)
    src0 = _require_unsigned("src0", src0, 5)
    src1 = _require_unsigned("src1", src1, 5)
    flags = _require_unsigned("flags", flags, 7)

    domain = OPCODE_DOMAIN[opcode]

    return (
        (int(domain) << DOMAIN_SHIFT)
        | (int(opcode) << OPCODE_SHIFT)
        | (dst << 17)
        | (src0 << 12)
        | (src1 << 7)
        | flags
    )


def encode_m(
    op: ISA,
    reg: int = 0,
    base: int = 0,
    imm: int = 0,
) -> int:
    """Encode a Format M instruction."""

    opcode = _require_opcode(op)

    if get_format(opcode) != InstructionFormat.M:
        raise ValueError(f"{opcode.name} is not a Format M instruction.")

    reg = _require_unsigned("reg", reg, 5)
    base = _require_unsigned("base", base, 5)
    imm = _require_unsigned("imm", imm, 12)

    domain = OPCODE_DOMAIN[opcode]

    return (
        (int(domain) << DOMAIN_SHIFT)
        | (int(opcode) << OPCODE_SHIFT)
        | (reg << 17)
        | (base << 12)
        | imm
    )


def encode_s(
    op: ISA,
    scope: int = 0,
    cond: int = 0,
    imm: int = 0,
) -> int:
    """Encode a Format S instruction.

    For SC_BRANCH, imm is the raw 12-bit two's-complement field.
    """

    opcode = _require_opcode(op)

    if get_format(opcode) != InstructionFormat.S:
        raise ValueError(f"{opcode.name} is not a Format S instruction.")

    scope = _require_unsigned("scope", scope, 5)
    cond = _require_unsigned("cond", cond, 5)
    imm = _require_unsigned("imm", imm, 12)

    domain = OPCODE_DOMAIN[opcode]

    return (
        (int(domain) << DOMAIN_SHIFT)
        | (int(opcode) << OPCODE_SHIFT)
        | (scope << 17)
        | (cond << 12)
        | imm
    )


def encode(
    op: ISA,
    *,
    dst: int = 0,
    src0: int = 0,
    src1: int = 0,
    flags: int = 0,
    reg: int = 0,
    base: int = 0,
    scope: int = 0,
    cond: int = 0,
    imm: int = 0,
) -> int:
    """Encode an instruction using its canonical format."""

    opcode = _require_opcode(op)
    instruction_format = get_format(opcode)

    if instruction_format == InstructionFormat.R:
        if reg or base or scope or cond or imm:
            raise ValueError("Format R received Format M/S operands.")

        return encode_r(
            opcode,
            dst=dst,
            src0=src0,
            src1=src1,
            flags=flags,
        )

    if instruction_format == InstructionFormat.M:
        if dst or src0 or src1 or flags or scope or cond:
            raise ValueError("Format M received Format R/S operands.")

        return encode_m(
            opcode,
            reg=reg,
            base=base,
            imm=imm,
        )

    if instruction_format == InstructionFormat.S:
        if dst or src0 or src1 or flags or reg or base:
            raise ValueError("Format S received Format R/M operands.")

        return encode_s(
            opcode,
            scope=scope,
            cond=cond,
            imm=imm,
        )

    raise ValueError(f"Unsupported instruction format for {opcode.name}.")


__all__ = [
    "INSTRUCTION_WIDTH",
    "INSTRUCTION_MASK",
    "DOMAIN_SHIFT",
    "OPCODE_SHIFT",
    "DOMAIN_MASK",
    "OPCODE_MASK",
    "REGISTER_MASK",
    "FLAGS_MASK",
    "IMMEDIATE_MASK",
    "MAX_REGISTER_INDEX",
    "MAX_UNSIGNED_IMMEDIATE",
    "Domain",
    "ISA",
    "DType",
    "InstructionFormat",
    "OPCODE_DOMAIN",
    "OPCODE_FORMAT",
    "get_domain",
    "get_format",
    "encode_r",
    "encode_m",
    "encode_s",
    "encode",
    ]
    
