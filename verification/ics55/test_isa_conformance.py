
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
from compiler.isa_n200_validation import validate_instruction
from emulator.core.isa import LATENCY_TABLE, Opcode, decode_word


OUT_DIR = ROOT / "verification" / "ics55" / "build"
OUT_DIR.mkdir(parents=True, exist_ok=True)


def make_raw_instruction(domain: int, opcode: int) -> int:
    """Construye una cabecera para pruebas negativas del decodificador."""
    return ((domain & 0xF) << 28) | ((opcode & 0x3F) << 22)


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

        checked += 1

    print(f"[OK] {checked} cabeceras inválidas rechazadas.")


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
    generate_and_verify_program()

    print("\n[PASS] Verificaciones de conformidad completadas.")


if __name__ == "__main__":
    main()
    
