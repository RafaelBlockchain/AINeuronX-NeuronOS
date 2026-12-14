from collections.abc import Mapping
from dataclasses import dataclass
from enum import IntEnum
from typing import Optional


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

    SC_NOP = 0x00
    SC_ADD = 0x01
    SC_SUB = 0x02
    SC_BRANCH = 0x03

    V_LOAD = 0x10
    V_STORE = 0x11
    V_ADD = 0x12
    V_MUL = 0x13
    V_MAC = 0x14
    V_REDUCE = 0x15

    T_LOAD = 0x20
    T_STORE = 0x21
    T_MATMUL = 0x22
    T_CONV = 0x23
    T_ACT = 0x24

    DMA_LOAD = 0x30
    DMA_STORE = 0x31
    DMA_WAIT = 0x32
    DMA_SEND = 0x33
    DMA_RECV = 0x34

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


def _require_word(word: int) -> int:
    if isinstance(word, bool) or not isinstance(word, int):
        raise TypeError("N200 instruction word must be an integer")

    if word < 0 or word > 0xFFFFFFFF:
        raise ValueError(
            "N200 instruction word must be an unsigned 32-bit value"
        )

    return word


def _validate_tile_group_config(
    tile_group_config: Mapping,
) -> dict[int, tuple[int, ...]]:
    if not isinstance(tile_group_config, Mapping):
        raise ValueError(
            "BARRIER requires tile_group_config as a mapping"
        )

    normalized: dict[int, tuple[int, ...]] = {}

    for group_id, members in tile_group_config.items():
        if (
            isinstance(group_id, bool)
            or not isinstance(group_id, int)
            or not 0 <= group_id <= 31
        ):
            raise ValueError(
                "Tile-group IDs must be integers in range 0..31"
            )

        if isinstance(members, (str, bytes, bytearray)):
            raise ValueError(
                "Tile-group members cannot be strings or byte sequences"
            )

        if not isinstance(members, (tuple, list, set, frozenset)):
            raise ValueError(
                "Tile-group members must be tuple, list, set or frozenset"
            )

        if not members:
            raise ValueError(
                f"Tile group {group_id} must contain at least one tile"
            )

        validated_members = []

        for tile_id in members:
            if (
                isinstance(tile_id, bool)
                or not isinstance(tile_id, int)
                or tile_id < 0
            ):
                raise ValueError(
                    "Tile IDs must be non-negative integers"
                )

            if tile_id in validated_members:
                raise ValueError(
                    f"Tile group {group_id} contains duplicate tile IDs"
                )

            validated_members.append(tile_id)

        normalized[group_id] = tuple(validated_members)

    return normalized


def _validate_dtype_flags(
    flags: int,
    allow_activation: bool = False,
) -> bool:
    dtype = flags & 0x7
    fp8_subtype = (flags >> 3) & 0x1
    modifier = (flags >> 4) & 0x7

    # INT8, INT16, FP8, FP16 y FP32.
    if dtype not in (0b000, 0b001, 0b010, 0b011, 0b100):
        return False

    if dtype != 0b010 and fp8_subtype != 0:
        return False

    if allow_activation:
        return modifier in (0b000, 0b001, 0b010)

    return modifier == 0


def _validate_structure(
    opcode: Opcode,
    dst: int,
    src0: int,
    src1: int,
    flags: int,
    imm: int,
    tile_group_config: Optional[Mapping],
) -> bool:
    # Format R: instrucciones escalares.
    if opcode == Opcode.SC_NOP:
        return dst == 0 and src0 == 0 and src1 == 0 and flags == 0

    if opcode in (Opcode.SC_ADD, Opcode.SC_SUB):
        return flags == 0

    # Format R: instrucciones vectoriales.
    if opcode in (
        Opcode.V_ADD,
        Opcode.V_MUL,
        Opcode.V_MAC,
        Opcode.V_REDUCE,
    ):
        if not _validate_dtype_flags(flags):
            return False

        if opcode == Opcode.V_REDUCE and src1 != 0:
            return False

        return True

    # Format R: instrucciones tensoriales.
    if opcode in (Opcode.T_MATMUL, Opcode.T_CONV):
        return _validate_dtype_flags(flags)

    if opcode == Opcode.T_ACT:
        return (
            _validate_dtype_flags(flags, allow_activation=True)
            and src1 == 0
        )

    # Format M.
    if opcode == Opcode.DMA_WAIT:
        return src0 == 0 and imm == 0

    if opcode in (
        Opcode.V_LOAD,
        Opcode.V_STORE,
        Opcode.T_LOAD,
        Opcode.T_STORE,
        Opcode.DMA_LOAD,
        Opcode.DMA_STORE,
        Opcode.DMA_SEND,
        Opcode.DMA_RECV,
    ):
        return True

    # Format S.
    if opcode == Opcode.SC_BRANCH:
        return dst == 0

    if opcode in (Opcode.SYNC, Opcode.SYNC_DMA):
        return dst == 0 and src0 == 0 and imm == 0

    if opcode == Opcode.BARRIER:
        if src0 != 0 or imm != 0:
            return False

        if tile_group_config is None:
            return False

        try:
            normalized = _validate_tile_group_config(
                tile_group_config
            )
        except (TypeError, ValueError):
            return False

        return dst in normalized

    return False


def decode_word(
    word: int,
    tile_group_config: Optional[Mapping] = None,
) -> DecodedInstruction:
    """
    Decodifica y valida una instrucción N200 de 32 bits.

    Comprueba:
    - Entrada estricta de 32 bits sin signo.
    - Dominio y correspondencia dominio/opcode.
    - Restricciones estructurales de formatos R, M y S.
    - DType, subtipo FP8 y modificadores.
    - Restricciones específicas de DMA_WAIT, T_ACT y V_REDUCE.
    - Campos reservados de SYNC, SYNC_DMA y SC_BRANCH.
    - Configuración topológica obligatoria para BARRIER.

    Una palabra de 32 bits con codificación ilegal se devuelve
    con illegal=True. Las entradas fuera del rango uint32 generan
    TypeError o ValueError.
    """
    word = _require_word(word)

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

    structurally_legal = (
        legal_pair
        and _validate_structure(
            opcode=opcode,
            dst=dst,
            src0=src0,
            src1=src1,
            flags=flags,
            imm=imm,
            tile_group_config=tile_group_config,
        )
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
        illegal=not structurally_legal,
)
        
