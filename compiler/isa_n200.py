from enum import IntEnum


class Domain(IntEnum):
    """Dominios oficiales de la arquitectura N200 ([31:28])."""
    SCALAR = 0x0
    VECTOR = 0x1
    TENSOR = 0x2
    DMA    = 0x3
    SYNC   = 0x4
    RSVD   = 0xF


class ISA(IntEnum):
    """Opcodes canonicos de 6 bits ([27:22]) alineados con ax_isa_defs.sv."""
    # --- SCALAR (0x00 - 0x0F) ---
    SC_NOP    = 0x00
    SC_ADD    = 0x01
    SC_SUB    = 0x02
    SC_BRANCH = 0x03

    # --- VECTOR (0x10 - 0x1F) ---
    V_LOAD    = 0x10
    V_STORE   = 0x11
    V_ADD     = 0x12
    V_MUL     = 0x13
    V_MAC     = 0x14
    V_REDUCE  = 0x15

    # --- TENSOR (0x20 - 0x2F) ---
    T_LOAD    = 0x20
    T_STORE   = 0x21
    T_MATMUL  = 0x22
    T_CONV    = 0x23
    T_ACT     = 0x24

    # --- DMA (0x30 - 0x37) ---
    DMA_LOAD  = 0x30  # Reemplaza LD_LOCAL
    DMA_STORE = 0x31  # Reemplaza ST_LOCAL
    DMA_WAIT  = 0x32
    DMA_SEND  = 0x33
    DMA_RECV  = 0x34

    # --- SYNCHRONIZATION (0x38 - 0x3F) ---
    SYNC      = 0x38
    BARRIER   = 0x39
    SYNC_DMA  = 0x3A
    SEND      = 0x3B
    RECV      = 0x3C


class DType(IntEnum):
    """Tipos de datos soportados en flags [2:0]."""
    INT8  = 0b000
    INT16 = 0b001
    FP8   = 0b010
    FP16  = 0b011
    FP32  = 0b100


# Mapa automatico de Opcode -> Dominio
OPCODE_DOMAIN: dict[ISA, Domain] = {
    ISA.SC_NOP: Domain.SCALAR, ISA.SC_ADD: Domain.SCALAR,
    ISA.SC_SUB: Domain.SCALAR, ISA.SC_BRANCH: Domain.SCALAR,
    ISA.V_LOAD: Domain.VECTOR, ISA.V_STORE: Domain.VECTOR,
    ISA.V_ADD: Domain.VECTOR, ISA.V_MUL: Domain.VECTOR,
    ISA.V_MAC: Domain.VECTOR, ISA.V_REDUCE: Domain.VECTOR,
    ISA.T_LOAD: Domain.TENSOR, ISA.T_STORE: Domain.TENSOR,
    ISA.T_MATMUL: Domain.TENSOR, ISA.T_CONV: Domain.TENSOR,
    ISA.T_ACT: Domain.TENSOR,
    ISA.DMA_LOAD: Domain.DMA, ISA.DMA_STORE: Domain.DMA,
    ISA.DMA_WAIT: Domain.DMA, ISA.DMA_SEND: Domain.DMA,
    ISA.DMA_RECV: Domain.DMA,
    ISA.SYNC: Domain.SYNC, ISA.BARRIER: Domain.SYNC,
    ISA.SYNC_DMA: Domain.SYNC, ISA.SEND: Domain.SYNC,
    ISA.RECV: Domain.SYNC,
}


def encode_r(op: ISA, dst: int = 0, src0: int = 0, src1: int = 0, flags: int = 0) -> int:
    """Empaqueta una instruccion Formato R (registros) en una palabra de 32 bits."""
    domain = OPCODE_DOMAIN[op]
    return (
        ((domain & 0xF) << 28)
        | ((op & 0x3F) << 22)
        | ((dst & 0x1F) << 17)
        | ((src0 & 0x1F) << 12)
        | ((src1 & 0x1F) << 7)
        | (flags & 0x7F)
    )


def encode_m(op: ISA, reg: int = 0, base: int = 0, imm: int = 0) -> int:
    """Empaqueta una instruccion Formato M (memoria/DMA con inmediato de 12 bits) en 32 bits."""
    domain = OPCODE_DOMAIN[op]
    return (
        ((domain & 0xF) << 28)
        | ((op & 0x3F) << 22)
        | ((reg & 0x1F) << 17)
        | ((base & 0x1F) << 12)
        | (imm & 0xFFF)
    )
    
