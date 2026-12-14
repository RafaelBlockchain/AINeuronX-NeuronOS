
"""AINeuronX N200 ISA v2.0.0
Compiler code-generation conformance tests.
"""

import pathlib
import sys
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[2]
COMPILER_DIR = ROOT / "compiler"

sys.path.insert(0, str(ROOT))
sys.path.insert(0, str(COMPILER_DIR))

from compiler.isa_n200 import ISA
from compiler.ir_v2 import IROp
from compiler.codegen import CompileError, emit, emit_program


class TestCompilerCodegen(unittest.TestCase):

    def test_all_allocated_opcodes_are_emitted(self):
        cases = [
            (ISA.SC_NOP, (), "SC_NOP"),
            (ISA.SC_ADD, (1, 2, 3), "SC_ADD 1, 2, 3"),
            (ISA.SC_SUB, (1, 2, 3), "SC_SUB 1, 2, 3"),
            (ISA.SC_BRANCH, (2, -4), "SC_BRANCH 2, -4"),

            (ISA.V_LOAD, (1, 2, 16), "V_LOAD 1, 2, 16"),
            (ISA.V_STORE, (1, 2, 16), "V_STORE 1, 2, 16"),
            (ISA.V_ADD, (1, 2, 3, 3), "V_ADD 1, 2, 3, 3"),
            (ISA.V_MUL, (1, 2, 3, 3), "V_MUL 1, 2, 3, 3"),
            (ISA.V_MAC, (1, 2, 3, 3), "V_MAC 1, 2, 3, 3"),
            (ISA.V_REDUCE, (1, 2, 3), "V_REDUCE 1, 2, 3"),

            (ISA.T_LOAD, (1, 2, 16), "T_LOAD 1, 2, 16"),
            (ISA.T_STORE, (1, 2, 16), "T_STORE 1, 2, 16"),
            (ISA.T_MATMUL, (1, 2, 3, 3), "T_MATMUL 1, 2, 3, 3"),
            (ISA.T_CONV, (1, 2, 3, 3), "T_CONV 1, 2, 3, 3"),
            (ISA.T_ACT, (1, 2, 3), "T_ACT 1, 2, 3"),

            (ISA.DMA_LOAD, (1, 2, 16), "DMA_LOAD 1, 2, 16"),
            (ISA.DMA_STORE, (1, 2, 16), "DMA_STORE 1, 2, 16"),
            (ISA.DMA_WAIT, (1,), "DMA_WAIT 1, 0, 0"),
            (ISA.DMA_SEND, (1, 2, 16), "DMA_SEND 1, 2, 16"),
            (ISA.DMA_RECV, (1, 2, 16), "DMA_RECV 1, 2, 16"),

            (ISA.SYNC, (), "SYNC"),
            (ISA.BARRIER, (3,), "BARRIER 3"),
            (ISA.SYNC_DMA, (), "SYNC_DMA"),
        ]

        self.assertEqual(len(cases), len(ISA))

        for opcode, args, expected in cases:
            with self.subTest(opcode=opcode.name):
                self.assertEqual(
                    emit(IROp(opcode, args)),
                    expected,
                )

    def test_program_emission(self):
        program = [
            IROp(ISA.SC_NOP, ()),
            IROp(ISA.SC_ADD, (1, 2, 3)),
            IROp(ISA.SYNC, ()),
        ]

        self.assertEqual(
            emit_program(program),
            "SC_NOP\nSC_ADD 1, 2, 3\nSYNC",
        )

    def test_empty_program(self):
        self.assertEqual(emit_program([]), "")
        self.assertEqual(emit_program(()), "")

    def test_tuple_program(self):
        program = (
            IROp(ISA.SC_NOP, ()),
            IROp(ISA.SYNC_DMA, ()),
        )

        self.assertEqual(
            emit_program(program),
            "SC_NOP\nSYNC_DMA",
        )

    def test_invalid_program_container(self):
        with self.assertRaises(CompileError):
            emit_program("SC_NOP")

        with self.assertRaises(CompileError):
            emit_program(None)

    def test_invalid_operation_object(self):
        with self.assertRaises(CompileError):
            emit(object())

    def test_invalid_opcode(self):
        with self.assertRaises(CompileError):
            emit(IROp(999, ()))

        with self.assertRaises(CompileError):
            emit(IROp(True, ()))

    def test_invalid_operand_container(self):
        with self.assertRaises(CompileError):
            emit(IROp(ISA.SC_NOP, 0))

        with self.assertRaises(CompileError):
            emit(IROp(ISA.SC_NOP, None))

    def test_operand_count_validation(self):
        invalid_cases = [
            (ISA.SC_NOP, (0,)),
            (ISA.SC_ADD, (1, 2)),
            (ISA.SC_SUB, (1, 2, 3, 4)),
            (ISA.SC_BRANCH, (1,)),
            (ISA.V_ADD, (1, 2, 3)),
            (ISA.V_REDUCE, (1, 2, 3, 4)),
            (ISA.T_ACT, (1, 2, 3, 4)),
            (ISA.DMA_WAIT, (1, 2)),
            (ISA.SYNC, (0,)),
            (ISA.BARRIER, ()),
            (ISA.SYNC_DMA, (0,)),
        ]

        for opcode, args in invalid_cases:
            with self.subTest(opcode=opcode.name, args=args):
                with self.assertRaises(CompileError):
                    emit(IROp(opcode, args))

    def test_register_boundaries(self):
        self.assertEqual(
            emit(IROp(ISA.SC_ADD, (0, 0, 0))),
            "SC_ADD 0, 0, 0",
        )

        self.assertEqual(
            emit(IROp(ISA.SC_ADD, (31, 31, 31))),
            "SC_ADD 31, 31, 31",
        )

        invalid_cases = [
            (ISA.SC_ADD, (32, 0, 0)),
            (ISA.SC_ADD, (-1, 0, 0)),
            (ISA.V_ADD, (0, 32, 0, 0)),
            (ISA.T_MATMUL, (0, 0, 32, 0)),
            (ISA.DMA_WAIT, (32,)),
        ]

        for opcode, args in invalid_cases:
            with self.subTest(opcode=opcode.name, args=args):
                with self.assertRaises(CompileError):
                    emit(IROp(opcode, args))

    def test_boolean_operands_are_rejected(self):
        invalid_cases = [
            (ISA.SC_ADD, (True, 0, 0)),
            (ISA.SC_BRANCH, (0, False)),
            (ISA.V_ADD, (0, 0, 0, True)),
            (ISA.DMA_WAIT, (False,)),
        ]

        for opcode, args in invalid_cases:
            with self.subTest(opcode=opcode.name):
                with self.assertRaises(CompileError):
                    emit(IROp(opcode, args))

    def test_flags_boundaries(self):
        self.assertEqual(
            emit(IROp(ISA.V_ADD, (0, 1, 2, 0))),
            "V_ADD 0, 1, 2, 0",
        )

        self.assertEqual(
            emit(IROp(ISA.V_ADD, (0, 1, 2, 127))),
            "V_ADD 0, 1, 2, 127",
        )

        for flags in (-1, 128):
            with self.subTest(flags=flags):
                with self.assertRaises(CompileError):
                    emit(IROp(ISA.V_ADD, (0, 1, 2, flags)))

    def test_format_m_immediate_boundaries(self):
        self.assertEqual(
            emit(IROp(ISA.V_LOAD, (0, 0, 0))),
            "V_LOAD 0, 0, 0",
        )

        self.assertEqual(
            emit(IROp(ISA.DMA_LOAD, (31, 31, 4095))),
            "DMA_LOAD 31, 31, 4095",
        )

        for imm in (-1, 4096):
            with self.subTest(imm=imm):
                with self.assertRaises(CompileError):
                    emit(IROp(ISA.T_LOAD, (0, 0, imm)))

    def test_branch_signed_immediate_boundaries(self):
        self.assertEqual(
            emit(IROp(ISA.SC_BRANCH, (0, -2048))),
            "SC_BRANCH 0, -2048",
        )

        self.assertEqual(
            emit(IROp(ISA.SC_BRANCH, (31, 2047))),
            "SC_BRANCH 31, 2047",
        )

        for imm in (-2049, 2048):
            with self.subTest(imm=imm):
                with self.assertRaises(CompileError):
                    emit(IROp(ISA.SC_BRANCH, (0, imm)))

    def test_barrier_scope_boundaries(self):
        self.assertEqual(
            emit(IROp(ISA.BARRIER, (0,))),
            "BARRIER 0",
        )

        self.assertEqual(
            emit(IROp(ISA.BARRIER, (31,))),
            "BARRIER 31",
        )

        for scope in (-1, 32):
            with self.subTest(scope=scope):
                with self.assertRaises(CompileError):
                    emit(IROp(ISA.BARRIER, (scope,)))

    def test_dma_wait_canonical_operands(self):
        self.assertEqual(
            emit(IROp(ISA.DMA_WAIT, (7,))),
            "DMA_WAIT 7, 0, 0",
        )

    def test_codegen_does_not_accept_unknown_opcode(self):
        class FakeOpcode:
            name = "SC_FAKE"

        with self.assertRaises(CompileError):
            emit(IROp(FakeOpcode(), ()))


if __name__ == "__main__":
    unittest.main(verbosity=2)
      
