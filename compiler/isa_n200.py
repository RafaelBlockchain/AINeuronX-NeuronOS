"""
AINeuronX N200 — ISA Instruction Matrix & Binary Codec (v1.0.0-FREEZE)
File: compiler/isa_n200.py
Synced 1:1 with RTL/decoder/isa_decoder.sv and verification/ics55/test_isa_conformance.py
Copyright (c) 2026 AINeuronX. All rights reserved.
"""

from enum import IntEnum
from dataclasses import dataclass
from typing import Dict, Tuple


ISA_VERSION = "1.0.0-FREEZE"


class Domain(IntEnum):
    SCALAR = 0x0
    VECTOR = 0x1
    TENSOR = 0x2
    DMA    = 0x3
    SYNC   = 0x4
    # 0x5..0xF reserved for N300-N900


class DType(IntEnum):
    FP16     = 0b00
    FP8_E4M3 = 0b01
    FP8_E5M2 = 0b10
    INT32    = 0b11


ISA: Dict[str, Tuple[Domain, int]] = {
    # SCALAR (0x0)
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
    "S.HALT":  (Domain.SCALAR, 0x3F),

    # VECTOR (0x1)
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

    # TENSOR (0x2)
    "T.CFG":    (Domain.TENSOR, 0x01),
    "T.LOAD.A": (Domain.TENSOR, 0x02),
    "T.LOAD.B": (Domain.TENSOR, 0x03),
    "T.GEMM":   (Domain.TENSOR, 0x04),
    "T.STORE":  (Domain.TENSOR, 0x05),
    "T.ZERO":   (Domain.TENSOR, 0x06),
    "T.TRANS":  (Domain.TENSOR, 0x07),

    # DMA (0x3)
    "D.COPY.IN":  (Domain.DMA, 0x01),
    "D.COPY.OUT": (Domain.DMA, 0x02),
    "D.PREFETCH": (Domain.DMA, 0x03),
    "D.FENCE":    (Domain.DMA, 0x04),

    # SYNC (0x4)
    "Y.WAIT.T":  (Domain.SYNC, 0x01),
    "Y.WAIT.D":  (Domain.SYNC, 0x02),
    "Y.BARRIER": (Domain.SYNC, 0x03),
    "Y.SIGNAL":  (Domain.SYNC, 0x04),
}

# Alias for v1.0 documentation consistency
ISA_MATRIX = ISA

REVERSE_ISA_MATRIX: Dict[Tuple[int, int], str] = {
    (int(dom), op): name for name, (dom, op) in ISA.items()
}


@dataclass(frozen=True)
class DecodedInstruction:
    mnemonic: str
    domain: int
    opcode: int
    dst: int
    src0: int
    src1: int
    flags: int
    imm: int
    illegal_instr: bool


def build_flags(dtype: DType = DType.FP16, acc_en: bool = False, sat_en: bool = False) -> int:
    """Packs DType and execution flags into the 7-bit FLAGS field [6:0]."""
    flags = int(dtype) & 0x3
    if acc_en:
        flags |= (1 << 2)
    if sat_en:
        flags |= (1 << 3)
    return flags & 0x7F


def encode_r(mnemonic: str, dst: int = 0, src0: int = 0, src1: int = 0, flags: int = 0) -> int:
    """Encodes a register-type instruction matching isa_decoder.sv."""
    key = mnemonic.upper().strip()
    if key not in ISA:
        raise ValueError(f"Unknown N200 mnemonic: {mnemonic}")

    domain, opcode = ISA[key]
    if not (0 <= dst <= 31 and 0 <= src0 <= 31 and 0 <= src1 <= 31 and 0 <= flags <= 127):
        raise ValueError("Register (0..31) or flags (0..127) out of range")

    return (
        ((int(domain) & 0xF) << 28)
        | ((opcode & 0x3F) << 22)
        | ((dst & 0x1F) << 17)
        | ((src0 & 0x1F) << 12)
        | ((src1 & 0x1F) << 7)
        | (flags & 0x7F)
    ) & 0xFFFFFFFF


def encode_m(mnemonic: str, dst: int = 0, src0: int = 0, imm: int = 0) -> int:
    """Encodes a memory/immediate-type instruction (12-bit imm [11:0]) matching isa_decoder.sv."""
    key = mnemonic.upper().strip()
    if key not in ISA:
        raise ValueError(f"Unknown N200 mnemonic: {mnemonic}")

    domain, opcode = ISA[key]
    if not (0 <= dst <= 31 and 0 <= src0 <= 31 and -2048 <= imm <= 4095):
        raise ValueError("Register (0..31) or imm12 (-2048..4095) out of range")

    return (
        ((int(domain) & 0xF) << 28)
        | ((opcode & 0x3F) << 22)
        | ((dst & 0x1F) << 17)
        | ((src0 & 0x1F) << 12)
        | (imm & 0xFFF)
    ) & 0xFFFFFFFF


# Aliases for v1.0 specification naming
encode_r_type = encode_r
encode_i_type = encode_m


def decode_inst(instr: int) -> DecodedInstruction:
    """Bit-exact replica of RTL/decoder/isa_decoder.sv."""
    domain = (instr >> 28) & 0xF
    opcode = (instr >> 22) & 0x3F
    dst    = (instr >> 17) & 0x1F
    src0   = (instr >> 12) & 0x1F
    src1   = (instr >> 7)  & 0x1F
    flags  = instr & 0x7F
    imm    = instr & 0xFFF

    illegal_instr = domain > 0x4
    mnemonic = REVERSE_ISA_MATRIX.get((domain, opcode), "UNKNOWN")

    return DecodedInstruction(
        mnemonic=mnemonic,
        domain=domain,
        opcode=opcode,
        dst=dst,
        src0=src0,
        src1=src1,
        flags=flags,
        imm=imm,
        illegal_instr=illegal_instr,
)
    
