`ifndef AX_ISA_DEFS_SV
`define AX_ISA_DEFS_SV

package ax_isa_defs;

    // 1. Dominios oficiales de la arquitectura N200 (4 bits -> [31:28])
    typedef enum logic [3:0] {
        DOMAIN_SCALAR = 4'h0,
        DOMAIN_VECTOR = 4'h1,
        DOMAIN_TENSOR = 4'h2,
        DOMAIN_DMA    = 4'h3,
        DOMAIN_SYNC   = 4'h4,
        DOMAIN_RSVD   = 4'hF  // Reservado / Control de sistema
    } ax_domain_t;

    // 2. Opcodes de 6 bits ([27:22]) con valores unicos por dominio
    //    Evita colisiones en GTKWave, Verilator y Yosys
    typedef enum logic [5:0] {
        // --- SCALAR (0x00 - 0x0F) ---
        SC_NOP     = 6'h00,
        SC_ADD     = 6'h01,
        SC_SUB     = 6'h02,
        SC_BRANCH  = 6'h03,

        // --- VECTOR (0x10 - 0x1F) ---
        V_LOAD     = 6'h10,
        V_STORE    = 6'h11,
        V_ADD      = 6'h12,
        V_MUL      = 6'h13,
        V_MAC      = 6'h14,
        V_REDUCE   = 6'h15,

        // --- TENSOR (0x20 - 0x2F) ---
        T_LOAD     = 6'h20,
        T_STORE    = 6'h21,
        T_MATMUL   = 6'h22, // Normalizado (antes T_MMA)
        T_CONV     = 6'h23,
        T_ACT      = 6'h24,

        // --- DMA (0x30 - 0x37) ---
        DMA_LOAD   = 6'h30, // Normalizado (antes D_COPY)
        DMA_STORE  = 6'h31,
        DMA_WAIT   = 6'h32,
        DMA_SEND   = 6'h33,
        DMA_RECV   = 6'h34,

        // --- SYNCHRONIZATION (0x38 - 0x3F) ---
        SYNC       = 6'h38, // Normalizado (antes T_SYNC)
        BARRIER    = 6'h39,
        SYNC_DMA   = 6'h3A,
        SEND       = 6'h3B,
        RECV       = 6'h3C
    } ax_opcode_t;

    // 3. Tipos de datos soportados en flags [2:0] (alineado con core_compute)
    typedef enum logic [2:0] {
        DTYPE_INT8  = 3'b000,
        DTYPE_INT16 = 3'b001,
        DTYPE_FP8   = 3'b010,
        DTYPE_FP16  = 3'b011,
        DTYPE_FP32  = 3'b100
    } ax_dtype_t;

endpackage

`endif
