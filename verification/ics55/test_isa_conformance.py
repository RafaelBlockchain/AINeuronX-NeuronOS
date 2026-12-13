import pathlib
import sys

# Asegura que Python encuentre compiler/ y emulator/ desde la raiz del repo.
ROOT = pathlib.Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT))

from compiler.isa_n200 import (
    ISA,
    DType,
    encode,
    encode_m,
    encode_r,
    encode_s,
)
from compiler.isa_n200_validation import (
    is_legal_instruction,
    validate_instruction,
)
from emulator.core.isa import LATENCY_TABLE, Opcode, decode_word


OUT_DIR = ROOT / "verification" / "ics55" / "build"
OUT_DIR.mkdir(parents=True, exist_ok=True)


def make_raw_instruction(domain: int, opcode: int) -> int:
    """Construye una cabecera para pruebas negativas del decodificador."""
    return ((domain & 0xF) << 28) | ((opcode & 0x3F) << 22)


def expect_rejected(word: int, description: str) -> None:
    """Exige que el validador rechace una instrucción estructuralmente ilegal."""
    try:
        validate_instruction(word)
    except (ValueError, TypeError):
        pass
    else:
        raise AssertionError(
            f"El validador aceptó una instrucción ilegal: {description} "
            f"(0x{word:08X})"
        )

    assert not is_legal_instruction(word), (
        f"is_legal_instruction aceptó una instrucción ilegal: {description}"
    )


def verify_all_allocated_opcodes() -> None:
    """Comprueba que todos los opcodes asignados se codifican y decodifican."""
    checked = 0

    for isa_opcode in ISA:
        word = encode(isa_opcode)

        # El validador del compilador debe aceptar la instrucción completa.
        assert validate_instruction(word) == word, (
            f"El validador rechazó {isa_opcode.name}: {word:#010x}"
        )

        # El emulador debe reconocer el dominio y opcode correspondientes.
        decoded = decode_word(word)

        assert not decoded.illegal, (
            f"El emulador rechazó {isa_opcode.name}: {word:#010x}"
        )

        assert decoded.opcode == Opcode(int(isa_opcode)), (
            f"Opcode incorrecto para {isa_opcode.name}"
        )

        checked += 1

    print(f"[OK] {checked} opcodes asignados verificados.")


def verify_illegal_headers() -> None:
    """Comprueba pares dominio/opcode inválidos y rangos reservados."""
    invalid_headers = [
        # Opcodes de DMA no pertenecen al dominio de sincronización.
        (0x4, 0x30),
        (0x4, 0x31),
        (0x4, 0x32),
        (0x4, 0x33),
        (0x4, 0x34),

        # 0x3B y 0x3C no están asignados en ningún dominio.
        (0x4, 0x3B),
        (0x4, 0x3C),

        # Opcode vector dentro del dominio escalar.
        (0x0, 0x10),

        # Opcode tensor dentro del dominio DMA.
        (0x3, 0x20),

        # Opcode reservado dentro de un dominio válido.
        (0x1, 0x16),
        (0x2, 0x25),
        (0x3, 0x35),
        (0x4, 0x3B),

        # Dominios reservados.
        (0x5, 0x00),
        (0xE, 0x38),
        (0xF, 0x00),
    ]

    checked = 0

    for domain, opcode in invalid_headers:
        word = make_raw_instruction(domain, opcode)
        decoded = decode_word(word)

        assert decoded.illegal, (
            "El emulador aceptó una cabecera inválida: "
            f"domain=0x{domain:X}, opcode=0x{opcode:02X}"
        )

        expect_rejected(
            word,
            f"domain=0x{domain:X}, opcode=0x{opcode:02X}",
        )

        checked += 1

    print(f"[OK] {checked} cabeceras inválidas rechazadas.")


def verify_dma_wait_constraints() -> None:
    """Comprueba las restricciones completas de codificación de DMA_WAIT."""

    valid_word = encode_m(
        ISA.DMA_WAIT,
        reg=1,
        base=0,
        imm=0,
    )
    assert validate_instruction(valid_word) == valid_word

    invalid_base = encode_m(
        ISA.DMA_WAIT,
        reg=1,
        base=1,
        imm=0,
    )
    expect_rejected(invalid_base, "DMA_WAIT con base distinto de cero")

    invalid_imm = encode_m(
        ISA.DMA_WAIT,
        reg=1,
        base=0,
        imm=1,
    )
    expect_rejected(invalid_imm, "DMA_WAIT con imm distinto de cero")

    print("[OK] DMA_WAIT: base=0 e imm=0 obligatorios.")


def verify_t_act_constraints() -> None:
    """Comprueba DType, FP8 subtype y activaciones de T_ACT."""

    valid_dtypes = (
        DType.INT8,
        DType.INT16,
        DType.FP8,
        DType.FP16,
        DType.FP32,
    )

    valid_activations = (
        0b000,  # Identity
        0b001,  # ReLU
        0b010,  # ReLU6
    )

    checked = 0

    for dtype in valid_dtypes:
        fp8_subtypes = (0, 1) if dtype == DType.FP8 else (0,)

        for fp8_subtype in fp8_subtypes:
            for activation in valid_activations:
                flags = (
                    int(dtype)
                    | (fp8_subtype << 3)
                    | (activation << 4)
                )

                word = encode_r(
                    ISA.T_ACT,
                    dst=1,
                    src0=2,
                    src1=0,
                    flags=flags,
                )

                assert validate_instruction(word) == word, (
                    "T_ACT rechazó una combinación válida: "
                    f"dtype={dtype.name}, subtype={fp8_subtype}, "
                    f"activation={activation:03b}"
                )

                checked += 1

    # src1 debe ser cero.
    invalid_src1 = encode_r(
        ISA.T_ACT,
        dst=1,
        src0=2,
        src1=1,
        flags=int(DType.FP16),
    )
    expect_rejected(invalid_src1, "T_ACT con src1 distinto de cero")

    # Activaciones 011 y 111 están reservadas.
    for activation in (0b011, 0b111):
        flags = int(DType.FP16) | (activation << 4)
        word = encode_r(
            ISA.T_ACT,
            dst=1,
            src0=2,
            src1=0,
            flags=flags,
        )
        expect_rejected(
            word,
            f"T_ACT con activación reservada {activation:03b}",
        )

    # DType 101 está reservado.
    invalid_dtype = encode_r(
        ISA.T_ACT,
        dst=1,
        src0=2,
        src1=0,
        flags=0b101,
    )
    expect_rejected(invalid_dtype, "T_ACT con DType reservado")

    # El bit 3 solo puede seleccionar subtipo cuando DType es FP8.
    invalid_subtype = encode_r(
        ISA.T_ACT,
        dst=1,
        src0=2,
        src1=0,
        flags=int(DType.FP16) | (1 << 3),
    )
    expect_rejected(
        invalid_subtype,
        "T_ACT con subtipo FP8 sobre FP16",
    )

    print(
        f"[OK] T_ACT: {checked} combinaciones válidas; "
        "activaciones, DType y src1 ilegales rechazados."
    )


def verify_dtype_and_modifier_constraints() -> None:
    """Comprueba DType y modificadores de instrucciones vectoriales y tensoriales."""

    valid_dtype_flags = (
        int(DType.INT8),
        int(DType.INT16),
        int(DType.FP8),
        int(DType.FP8) | (1 << 3),
        int(DType.FP16),
        int(DType.FP32),
    )

    dtype_opcodes = (
        ISA.V_ADD,
        ISA.V_MUL,
        ISA.V_MAC,
        ISA.T_MATMUL,
        ISA.T_CONV,
    )

    checked = 0

    for opcode in dtype_opcodes:
        for flags in valid_dtype_flags:
            word = encode_r(
                opcode,
                dst=1,
                src0=2,
                src1=3,
                flags=flags,
            )
            assert validate_instruction(word) == word, (
                f"{opcode.name} rechazó DType válido flags=0x{flags:02X}"
            )
            checked += 1

    # DType 101 está reservado.
    for opcode in dtype_opcodes:
        word = encode_r(
            opcode,
            dst=1,
            src0=2,
            src1=3,
            flags=0b101,
        )
        expect_rejected(word, f"{opcode.name} con DType reservado")

    # flags[6:4] deben ser cero para estas instrucciones.
    for opcode in dtype_opcodes:
        word = encode_r(
            opcode,
            dst=1,
            src0=2,
            src1=3,
            flags=int(DType.INT16) | (1 << 4),
        )
        expect_rejected(
            word,
            f"{opcode.name} con modificador no asignado",
        )

    # FP8 subtype bit 3 no es válido para DTypes no FP8.
    for opcode in dtype_opcodes:
        word = encode_r(
            opcode,
            dst=1,
            src0=2,
            src1=3,
            flags=int(DType.INT16) | (1 << 3),
        )
        expect_rejected(
            word,
            f"{opcode.name} con subtipo FP8 sobre INT16",
        )

    print(
        f"[OK] {checked} combinaciones DType válidas; "
        "DType reservados y modificadores ilegales rechazados."
    )


def verify_vector_reduce_constraints() -> None:
    """Comprueba que V_REDUCE exige src1=0."""

    valid_word = encode_r(
        ISA.V_REDUCE,
        dst=1,
        src0=2,
        src1=0,
        flags=int(DType.INT16),
    )
    assert validate_instruction(valid_word) == valid_word

    invalid_word = encode_r(
        ISA.V_REDUCE,
        dst=1,
        src0=2,
        src1=3,
        flags=int(DType.INT16),
    )
    expect_rejected(invalid_word, "V_REDUCE con src1 distinto de cero")

    print("[OK] V_REDUCE: src1=0 obligatorio.")


def verify_structural_constraints() -> None:
    """Ejecuta las pruebas adicionales de restricciones estructurales."""
    verify_dma_wait_constraints()
    verify_t_act_constraints()
    verify_dtype_and_modifier_constraints()
    verify_vector_reduce_constraints()


def generate_and_verify_program() -> None:
    """
    Programa de integración:
    DMA_LOAD -> T_LOAD -> T_MATMUL -> SYNC -> T_STORE -> DMA_STORE.
    """
    program = [
        encode_m(ISA.DMA_LOAD, reg=1, base=0, imm=0x040),
        encode_m(ISA.T_LOAD, reg=2, base=1, imm=0x000),
        encode_r(
            ISA.T_MATMUL,
            dst=3,
            src0=2,
            src1=4,
            flags=DType.INT16,
        ),
        encode_s(ISA.SYNC, scope=0, cond=0, imm=0),
        encode_m(ISA.T_STORE, reg=3, base=1, imm=0x100),
        encode_m(ISA.DMA_STORE, reg=1, base=0, imm=0x200),
    ]

    hex_lines = []
    expected_lines = []
    total_cycles = 0

    print("=== VERIFICACION COMPILER <-> EMULATOR ===")

    for idx, word in enumerate(program):
        # Verificación estructural completa del compilador.
        validate_instruction(word)

        # Verificación de cabecera y dominio/opcode del emulador.
        decoded = decode_word(word)

        assert not decoded.illegal, (
            f"Instruccion ilegal en indice {idx}: {word:#010x}"
        )

        cycles = LATENCY_TABLE[Opcode(decoded.opcode)]
        total_cycles += cycles

        # Formato hexadecimal de 32 bits para $readmemh.
        hex_lines.append(f"{word:08x}")

        # Formato esperado para comparación del testbench SystemVerilog.
        expected_lines.append(
            f"{decoded.domain:01x}_"
            f"{decoded.opcode:02x}_"
            f"{decoded.dst:02x}_"
            f"{decoded.src0:02x}_"
            f"{decoded.src1:02x}_"
            f"{decoded.imm:03x}"
        )

        print(
            f"[{idx}] {decoded.opcode.name:<10} | "
            f"Word: 0x{word:08X} | "
            f"Dom:{decoded.domain} "
            f"Dst:{decoded.dst} "
            f"Src0:{decoded.src0} "
            f"Src1:{decoded.src1} "
            f"Imm:0x{decoded.imm:03X}"
        )

    (OUT_DIR / "vectors.hex").write_text(
        "\n".join(hex_lines) + "\n",
        encoding="utf-8",
    )

    (OUT_DIR / "expected.txt").write_text(
        "\n".join(expected_lines) + "\n",
        encoding="utf-8",
    )

    # Estimación del modelo del emulador a 75 MHz.
    est_ps = int(round(total_cycles * (1_000_000 / 75)))

    print(f"\n[OK] {len(program)} instrucciones de integración verificadas.")
    print(
        "[INFO] Latencia estimada del emulador @ 75 MHz: "
        f"{total_cycles} ciclos (~{est_ps:,} ps)"
    )


def main() -> None:
    print("=== AINEURONX N200 ISA v2.0.0 ===")

    verify_all_allocated_opcodes()
    verify_illegal_headers()
    verify_structural_constraints()
    generate_and_verify_program()

    print("\n[PASS] Verificaciones de conformidad completadas.")


if __name__ == "__main__":
    main()
