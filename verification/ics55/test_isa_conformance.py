import pathlib
import sys

# Asegura que Python encuentre compiler/ y emulator/ desde la raiz del repo
ROOT = pathlib.Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT))

from compiler.isa_n200 import ISA, DType, encode_m, encode_r
from emulator.core.isa import LATENCY_TABLE, Opcode, decode_word

OUT_DIR = ROOT / "verification" / "ics55" / "build"
OUT_DIR.mkdir(parents=True, exist_ok=True)


def generate_and_verify_program() -> None:
    # Programa MVP: Carga -> Multiplicacion Matricial 8x8 -> Sync -> Descarga
    program = [
        encode_m(ISA.DMA_LOAD,  reg=1, base=0, imm=0x040),
        encode_m(ISA.T_LOAD,    reg=2, base=1, imm=0x000),
        encode_r(ISA.T_MATMUL,  dst=3, src0=2, src1=4, flags=DType.INT16),
        encode_r(ISA.SYNC,      dst=0, src0=0, src1=0, flags=0),
        encode_m(ISA.T_STORE,   reg=3, base=1, imm=0x100),
        encode_m(ISA.DMA_STORE, reg=1, base=0, imm=0x200),
    ]

    hex_lines = []
    expected_lines = []
    total_cycles = 0

    print("=== VERIFICACION COMPILER <-> EMULATOR ===")
    for idx, word in enumerate(program):
        decoded = decode_word(word)
        assert not decoded.illegal, f"Instruccion ilegal detectada en indice {idx}: {word:#010x}"

        cycles = LATENCY_TABLE[Opcode(decoded.opcode)]
        total_cycles += cycles

        # Formato hexadecimal de 32 bits para $readmemh en SystemVerilog
        hex_lines.append(f"{word:08x}")
        # Formato esperado para que el testbench de Icarus compare bit a bit
        expected_lines.append(
            f"{decoded.domain:01x}_{decoded.opcode:02x}_{decoded.dst:02x}_{decoded.src0:02x}_{decoded.src1:02x}_{decoded.imm:03x}"
        )
        print(
            f"[{idx}] {decoded.opcode.name:<10} | Word: 0x{word:08X} | "
            f"Dom:{decoded.domain} Dst:{decoded.dst} Src0:{decoded.src0} Src1:{decoded.src1} Imm:0x{decoded.imm:03X}"
        )

    (OUT_DIR / "vectors.hex").write_text("\n".join(hex_lines) + "\n")
    (OUT_DIR / "expected.txt").write_text("\n".join(expected_lines) + "\n")

    # Calculo de tiempo estimado a 75 MHz (13,333.33 ps por ciclo)
    est_ps = int(round(total_cycles * (1_000_000 / 75)))
    print(f"\n[OK] {len(program)} instrucciones verificadas.")
    print(f"[INFO] Latencia estimada en emulador @ 75MHz: {total_cycles} ciclos (~{est_ps:,} ps)")


if __name__ == "__main__":
    generate_and_verify_program()
  
