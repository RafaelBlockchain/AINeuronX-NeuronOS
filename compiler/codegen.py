
"""AINeuronX N200 ISA v2.0.0
Canonical textual assembly generation.
"""

try:
    from .isa_n200 import ISA
except ImportError:
    from isa_n200 import ISA


class CompileError(Exception):
    """Raised when an IR operation cannot be emitted."""
    pass


def _require_integer(name, value, minimum, maximum):
    if isinstance(value, bool) or not isinstance(value, int):
        raise CompileError(f"{name} must be an integer.")

    if value < minimum or value > maximum:
        raise CompileError(
            f"{name} must be in range {minimum}..{maximum}; "
            f"received {value}."
        )

    return value


def _require_register(name, value):
    return _require_integer(name, value, 0, 31)


def _require_flags(value):
    return _require_integer("flags", value, 0, 127)


def _get_operation(op):
    if not hasattr(op, "opcode") or not hasattr(op, "args"):
        raise CompileError("IR operation must provide opcode and args.")

    if isinstance(op.opcode, bool) or not isinstance(op.opcode, ISA):
        raise CompileError("IR operation contains an invalid N200 opcode.")

    if not isinstance(op.args, (tuple, list)):
        raise CompileError("IR operands must be provided as a tuple or list.")

    return op.opcode, tuple(op.args)


def _require_operand_count(opcode, args, expected):
    if len(args) != expected:
        raise CompileError(
            f"{opcode.name} expects {expected} operand(s); "
            f"received {len(args)}."
        )


def emit(op):
    """Emit one IR operation using canonical N200 assembly syntax."""

    opcode, args = _get_operation(op)

    if opcode == ISA.SC_NOP:
        _require_operand_count(opcode, args, 0)
        return "SC_NOP"

    if opcode in (ISA.SC_ADD, ISA.SC_SUB):
        _require_operand_count(opcode, args, 3)
        dst, src0, src1 = args

        dst = _require_register("dst", dst)
        src0 = _require_register("src0", src0)
        src1 = _require_register("src1", src1)

        return f"{opcode.name} {dst}, {src0}, {src1}"

    if opcode == ISA.SC_BRANCH:
        _require_operand_count(opcode, args, 2)
        cond, imm = args

        cond = _require_register("cond", cond)
        imm = _require_integer("imm", imm, -2048, 2047)

        return f"SC_BRANCH {cond}, {imm}"

    if opcode in (ISA.V_LOAD, ISA.V_STORE):
        _require_operand_count(opcode, args, 3)
        reg, base, imm = args

        reg = _require_register("register", reg)
        base = _require_register("base", base)
        imm = _require_integer("imm", imm, 0, 4095)

        return f"{opcode.name} {reg}, {base}, {imm}"

    if opcode in (ISA.V_ADD, ISA.V_MUL, ISA.V_MAC):
        _require_operand_count(opcode, args, 4)
        dst, src0, src1, flags = args

        dst = _require_register("dst", dst)
        src0 = _require_register("src0", src0)
        src1 = _require_register("src1", src1)
        flags = _require_flags(flags)

        return f"{opcode.name} {dst}, {src0}, {src1}, {flags}"

    if opcode == ISA.V_REDUCE:
        _require_operand_count(opcode, args, 3)
        dst, src0, flags = args

        dst = _require_register("dst", dst)
        src0 = _require_register("src0", src0)
        flags = _require_flags(flags)

        return f"V_REDUCE {dst}, {src0}, {flags}"

    if opcode in (ISA.T_LOAD, ISA.T_STORE):
        _require_operand_count(opcode, args, 3)
        reg, base, imm = args

        reg = _require_register("register", reg)
        base = _require_register("base", base)
        imm = _require_integer("imm", imm, 0, 4095)

        return f"{opcode.name} {reg}, {base}, {imm}"

    if opcode in (ISA.T_MATMUL, ISA.T_CONV):
        _require_operand_count(opcode, args, 4)
        dst, src0, src1, flags = args

        dst = _require_register("dst", dst)
        src0 = _require_register("src0", src0)
        src1 = _require_register("src1", src1)
        flags = _require_flags(flags)

        return f"{opcode.name} {dst}, {src0}, {src1}, {flags}"

    if opcode == ISA.T_ACT:
        _require_operand_count(opcode, args, 3)
        dst, src0, flags = args

        dst = _require_register("dst", dst)
        src0 = _require_register("src0", src0)
        flags = _require_flags(flags)

        return f"T_ACT {dst}, {src0}, {flags}"

    if opcode in (
        ISA.DMA_LOAD,
        ISA.DMA_STORE,
        ISA.DMA_SEND,
        ISA.DMA_RECV,
    ):
        _require_operand_count(opcode, args, 3)
        reg, base, imm = args

        reg = _require_register("reg", reg)
        base = _require_register("base", base)
        imm = _require_integer("imm", imm, 0, 4095)

        return f"{opcode.name} {reg}, {base}, {imm}"

    if opcode == ISA.DMA_WAIT:
        _require_operand_count(opcode, args, 1)
        reg = _require_register("reg", args[0])

        return f"DMA_WAIT {reg}, 0, 0"

    if opcode == ISA.SYNC:
        _require_operand_count(opcode, args, 0)
        return "SYNC"

    if opcode == ISA.BARRIER:
        _require_operand_count(opcode, args, 1)
        scope = _require_register("scope", args[0])

        return f"BARRIER {scope}"

    if opcode == ISA.SYNC_DMA:
        _require_operand_count(opcode, args, 0)
        return "SYNC_DMA"

    raise CompileError(f"Unsupported N200 opcode: {opcode!r}")


def emit_program(ir_ops):
    """Emit a sequence of IR operations as assembly lines."""

    if not isinstance(ir_ops, (tuple, list)):
        raise CompileError("IR program must be a tuple or list.")

    return "\n".join(emit(op) for op in ir_ops)


__all__ = [
    "CompileError",
    "emit",
    "emit_program",
]
