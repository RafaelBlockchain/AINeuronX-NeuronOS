"""
AINeuronX N200 — ISA Instruction Matrix & Binary Codec (v1.0.0-FREEZE)
File: compiler/isa_n200.py
Copyright (c) 2026 AINeuronX. All rights reserved.
"""

from enum import IntEnum
from dataclasses import dataclass
from typing import Dict, Tuple


ISA_VERSION = "1.0.0-FREEZE"


class Domain(IntEnum):
    SCALAR = 0b000  # 0x0
    VECTOR = 0b001  # 0x1
    TENSOR = 0b010  # 0x2
    DMA    = 0b011  # 0x3
    SYNC   = 0b100  # 0x4


class DType(IntEnum):
    FP16     = 0b00
    FP8_E4M3 = 0b01
    FP8_E5M2 = 0b10
    INT32    = 0b11


class ErrorCode(IntEnum):
    NONE          = 0x00
    ILLEGAL_INST  = 0x01
    UNALIGNED_MEM = 0x02
    TILE_OVERFLOW = 0x03
    DMA_TIMEOUT   = 0x04


# Instruction Table: Mnemonic -> (Domain, Opcode)
ISA_MATRIX: Dict[str, Tuple[Domain, int]] = {
    # SCALAR Domain (0x0)
    "S.NOP":   (Domain.SCALAR, 0x00),
    "S.ADD":   (Domain.SCALAR, 0x01),
    "S.SUB":   (Domain.SCALAR, 0x02),
    "S.MUL":   (Domain.SCALAR, 0x03),
    "S.ADDI":  (Domain.SCALAR, 0x04),
    "S.LDW":   (Domain.SCALAR, 0x05),
    "S.STW":   (Domain.SCALAR, 0x06),
    "S.BEQ":   (Domain.SCALAR, 0x07),
    "S.BLT":   (Domain.SCALAR, 0x08),
    "S.JMP":   (Domain.SCALAR, 0x09),
    "S.CSRR":  (Domain.SCALAR, 0x0A),
    "S.CSRW":  (Domain.SCALAR, 0x0B),
    "S.HALT":  (Domain.SCALAR, 0x1F),

    # VECTOR Domain (0x1)
    "V.ADD":    (Domain.VECTOR, 0x01),
    "V.SUB":    (Domain.VECTOR, 0x02),
    "V.MUL":    (Domain.VECTOR, 0x03),
    "V.FMA":    (Domain.VECTOR, 0x04),
    "V.RELU":   (Domain.VECTOR, 0x05),
    "V.GELU":   (Domain.VECTOR, 0x06),
    "V.EXP":    (Domain.VECTOR, 0x07),
    "V.RSQRT":  (Domain.VECTOR, 0x08),
    "V.REDUCE": (Domain.VECTOR, 0x09),
    "V.CVT":    (Domain.VECTOR, 0x0A),

    # TENSOR Domain (0x2)
    "T.CFG":    (Domain.TENSOR, 0x01),
    "T.LOAD.A": (Domain.TENSOR, 0x02),
    "T.LOAD.B": (Domain.TENSOR, 0x03),
    "T.GEMM":   (Domain.TENSOR, 0x04),
    "T.STORE":  (Domain.TENSOR, 0x05),
    "T.ZERO":   (Domain.TENSOR, 0x06),
    "T.TRANS":  (Domain.TENSOR, 0x07),

    # DMA Domain (0x3)
    "D.COPY.IN":  (Domain.DMA, 0x01),
    "D.COPY.OUT": (Domain.DMA, 0x02),
    "D.PREFETCH": (Domain.DMA, 0x03),
    "D.FENCE":    (Domain.DMA, 0x04),

    # SYNC Domain (0x4)
    "Y.WAIT.T":  (Domain.SYNC, 0x01),
    "Y.WAIT.D":  (Domain.SYNC, 0x02),
    "Y.BARRIER": (Domain.SYNC, 0x03),
    "Y.SIGNAL":  (Domain.SYNC, 0x04),
}

# Reverse lookup: (Domain, Opcode) -> Mnemonic
REVERSE_ISA_MATRIX: Dict[Tuple[int, int], str] = {
    (int(dom), op): name for name, (dom, op) in ISA_MATRIX.items()
}


@dataclass(frozen=True)
class DecodedInstruction:
    mnemonic: str
    domain: Domain
    opcode: int
    rd: int
    rs1: int
    rs2: int
    flags_imm: int


def build_flags(dtype: DType = DType.FP16, acc_en: bool = False, sat_en: bool = False) -> int:
    """Packs DType and execution flags into the 6-bit FLAGS field [5:0]."""
    flags = int(dtype) & 0x3
    if acc_en:
        flags |= (1 << 2)
    if sat_en:
        flags |= (1 << 3)
    return flags


def encode_inst(mnemonic: str, rd: int = 0, rs1: int = 0, rs2: int = 0, flags_imm: int = 0) -> int:
    """Encodes an N200 instruction into a 32-bit unsigned integer."""
    key = mnemonic.upper().strip()
    if key not in ISA_MATRIX:
        raise ValueError(f"Unknown N200 mnemonic: {mnemonic}")

    domain, opcode = ISA_MATRIX[key]
    if not (0 <= rd <= 63 and 0 <= rs1 <= 63 and 0 <= rs2 <= 63 and 0 <= flags_imm <= 63):
        raise ValueError("Operand or flags_imm out of 6-bit range (0..63)")

    word = (
        ((int(domain) & 0x7) << 29)
        | ((opcode & 0x1F) << 24)
        | ((rd & 0x3F) << 18)
        | ((rs1 & 0x3F) << 12)
        | ((rs2 & 0x3F) << 6)
        | (flags_imm & 0x3F)
    )
    return word & 0xFFFFFFFF


def decode_inst(word: int) -> DecodedInstruction:
    """Decodes a 32-bit unsigned word into a structured N200 instruction."""
    raw_dom = (word >> 29) & 0x7
    opcode = (word >> 24) & 0x1F
    rd = (word >> 18) & 0x3F
    rs1 = (word >> 12) & 0x3F
    rs2 = (word >> 6) & 0x3F
    flags_imm = word & 0x3F

    if raw_dom > Domain.SYNC:
        raise RuntimeError(f"ERR_ILLEGAL_INST (0x{ErrorCode.ILLEGAL_INST:02X}): Reserved domain {raw_dom}")

    mnemonic = REVERSE_ISA_MATRIX.get((raw_dom, opcode))
    if mnemonic is None:
        raise RuntimeError(
            f"ERR_ILLEGAL_INST (0x{ErrorCode.ILLEGAL_INST:02X}): Undefined opcode 0x{opcode:02X} in domain {raw_dom}"
        )

    # Check reserved bits [5:4] for Vector and Tensor domains
    if raw_dom in (Domain.VECTOR, Domain.TENSOR) and ((flags_imm >> 4) & 0x3) != 0:
        raise RuntimeError(f"ERR_ILLEGAL_INST (0x{ErrorCode.ILLEGAL_INST:02X}): Non-zero reserved flag bits")

    return DecodedInstruction(
        mnemonic=mnemonic,
        domain=Domain(raw_dom),
        opcode=opcode,
        rd=rd,
        rs1=rs1,
        rs2=rs2,
        flags_imm=flags_imm,
)
    
