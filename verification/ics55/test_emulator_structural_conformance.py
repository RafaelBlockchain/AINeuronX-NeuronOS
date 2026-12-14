import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT))

from emulator.core.isa import decode_word


def make_word(domain, opcode, dst=0, src0=0, src1=0, flags=0, imm=0):
    return (
        ((domain & 0xF) << 28)
        | ((opcode & 0x3F) << 22)
        | ((dst & 0x1F) << 17)
        | ((src0 & 0x1F) << 12)
        | ((src1 & 0x1F) << 7)
        | (flags & 0x7F)
        | (imm & 0xFFF)
    )


def assert_illegal(word, description, config=None):
    decoded = decode_word(word, tile_group_config=config)
    assert decoded.illegal, (
        f"Emulator accepted illegal instruction: {description}"
    )


def verify_strict_word_range():
    for invalid in (-1, 0x100000000):
        try:
            decode_word(invalid)
        except ValueError:
            pass
        else:
            raise AssertionError(
                f"Emulator accepted out-of-range word: {invalid}"
            )

    for invalid in (True, 1.0, "0"):
        try:
            decode_word(invalid)
        except TypeError:
            pass
        else:
            raise AssertionError(
                f"Emulator accepted non-integer word: {invalid!r}"
            )

    print("[OK] Strict unsigned 32-bit input validation.")


def verify_scalar_constraints():
    assert_illegal(
        make_word(0x0, 0x00, dst=1),
        "SC_NOP with nonzero dst",
    )

    assert_illegal(
        make_word(0x0, 0x01, flags=1),
        "SC_ADD with nonzero flags",
    )

    assert_illegal(
        make_word(0x0, 0x03, dst=1),
        "SC_BRANCH with nonzero scope",
    )

    print("[OK] Scalar structural constraints.")


def verify_dtype_and_modifier_constraints():
    valid_flags = (
        0b000,
        0b001,
        0b010,
        0b1010,
        0b011,
        0b100,
    )

    for flags in valid_flags:
        word = make_word(
            0x1,
            0x12,
            dst=1,
            src0=2,
            src1=3,
            flags=flags,
        )
        assert not decode_word(word).illegal

    assert_illegal(
        make_word(0x1, 0x12, flags=0b101),
        "V_ADD with reserved DType",
    )

    assert_illegal(
        make_word(0x1, 0x12, flags=0b10001),
        "V_ADD with unsupported modifier",
    )

    assert_illegal(
        make_word(0x1, 0x12, flags=0b01001),
        "V_ADD with FP8 subtype on non-FP8 dtype",
    )

    assert_illegal(
        make_word(0x1, 0x15, src1=1, flags=0b001),
        "V_REDUCE with nonzero src1",
    )

    print("[OK] DType, modifiers and V_REDUCE constraints.")


def verify_tensor_activation_constraints():
    for activation in (0b000, 0b001, 0b010):
        for subtype in (0, 1):
            flags = 0b010 | (subtype << 3) | (activation << 4)
            word = make_word(
                0x2,
                0x24,
                dst=1,
                src0=2,
                src1=0,
                flags=flags,
            )
            assert not decode_word(word).illegal

    assert_illegal(
        make_word(0x2, 0x24, src1=1, flags=0b011),
        "T_ACT with nonzero src1",
    )

    assert_illegal(
        make_word(0x2, 0x24, flags=0b011 | (0b011 << 4)),
        "T_ACT with reserved activation",
    )

    assert_illegal(
        make_word(0x2, 0x24, flags=0b011 | (1 << 3)),
        "T_ACT with FP8 subtype on FP16",
    )

    print("[OK] T_ACT activation and operand constraints.")


def verify_dma_constraints():
    assert not decode_word(
        make_word(0x3, 0x32, dst=1)
    ).illegal

    assert_illegal(
        make_word(0x3, 0x32, dst=1, src0=1),
        "DMA_WAIT with nonzero base",
    )

    assert_illegal(
        make_word(0x3, 0x32, dst=1, imm=1),
        "DMA_WAIT with nonzero immediate",
    )

    print("[OK] DMA_WAIT structural constraints.")


def verify_sync_constraints():
    assert not decode_word(
        make_word(0x4, 0x38)
    ).illegal

    assert not decode_word(
        make_word(0x4, 0x3A)
    ).illegal

    assert_illegal(
        make_word(0x4, 0x38, dst=1),
        "SYNC with nonzero scope",
    )

    assert_illegal(
        make_word(0x4, 0x3A, src0=1),
        "SYNC_DMA with nonzero condition",
    )

    print("[OK] SYNC and SYNC_DMA reserved fields.")


def verify_barrier_topology():
    config = {
        0: (0, 1, 2, 3),
        31: (28, 29, 30, 31),
    }

    valid_0 = make_word(0x4, 0x39, dst=0)
    valid_31 = make_word(0x4, 0x39, dst=31)

    assert not decode_word(
        valid_0,
        tile_group_config=config,
    ).illegal

    assert not decode_word(
        valid_31,
        tile_group_config=config,
    ).illegal

    assert_illegal(
        valid_0,
        "BARRIER without topology",
    )

    assert_illegal(
        make_word(0x4, 0x39, dst=1),
        "BARRIER with unconfigured group",
        config,
    )

    assert_illegal(
        valid_0,
        "BARRIER with empty group",
        {0: ()},
    )

    assert_illegal(
        valid_0,
        "BARRIER with duplicate members",
        {0: (0, 0)},
    )

    assert_illegal(
        valid_0,
        "BARRIER with invalid group ID",
        {32: (0,)},
    )

    assert_illegal(
        make_word(0x4, 0x39, dst=0, src0=1),
        "BARRIER with nonzero condition",
        config,
    )

    assert_illegal(
        make_word(0x4, 0x39, dst=0, imm=1),
        "BARRIER with nonzero immediate",
        config,
    )

    print("[OK] BARRIER topology and structural constraints.")


def main():
    verify_strict_word_range()
    verify_scalar_constraints()
    verify_dtype_and_modifier_constraints()
    verify_tensor_activation_constraints()
    verify_dma_constraints()
    verify_sync_constraints()
    verify_barrier_topology()

    print(
        "\n[PASS] Independent emulator structural "
        "conformance tests completed."
    )


if __name__ == "__main__":
    main()
