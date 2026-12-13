
from dataclasses import dataclass
from enum import IntEnum


class Domain(IntEnum):
    """Dominios oficiales de la arquitectura N200 ([31:28])."""
    SCALAR = 0x0
    VECTOR = 0x1
    TENSOR = 0x2
    DMA = 0x3
    SYNC = 0x4
    RSVD = 0xF


class Opcode(IntEnum):
    """Opcodes canónicos de 6 bits ([27:22])."""

    # SCALAR (0x00 - 0x0F)
    SC_NOP = 0x00
    SC_ADD = 0x01
    SC_SUB = 0x02
    SC_BRANCH = 0x03

    # VECTOR (0x10 - 0x1F)
    V_LOAD = 0x10
    V_STORE = 0x11
    V_ADD = 0x12
    V_MUL = 0x13
    V_MAC = 0x14
    V_REDUCE = 0x15

    # TENSOR (0x20 - 0x2F)
    T_LOAD = 0x20
    T_STORE = 0x21
    T_MATMUL = 0x22
    T_CONV = 0x23
    T_ACT = 0x24

    # DMA (0x30 - 0x37)
    DMA_LOAD = 0x30
    DMA_STORE = 0x31
    DMA_WAIT = 0x32
    DMA_SEND = 0x33
    DMA_RECV = 0x34

    # SYNCHRONIZATION (0x38 - 0x3F)
    SYNC = 0x38
    BARRIER = 0x39
    SYNC_DMA = 0x3A


OPCODES_BY_DOMAIN: dict[Domain, frozenset[Opcode]] = {
    Domain.SCALAR: frozenset({
        Opcode.SC_NOP,
        Opcode.SC_ADD,
        Opcode.SC_SUB,
        Opcode.SC_BRANCH,
    }),
    Domain.VECTOR: frozenset({
        Opcode.V_LOAD,
        Opcode.V_STORE,
        Opcode.V_ADD,
        Opcode.V_MUL,
        Opcode.V_MAC,
        Opcode.V_REDUCE,
    }),
    Domain.TENSOR: frozenset({
        Opcode.T_LOAD,
        Opcode.T_STORE,
        Opcode.T_MATMUL,
        Opcode.T_CONV,
        Opcode.T_ACT,
    }),
    Domain.DMA: frozenset({
        Opcode.DMA_LOAD,
        Opcode.DMA_STORE,
        Opcode.DMA_WAIT,
        Opcode.DMA_SEND,
        Opcode.DMA_RECV,
    }),
    Domain.SYNC: frozenset({
        Opcode.SYNC,
        Opcode.BARRIER,
        Opcode.SYNC_DMA,
    }),
}


# Modelo de rendimiento estimado para el emulador funcional
# (ciclos a 75 MHz). No constituye una garantía temporal de hardware.
LATENCY_TABLE: dict[Opcode, int] = {
    Opcode.SC_NOP: 1,
    Opcode.SC_ADD: 1,
    Opcode.SC_SUB: 1,
    Opcode.SC_BRANCH: 2,
    Opcode.V_LOAD: 4,
    Opcode.V_STORE: 4,
    Opcode.V_ADD: 4,
    Opcode.V_MUL: 4,
    Opcode.V_MAC: 4,
    Opcode.V_REDUCE: 8,
    Opcode.T_LOAD: 8,
    Opcode.T_STORE: 8,
    Opcode.T_MATMUL: 32,
    Opcode.T_CONV: 32,
    Opcode.T_ACT: 8,
    Opcode.DMA_LOAD: 8,
    Opcode.DMA_STORE: 8,
    Opcode.DMA_WAIT: 1,
    Opcode.DMA_SEND: 8,
    Opcode.DMA_RECV: 8,
    Opcode.SYNC: 1,
    Opcode.BARRIER: 2,
    Opcode.SYNC_DMA: 1,
}


@dataclass(frozen=True)
class DecodedInstruction:
    """Representación decodificada de una instrucción N200."""
    raw: int
    domain: Domain
    opcode: Opcode
    dst: int
    src0: int
    src1: int
    flags: int
    imm: int
    illegal: bool = False


def decode_word(word: int) -> DecodedInstruction:
    """
    Decodifica una palabra N200 de 32 bits.

    Comprueba:
    - Dominio arquitectónico.
    - Existencia del opcode.
    - Correspondencia entre dominio y opcode.

    La validación de campos específicos del formato corresponde
    al validador estructural completo de la ISA.
    """
    if not isinstance(word, int):
        raise TypeError("N200 instruction word must be an integer")

    word &= 0xFFFFFFFF

    raw_domain = (word >> 28) & 0xF
    raw_opcode = (word >> 22) & 0x3F

    dst = (word >> 17) & 0x1F
    src0 = (word >> 12) & 0x1F
    src1 = (word >> 7) & 0x1F
    flags = word & 0x7F
    imm = word & 0xFFF

    try:
        domain = Domain(raw_domain)
    except ValueError:
        domain = Domain.RSVD

    try:
        opcode = Opcode(raw_opcode)
    except ValueError:
        opcode = Opcode.SC_NOP

    legal_domain = domain in OPCODES_BY_DOMAIN
    legal_opcode = raw_opcode in Opcode._value2member_map_

    legal_pair = (
        legal_domain
        and legal_opcode
        and opcode in OPCODES_BY_DOMAIN[domain]
    )

    return DecodedInstruction(
        raw=word,
        domain=domain,
        opcode=opcode,
        dst=dst,
        src0=src0,
        src1=src1,
        flags=flags,
        imm=imm,
        illegal=not legal_pair,
    )
    
