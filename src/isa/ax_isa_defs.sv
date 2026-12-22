
 
`ifndef AX_ISA_DEFS_SV
`define AX_ISA_DEFS_SV

package ax_isa_pkg;

  // ============================================================
  // AINeuronX N200 — HISTORICAL ISA v2.0.0 PACKAGE
  //
  // Historical specification reference:
  // Docs/architecture/N200_ISA_SPEC.md
  //
  // This package defines the instruction encodings and
  // structural legality rules of the historical N200 ISA
  // v2.0.0 implementation baseline.
  //
  // The historical specification is NOT the current normative
  // authority for the N200 architectural redesign.
  //
  // N200 ISA v3.0.0 will establish the new instruction contract
  // after formal review and approval under document governance.
  //
  // Historical instruction width: 32 bits
  // Historical vector architecture: 32 x 512-bit registers
  //
  // This package is preserved as historical RTL evidence.
  // Its constants and legality rules must not be treated as
  // approved ISA v3.0.0 definitions.
  // ============================================================

  // ------------------------------------------------------------
  // Instruction layout
  // ------------------------------------------------------------

  localparam int INST_WIDTH = 32;

  localparam int DOMAIN_MSB = 31;
  localparam int DOMAIN_LSB = 28;
  localparam int OPCODE_MSB = 27;
  localparam int OPCODE_LSB = 22;

  localparam int DST_MSB  = 21;
  localparam int DST_LSB  = 17;
  localparam int SRC0_MSB = 16;
  localparam int SRC0_LSB = 12;
  localparam int SRC1_MSB = 11;
  localparam int SRC1_LSB = 7;

  localparam int FLAGS_MSB = 6;
  localparam int FLAGS_LSB = 0;

  localparam int IMM_MSB = 11;
  localparam int IMM_LSB = 0;

  localparam int DOMAIN_WIDTH = 4;
  localparam int OPCODE_WIDTH = 6;
  localparam int REGISTER_INDEX_WIDTH = 5;
  localparam int FLAGS_WIDTH = 7;
  localparam int IMM_WIDTH = 12;

  localparam int OPCODE_FAMILY_MSB = 27;
  localparam int OPCODE_FAMILY_LSB = 26;

  // ------------------------------------------------------------
  // Instruction formats
  // ------------------------------------------------------------

  typedef enum logic [1:0] {
    FORMAT_R       = 2'b00,
    FORMAT_M       = 2'b01,
    FORMAT_S       = 2'b10,
    FORMAT_INVALID = 2'b11
  } ax_instruction_format_e;

  // ------------------------------------------------------------
  // Architectural domains [31:28]
  // ------------------------------------------------------------

  typedef enum logic [3:0] {
    DOM_SCALAR = 4'h0,
    DOM_VECTOR = 4'h1,
    DOM_TENSOR = 4'h2,
    DOM_DMA    = 4'h3,
    DOM_SYNC   = 4'h4,
    DOM_RSVD   = 4'hF
  } ax_domain_e;

  localparam logic [3:0] DOMAIN_RESERVED_MIN = 4'h5;
  localparam logic [3:0] DOMAIN_RESERVED_MAX = 4'hE;

  // ------------------------------------------------------------
  // Numeric data types: FLAGS[2:0]
  // ------------------------------------------------------------

  typedef enum logic [2:0] {
    DTYPE_INT8  = 3'b000,
    DTYPE_INT16 = 3'b001,
    DTYPE_FP8   = 3'b010,
    DTYPE_FP16  = 3'b011,
    DTYPE_FP32  = 3'b100
  } ax_dtype_e;

  localparam logic [2:0] DTYPE_RESERVED_MIN = 3'b101;
  localparam logic [2:0] DTYPE_RESERVED_MAX = 3'b111;

  localparam int DTYPE_MSB = 2;
  localparam int DTYPE_LSB = 0;

  // FLAGS[3] selects the FP8 subtype:
  //   0 = E4M3FN
  //   1 = E5M2
  //
  // For non-FP8 data types FLAGS[3] MUST be zero.
  //
  // FLAGS[6:4] are instruction-specific modifiers:
  //   V_ADD, V_MUL, V_MAC, V_REDUCE, T_MATMUL, T_CONV:
  //     MUST be zero.
  //
  //   T_ACT:
  //     000 = Identity
  //     001 = ReLU
  //     010 = ReLU6
  //     Other encodings are illegal.

  localparam int FLAGS_MODIFIER_MSB = 6;
  localparam int FLAGS_MODIFIER_LSB = 3;

  localparam logic [2:0] ACTIVATION_IDENTITY = 3'b000;
  localparam logic [2:0] ACTIVATION_RELU     = 3'b001;
  localparam logic [2:0] ACTIVATION_RELU6    = 3'b010;

  // ------------------------------------------------------------
  // Scalar register architecture
  // ------------------------------------------------------------

  localparam int SCALAR_REGISTER_COUNT = 32;
  localparam int SCALAR_REGISTER_WIDTH = 32;

  localparam logic [4:0] SCALAR_REGISTER_MIN = 5'd0;
  localparam logic [4:0] SCALAR_REGISTER_MAX = 5'd31;

  // ------------------------------------------------------------
  // Vector register architecture
  // ------------------------------------------------------------

  localparam int VECTOR_REGISTER_COUNT = 32;
  localparam int VECTOR_REGISTER_WIDTH = 512;
  localparam int VECTOR_REGISTER_BYTES = 64;

  localparam logic [4:0] VECTOR_REGISTER_MIN = 5'd0;
  localparam logic [4:0] VECTOR_REGISTER_MAX = 5'd31;

  localparam int VECTOR_LANE_CAPACITY_8BIT  = 64;
  localparam int VECTOR_LANE_CAPACITY_16BIT = 32;
  localparam int VECTOR_LANE_CAPACITY_32BIT = 16;
  localparam int VECTOR_LANE_CAPACITY_64BIT = 8;

  // Historical ISA v2.0.0 constraint:
  // No dedicated VLEN instruction encoding was allocated.
  // This does not constrain the N200 ISA v3.0.0 redesign.

  localparam int VLEN_WIDTH = 7;
  localparam logic [6:0] VLEN_MIN = 7'd0;
  localparam logic [6:0] VLEN_MAX = 7'd64;

  // ------------------------------------------------------------
  // Vector mask architecture
  // ------------------------------------------------------------

  localparam int MASK_REGISTER_COUNT = 8;
  localparam int MASK_REGISTER_WIDTH = 64;
  localparam int MASK_REGISTER_INDEX_WIDTH = 3;

  localparam logic [2:0] MASK_REGISTER_MIN = 3'd0;
  localparam logic [2:0] MASK_REGISTER_MAX = 3'd7;

  localparam logic MASK_LANE_DISABLED = 1'b0;
  localparam logic MASK_LANE_ENABLED  = 1'b1;

  // Historical ISA v2.0.0 constraint:
  // No dedicated mask-control instruction encoding was allocated.
  // This does not constrain the N200 ISA v3.0.0 redesign.

  // ------------------------------------------------------------
  // Tensor register architecture
  // ------------------------------------------------------------

  localparam int TENSOR_REGISTER_COUNT = 32;
  localparam int TENSOR_REGISTER_INDEX_WIDTH = 5;

  // Tensor registers contain architectural descriptors.
  // Descriptor layout is defined by the tensor architecture
  // specification and is not inferred by this package.

  // ------------------------------------------------------------
  // DMA register architecture
  // ------------------------------------------------------------

  localparam int DMA_REGISTER_COUNT = 32;
  localparam int DMA_REGISTER_WIDTH = 64;
  localparam int DMA_REGISTER_INDEX_WIDTH = 5;

  // ------------------------------------------------------------
  // Historical N200 opcode allocation (ISA v2.0.0)
  // Opcode values are the complete six-bit field [27:22].
  // ------------------------------------------------------------

  typedef enum logic [5:0] {

    // Scalar domain: 0x00 - 0x0F
    OP_SC_NOP    = 6'h00,
    OP_SC_ADD    = 6'h01,
    OP_SC_SUB    = 6'h02,
    OP_SC_BRANCH = 6'h03,

    // Vector domain: 0x10 - 0x1F
    OP_V_LOAD    = 6'h10,
    OP_V_STORE   = 6'h11,
    OP_V_ADD     = 6'h12,
    OP_V_MUL     = 6'h13,
    OP_V_MAC     = 6'h14,
    OP_V_REDUCE  = 6'h15,

    // Tensor domain: 0x20 - 0x2F
    OP_T_LOAD    = 6'h20,
    OP_T_STORE   = 6'h21,
    OP_T_MATMUL  = 6'h22,
    OP_T_CONV    = 6'h23,
    OP_T_ACT     = 6'h24,

    // DMA domain: 0x30 - 0x37
    OP_DMA_LOAD  = 6'h30,
    OP_DMA_STORE = 6'h31,
    OP_DMA_WAIT  = 6'h32,
    OP_DMA_SEND  = 6'h33,
    OP_DMA_RECV  = 6'h34,

    // Synchronization domain: 0x38 - 0x3F
    // SEND and RECV are not Sync-domain instructions.
    OP_SYNC      = 6'h38,
    OP_BARRIER   = 6'h39,
    OP_SYNC_DMA  = 6'h3A

  } ax_opcode_e;

  // ------------------------------------------------------------
  // Historical opcode-domain validation constants (ISA v2.0.0)
  // ------------------------------------------------------------

  localparam logic [5:0] SCALAR_OPCODE_MIN = 6'h00;
  localparam logic [5:0] SCALAR_OPCODE_MAX = 6'h0F;

  localparam logic [5:0] VECTOR_OPCODE_MIN = 6'h10;
  localparam logic [5:0] VECTOR_OPCODE_MAX = 6'h1F;

  localparam logic [5:0] TENSOR_OPCODE_MIN = 6'h20;
  localparam logic [5:0] TENSOR_OPCODE_MAX = 6'h2F;

  localparam logic [5:0] DMA_OPCODE_MIN = 6'h30;
  localparam logic [5:0] DMA_OPCODE_MAX = 6'h37;

  localparam logic [5:0] SYNC_OPCODE_MIN = 6'h38;
  localparam logic [5:0] SYNC_OPCODE_MAX = 6'h3F;

  // ------------------------------------------------------------
  // Instruction field extraction helpers
  // ------------------------------------------------------------

  function automatic logic [3:0] get_domain(
    input logic [31:0] instruction
  );
    get_domain = instruction[31:28];
  endfunction

  function automatic logic [5:0] get_opcode(
    input logic [31:0] instruction
  );
    get_opcode = instruction[27:22];
  endfunction

  function automatic logic [4:0] get_dst(
    input logic [31:0] instruction
  );
    get_dst = instruction[21:17];
  endfunction

  function automatic logic [4:0] get_src0(
    input logic [31:0] instruction
  );
    get_src0 = instruction[16:12];
  endfunction

  function automatic logic [4:0] get_src1(
    input logic [31:0] instruction
  );
    get_src1 = instruction[11:7];
  endfunction

  function automatic logic [6:0] get_flags(
    input logic [31:0] instruction
  );
    get_flags = instruction[6:0];
  endfunction

  function automatic logic [11:0] get_immediate(
    input logic [31:0] instruction
  );
    get_immediate = instruction[11:0];
  endfunction

  function automatic logic [2:0] get_dtype(
    input logic [31:0] instruction
  );
    get_dtype = instruction[2:0];
  endfunction

  // ------------------------------------------------------------
  // Domain legality
  // ------------------------------------------------------------

  function automatic logic is_legal_domain(
    input logic [3:0] domain
  );
    case (domain)
      DOM_SCALAR,
      DOM_VECTOR,
      DOM_TENSOR,
      DOM_DMA,
      DOM_SYNC:
        is_legal_domain = 1'b1;

      default:
        is_legal_domain = 1'b0;
    endcase
  endfunction

  // ------------------------------------------------------------
  // Opcode legality by architectural domain
  // ------------------------------------------------------------

  function automatic logic is_legal_opcode(
    input logic [3:0] domain,
    input logic [5:0] opcode
  );
    begin
      is_legal_opcode = 1'b0;

      case (domain)

        DOM_SCALAR:
          case (opcode)
            OP_SC_NOP,
            OP_SC_ADD,
            OP_SC_SUB,
            OP_SC_BRANCH:
              is_legal_opcode = 1'b1;

            default:
              is_legal_opcode = 1'b0;
          endcase

        DOM_VECTOR:
          case (opcode)
            OP_V_LOAD,
            OP_V_STORE,
            OP_V_ADD,
            OP_V_MUL,
            OP_V_MAC,
            OP_V_REDUCE:
              is_legal_opcode = 1'b1;

            default:
              is_legal_opcode = 1'b0;
          endcase

        DOM_TENSOR:
          case (opcode)
            OP_T_LOAD,
            OP_T_STORE,
            OP_T_MATMUL,
            OP_T_CONV,
            OP_T_ACT:
              is_legal_opcode = 1'b1;

            default:
              is_legal_opcode = 1'b0;
          endcase

        DOM_DMA:
          case (opcode)
            OP_DMA_LOAD,
            OP_DMA_STORE,
            OP_DMA_WAIT,
            OP_DMA_SEND,
            OP_DMA_RECV:
              is_legal_opcode = 1'b1;

            default:
              is_legal_opcode = 1'b0;
          endcase

        DOM_SYNC:
          case (opcode)
            OP_SYNC,
            OP_BARRIER,
            OP_SYNC_DMA:
              is_legal_opcode = 1'b1;

            default:
              is_legal_opcode = 1'b0;
          endcase

        default:
          is_legal_opcode = 1'b0;

      endcase
    end
  endfunction

  // ------------------------------------------------------------
  // Data type legality
  // ------------------------------------------------------------

  function automatic logic is_legal_dtype(
    input logic [2:0] dtype
  );
    case (dtype)
      DTYPE_INT8,
      DTYPE_INT16,
      DTYPE_FP8,
      DTYPE_FP16,
      DTYPE_FP32:
        is_legal_dtype = 1'b1;

      default:
        is_legal_dtype = 1'b0;
    endcase
  endfunction

  // ------------------------------------------------------------
  // Full FLAGS legality for dtype-based instructions
  //
  // FLAGS[2:0] = dtype
  // FLAGS[3]   = FP8 subtype selector
  // FLAGS[6:4] = instruction-specific modifier
  //
  // allow_activation = 0:
  //   FLAGS[6:4] MUST be zero.
  //
  // allow_activation = 1:
  //   FLAGS[6:4] may encode Identity, ReLU, or ReLU6.
  // ------------------------------------------------------------

  function automatic logic is_legal_dtype_flags(
    input logic [6:0] flags,
    input logic allow_activation
  );
    logic dtype_valid;
    logic fp8_subtype_valid;
    logic modifier_valid;

    begin
      dtype_valid = is_legal_dtype(flags[2:0]);

      fp8_subtype_valid =
        (flags[2:0] == DTYPE_FP8) ||
        (flags[3] == 1'b0);

      if (allow_activation) begin
        case (flags[6:4])
          ACTIVATION_IDENTITY,
          ACTIVATION_RELU,
          ACTIVATION_RELU6:
            modifier_valid = 1'b1;

          default:
            modifier_valid = 1'b0;
        endcase
      end
      else begin
        modifier_valid = (flags[6:4] == 3'b000);
      end

      is_legal_dtype_flags =
        dtype_valid &&
        fp8_subtype_valid &&
        modifier_valid;
    end
  endfunction
  
  // ------------------------------------------------------------
  // Opcode-to-format mapping
  // ------------------------------------------------------------

  function automatic ax_instruction_format_e get_instruction_format(
    input logic [3:0] domain,
    input logic [5:0] opcode
  );
    begin
      get_instruction_format = FORMAT_INVALID;
      
 
      case (domain)

        DOM_SCALAR:
          case (opcode)
            OP_SC_NOP,
            OP_SC_ADD,
            OP_SC_SUB:
              get_instruction_format = FORMAT_R;

            OP_SC_BRANCH:
              get_instruction_format = FORMAT_S;

            default:
              get_instruction_format = FORMAT_INVALID;
          endcase

        DOM_VECTOR:
          case (opcode)
            OP_V_LOAD,
            OP_V_STORE:
              get_instruction_format = FORMAT_M;

            OP_V_ADD,
            OP_V_MUL,
            OP_V_MAC,
            OP_V_REDUCE:
              get_instruction_format = FORMAT_R;

            default:
              get_instruction_format = FORMAT_INVALID;
          endcase

        DOM_TENSOR:
          case (opcode)
            OP_T_LOAD,
            OP_T_STORE:
              get_instruction_format = FORMAT_M;

            OP_T_MATMUL,
            OP_T_CONV,
            OP_T_ACT:
              get_instruction_format = FORMAT_R;

            default:
              get_instruction_format = FORMAT_INVALID;
          endcase

        DOM_DMA:
          case (opcode)
            OP_DMA_LOAD,
            OP_DMA_STORE,
            OP_DMA_WAIT,
            OP_DMA_SEND,
            OP_DMA_RECV:
              get_instruction_format = FORMAT_M;

            default:
              get_instruction_format = FORMAT_INVALID;
          endcase

        DOM_SYNC:
          case (opcode)
            OP_SYNC,
            OP_BARRIER,
            OP_SYNC_DMA:
              get_instruction_format = FORMAT_S;

            default:
              get_instruction_format = FORMAT_INVALID;
          endcase

        default:
          get_instruction_format = FORMAT_INVALID;

      endcase
    end
  endfunction

  // ------------------------------------------------------------
  // Instruction header legality
  //
  // Checks only the universal domain/opcode header.
  // Retained as a separate function for decoder compatibility.
  // ------------------------------------------------------------

  function automatic logic is_legal_instruction_header(
    input logic [31:0] instruction
  );
    logic [3:0] domain;
    logic [5:0] opcode;

    begin
      domain = get_domain(instruction);
      opcode = get_opcode(instruction);

      is_legal_instruction_header =
        is_legal_domain(domain) &&
        is_legal_opcode(domain, opcode);
    end
  endfunction

  // ------------------------------------------------------------
  // Full structural instruction validation
  //
  // Checks:
  //   - Legal domain and opcode.
  //   - Correct R/M/S format for the opcode.
  //   - Reserved and unused payload fields are zero.
  //   - Data type and instruction modifier encodings are valid.
  //
  // This function does not validate runtime state, VLEN,
  // mask state, Tensor descriptors, DMA descriptors, or
  // BARRIER scope values not enumerated by the ISA specification.
  // ------------------------------------------------------------

  function automatic logic is_legal_instruction(
    input logic [31:0] instruction
  );
    logic [3:0] domain;
    logic [5:0] opcode;
    logic [4:0] dst;
    logic [4:0] src0;
    logic [4:0] src1;
    logic [6:0] flags;
    logic [11:0] immediate;
    ax_instruction_format_e format;

    begin
      domain     = get_domain(instruction);
      opcode     = get_opcode(instruction);
      dst        = get_dst(instruction);
      src0       = get_src0(instruction);
      src1       = get_src1(instruction);
      flags      = get_flags(instruction);
      immediate  = get_immediate(instruction);
      format     = get_instruction_format(domain, opcode);

      is_legal_instruction = 1'b0;

      if (!is_legal_instruction_header(instruction)) begin
        is_legal_instruction = 1'b0;
      end
      else begin
        case (format)

          // ----------------------------------------------------
          // Format R
          // [21:17] dst
          // [16:12] src0
          // [11:7]  src1
          // [6:0]   flags
          // ----------------------------------------------------

          FORMAT_R:
            case (domain)

              DOM_SCALAR:
                case (opcode)

                  OP_SC_NOP:
                    is_legal_instruction =
                      (instruction[21:0] == 22'b0);

                  OP_SC_ADD,
                  OP_SC_SUB:
                    is_legal_instruction =
                      (flags == 7'b0);

                  default:
                    is_legal_instruction = 1'b0;

                endcase

              DOM_VECTOR:
                case (opcode)

                  OP_V_ADD,
                  OP_V_MUL,
                  OP_V_MAC:
                    is_legal_instruction =
                      is_legal_dtype_flags(flags, 1'b0);

                  OP_V_REDUCE:
                    is_legal_instruction =
                      (src1 == 5'b0) &&
                      is_legal_dtype_flags(flags, 1'b0);

                  default:
                    is_legal_instruction = 1'b0;

                endcase

              DOM_TENSOR:
                case (opcode)

                  OP_T_MATMUL,
                  OP_T_CONV:
                    is_legal_instruction =
                      is_legal_dtype_flags(flags, 1'b0);

                  OP_T_ACT:
                    is_legal_instruction =
                      (src1 == 5'b0) &&
                      is_legal_dtype_flags(flags, 1'b1);

                  default:
                    is_legal_instruction = 1'b0;

                endcase

              default:
                is_legal_instruction = 1'b0;

            endcase

          // ----------------------------------------------------
          // Format M
          // [21:17] register
          // [16:12] base
          // [11:0]  immediate
          // ----------------------------------------------------

          FORMAT_M:
            case (domain)

              DOM_VECTOR:
                case (opcode)
                  OP_V_LOAD,
                  OP_V_STORE:
                    is_legal_instruction = 1'b1;

                  default:
                    is_legal_instruction = 1'b0;
                endcase

              DOM_TENSOR:
                case (opcode)
                  OP_T_LOAD,
                  OP_T_STORE:
                    is_legal_instruction = 1'b1;

                  default:
                    is_legal_instruction = 1'b0;
                endcase

              DOM_DMA:
                case (opcode)

                  OP_DMA_LOAD,
                  OP_DMA_STORE,
                  OP_DMA_SEND,
                  OP_DMA_RECV:
                    is_legal_instruction = 1'b1;

                  OP_DMA_WAIT:
                    is_legal_instruction =
                      (src0 == 5'b0) &&
                      (immediate == 12'b0);

                  default:
                    is_legal_instruction = 1'b0;

                endcase

              default:
                is_legal_instruction = 1'b0;

            endcase

          // ----------------------------------------------------
          // Format S
          // [21:17] scope
          // [16:12] condition
          // [11:0]  immediate / offset
          // ----------------------------------------------------

          FORMAT_S:
            case (domain)

              DOM_SCALAR:
                case (opcode)
                  OP_SC_BRANCH:
                    is_legal_instruction =
                      (dst == 5'b0);

                  default:
                    is_legal_instruction = 1'b0;
                endcase

              DOM_SYNC:
                case (opcode)

                  OP_SYNC,
                  OP_SYNC_DMA:
                    is_legal_instruction =
                      (instruction[21:0] == 22'b0);

                  OP_BARRIER:
                    is_legal_instruction =
                      (src0 == 5'b0) &&
                      (immediate == 12'b0);

                  default:
                    is_legal_instruction = 1'b0;

                endcase

              default:
                is_legal_instruction = 1'b0;

            endcase

          default:
            is_legal_instruction = 1'b0;

        endcase
      end
    end
  endfunction

endpackage

`endif
