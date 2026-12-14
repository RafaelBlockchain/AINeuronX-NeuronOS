
"""AINeuronX N200 ISA v2.0.0
Structural validation, tile-group validation and instruction decoding.
"""

from collections.abc import Mapping
from typing import Optional

try:
    from .isa_n200 import (
        INSTRUCTION_MASK,
        DOMAIN_SHIFT,
        OPCODE_SHIFT,
        Domain,
        ISA,
        DType,
        InstructionFormat,
        OPCODE_DOMAIN,
        OPCODE_FORMAT,
        get_format,
    )
except ImportError:
    from isa_n200 import (
        INSTRUCTION_MASK,
        DOMAIN_SHIFT,
        OPCODE_SHIFT,
        Domain,
        ISA,
        DType,
        InstructionFormat,
        OPCODE_DOMAIN,
        OPCODE_FORMAT,
        get_format,
    )


class EncodingError(ValueError):
    """Raised when an instruction violates the N200 encoding rules."""


def _require_word(instruction: int) -> int:
    if isinstance(instruction, bool) or not isinstance(instruction, int):
        raise TypeError("Instruction must be an integer.")

    if instruction < 0 or instruction > INSTRUCTION_MASK:
        raise EncodingError(
            "Instruction must be an unsigned 32-bit value."
        )

    return instruction


def extract_domain(instruction: int) -> int:
    instruction = _require_word(instruction)
    return (instruction >> DOMAIN_SHIFT) & 0xF


def extract_opcode_value(instruction: int) -> int:
    instruction = _require_word(instruction)
    return (instruction >> OPCODE_SHIFT) & 0x3F


def is_legal_instruction_header(instruction: int) -> bool:
    """Check whether domain and opcode form an allocated N200 header."""

    try:
        word = _require_word(instruction)
    except (TypeError, ValueError):
        return False

    domain_value = (word >> 28) & 0xF
    opcode_value = (word >> 22) & 0x3F

    try:
        opcode = ISA(opcode_value)
        domain = Domain(domain_value)
    except ValueError:
        return False

    return (
        opcode in OPCODE_DOMAIN
        and OPCODE_DOMAIN[opcode] == domain
    )


def _validate_tile_group_config(tile_group_config: Mapping) -> dict:
    """Validate and normalize the configured tile-group topology.

    Expected format:
        {
            0: (0, 1, 2, 3),
            1: (4, 5, 6, 7),
        }

    Group IDs must be in range 0..31. Every configured group
    must contain at least one unique, non-negative tile ID.
    """

    if not isinstance(tile_group_config, Mapping):
        raise EncodingError(
            "BARRIER requires tile_group_config as a mapping "
            "of tile-group IDs to tile-member collections."
        )

    normalized = {}

    for group_id, members in tile_group_config.items():
        if (
            isinstance(group_id, bool)
            or not isinstance(group_id, int)
            or not 0 <= group_id <= 31
        ):
            raise EncodingError(
                "Tile-group IDs must be integers in range 0..31."
            )

        if isinstance(members, (str, bytes, bytearray)):
            raise EncodingError(
                f"Tile group {group_id} must use a collection "
                "of tile IDs, not a string or byte sequence."
            )

        if not isinstance(members, (tuple, list, set, frozenset)):
            raise EncodingError(
                f"Tile group {group_id} must use a tuple, list, "
                "set or frozenset of tile IDs."
            )

        if len(members) == 0:
            raise EncodingError(
                f"Tile group {group_id} must contain at least one tile."
            )

        validated_members = []

        for tile_id in members:
            if (
                isinstance(tile_id, bool)
                or not isinstance(tile_id, int)
                or tile_id < 0
            ):
                raise EncodingError(
                    f"Tile IDs in group {group_id} must be "
                    "non-negative integers."
                )

            if tile_id in validated_members:
                raise EncodingError(
                    f"Tile group {group_id} contains duplicate "
                    f"tile ID {tile_id}."
                )

            validated_members.append(tile_id)

        normalized[group_id] = tuple(validated_members)

    return normalized


def _validate_barrier_scope(
    scope: int,
    tile_group_config: Mapping,
) -> None:
    """Require BARRIER scope to identify a configured non-empty group."""

    normalized_config = _validate_tile_group_config(
        tile_group_config
    )

    if scope not in normalized_config:
        raise EncodingError(
            f"BARRIER references unconfigured tile-group ID {scope}."
        )


def _validate_dtype(
    flags: int,
    mnemonic: str,
    allow_activation: bool = False,
) -> None:
    """Validate DType, FP8 subtype and instruction-specific modifiers."""

    dtype_value = flags & 0x7

    try:
        dtype = DType(dtype_value)
    except ValueError:
        raise EncodingError(
            f"{mnemonic}: reserved DType encoding "
            f"0b{dtype_value:03b}."
        ) from None

    fp8_subtype = (flags >> 3) & 0x1
    instruction_modifier = (flags >> 4) & 0x7

    if dtype != DType.FP8 and fp8_subtype != 0:
        raise EncodingError(
            f"{mnemonic}: FP8 subtype bit flags[3] "
            "must be zero for non-FP8 data types."
        )

    if allow_activation:
        if instruction_modifier not in (0b000, 0b001, 0b010):
            raise EncodingError(
                f"{mnemonic}: reserved activation encoding "
                f"0b{instruction_modifier:03b}."
            )
    elif instruction_modifier != 0:
        raise EncodingError(
            f"{mnemonic}: unsupported modifier bits "
            f"0b{instruction_modifier:03b} in flags[6:4]."
        )


def _validate_format_r(
    opcode: ISA,
    dst: int,
    src0: int,
    src1: int,
    flags: int,
) -> None:
    mnemonic = opcode.name

    if opcode == ISA.SC_NOP:
        if dst != 0 or src0 != 0 or src1 != 0 or flags != 0:
            raise EncodingError(
                "SC_NOP requires all Format R payload fields to be zero."
            )
        return

    if opcode in (ISA.SC_ADD, ISA.SC_SUB):
        if flags != 0:
            raise EncodingError(
                f"{mnemonic} requires flags[6:0] to be zero."
            )
        return

    if opcode in (
        ISA.V_ADD,
        ISA.V_MUL,
        ISA.V_MAC,
        ISA.V_REDUCE,
    ):
        _validate_dtype(flags, mnemonic)

        if opcode == ISA.V_REDUCE and src1 != 0:
            raise EncodingError(
                "V_REDUCE requires src1 to be zero."
            )
        return

    if opcode in (
        ISA.T_MATMUL,
        ISA.T_CONV,
    ):
        _validate_dtype(flags, mnemonic)
        return

    if opcode == ISA.T_ACT:
        _validate_dtype(
            flags,
            mnemonic,
            allow_activation=True,
        )

        if src1 != 0:
            raise EncodingError(
                "T_ACT requires src1 to be zero."
            )
        return

    raise EncodingError(
        f"{mnemonic} has no defined Format R validation rule."
    )


def _validate_format_m(
    opcode: ISA,
    reg: int,
    base: int,
    imm: int,
) -> None:
    if opcode == ISA.DMA_WAIT:
        if base != 0:
            raise EncodingError(
                "DMA_WAIT requires the base field to be zero."
            )

        if imm != 0:
            raise EncodingError(
                "DMA_WAIT requires the immediate field to be zero."
            )
            
def _validate_format_s(
    opcode: ISA,
    scope: int,
    cond: int,
    imm: int,
    tile_group_config: Optional[Mapping] = None,
) -> None:
    if opcode == ISA.SC_BRANCH:
        if scope != 0:
            raise EncodingError(
                "SC_BRANCH requires the scope field to be zero."
            )
        return

    if opcode == ISA.SYNC:
        if scope != 0 or cond != 0 or imm != 0:
            raise EncodingError(
                "SYNC requires all Format S payload fields to be zero."
            )
        return

    if opcode == ISA.BARRIER:
        if cond != 0 or imm != 0:
            raise EncodingError(
                "BARRIER requires cond and imm fields to be zero."
            )

        if tile_group_config is None:
            raise EncodingError(
                "BARRIER requires an explicit tile_group_config."
            )

        _validate_barrier_scope(scope, tile_group_config)
        return

    if opcode == ISA.SYNC_DMA:
        if scope != 0 or cond != 0 or imm != 0:
            raise EncodingError(
                "SYNC_DMA requires all Format S payload fields to be zero."
            )
        return

    raise EncodingError(
        f"{opcode.name} has no defined Format S validation rule."
    )


def is_legal_instruction(
    instruction: int,
    tile_group_config: Optional[Mapping] = None,
) -> bool:
    """Return True only for structurally legal N200 instructions.

    BARRIER additionally requires an explicit, valid tile-group
    configuration containing the encoded scope.
    """

    try:
        validate_instruction(
            instruction,
            tile_group_config=tile_group_config,
        )
    except (EncodingError, TypeError, ValueError):
        return False

    return True


def validate_instruction(
    instruction: int,
    tile_group_config: Optional[Mapping] = None,
) -> int:
    """Validate a complete instruction and return its 32-bit word.

    For BARRIER, tile_group_config is mandatory and must map
    configured group IDs to non-empty collections of tile IDs.
    """

    word = _require_word(instruction)

    if not is_legal_instruction_header(word):
        domain_value = (word >> 28) & 0xF
        opcode_value = (word >> 22) & 0x3F

        raise EncodingError(
            "Illegal N200 instruction header: "
            f"domain=0x{domain_value:X}, "
            f"opcode=0x{opcode_value:02X}."
        )

    opcode_value = (word >> 22) & 0x3F
    opcode = ISA(opcode_value)
    instruction_format = get_format(opcode)

    field_21_17 = (word >> 17) & 0x1F
    field_16_12 = (word >> 12) & 0x1F
    field_11_7 = (word >> 7) & 0x1F
    field_6_0 = word & 0x7F
    immediate = word & 0xFFF

    if instruction_format == InstructionFormat.R:
        _validate_format_r(
            opcode,
            field_21_17,
            field_16_12,
            field_11_7,
            field_6_0,
        )

    elif instruction_format == InstructionFormat.M:
        _validate_format_m(
            opcode,
            field_21_17,
            field_16_12,
            immediate,
        )

    elif instruction_format == InstructionFormat.S:
        _validate_format_s(
            opcode,
            field_21_17,
            field_16_12,
            immediate,
            tile_group_config=tile_group_config,
        )

    else:
        raise EncodingError(
            f"Unsupported instruction format for {opcode.name}."
        )

    return word


def decode_word(
    instruction: int,
    strict: bool = True,
    tile_group_config: Optional[Mapping] = None,
) -> dict:
    """Decode a 32-bit instruction into its architectural fields.

    When strict=True, the complete instruction must be legal.
    When strict=False, raw fields are returned even for illegal
    domain/opcode combinations or invalid structural payloads.

    BARRIER legality is evaluated using tile_group_config.
    """

    word = _require_word(instruction)

    if strict:
        validate_instruction(
            word,
            tile_group_config=tile_group_config,
        )

    domain_value = (word >> 28) & 0xF
    opcode_value = (word >> 22) & 0x3F

    try:
        domain = Domain(domain_value)
    except ValueError:
        domain = None

    try:
        opcode = ISA(opcode_value)
    except ValueError:
        opcode = None

    header_legal = is_legal_instruction_header(word)
    instruction_legal = is_legal_instruction(
        word,
        tile_group_config=tile_group_config,
    )

    decoded = {
        "word": word,
        "domain": domain,
        "domain_value": domain_value,
        "opcode": opcode,
        "opcode_value": opcode_value,
        "format": (
            OPCODE_FORMAT[opcode]
            if opcode in OPCODE_FORMAT
            else InstructionFormat.INVALID
        ),
        "header_legal": header_legal,
        "instruction_legal": instruction_legal,
        "dst": (word >> 17) & 0x1F,
        "src0": (word >> 12) & 0x1F,
        "src1": (word >> 7) & 0x1F,
        "flags": word & 0x7F,
        "reg": (word >> 17) & 0x1F,
        "base": (word >> 12) & 0x1F,
        "scope": (word >> 17) & 0x1F,
        "cond": (word >> 12) & 0x1F,
        "imm": word & 0xFFF,
    }

    return decoded


def decode_signed_immediate(value: int, width: int = 12) -> int:
    """Interpret an unsigned bit field as a signed two's-complement value."""

    if isinstance(width, bool) or not isinstance(width, int):
        raise TypeError("width must be an integer.")

    if width < 1 or width > 32:
        raise ValueError("width must be in range 1..32.")

    if isinstance(value, bool) or not isinstance(value, int):
        raise TypeError("value must be an integer.")

    maximum = (1 << width) - 1

    if value < 0 or value > maximum:
        raise ValueError(
            f"value must be in range 0..{maximum} for width {width}."
        )

    sign_bit = 1 << (width - 1)

    if value & sign_bit:
        return value - (1 << width)

    return value


def encode_signed_immediate(value: int, width: int = 12) -> int:
    """Encode a signed integer as a two's-complement bit field."""

    if isinstance(width, bool) or not isinstance(width, int):
        raise TypeError("width must be an integer.")

    if width < 1 or width > 32:
        raise ValueError("width must be in range 1..32.")

    if isinstance(value, bool) or not isinstance(value, int):
        raise TypeError("value must be an integer.")

    minimum = -(1 << (width - 1))
    maximum = (1 << (width - 1)) - 1

    if value < minimum or value > maximum:
        raise ValueError(
            f"signed value must be in range {minimum}..{maximum}."
        )

    return value & ((1 << width) - 1)


__all__ = [
    "EncodingError",
    "extract_domain",
    "extract_opcode_value",
    "is_legal_instruction_header",
    "is_legal_instruction",
    "validate_instruction",
    "decode_word",
    "decode_signed_immediate",
    "encode_signed_immediate",
    ]
