
`timescale 1ns/1ps

module tb_n200_3d_cardinal_4x4x2;

    localparam integer DATA_WIDTH   = 16;
    localparam integer VECTOR_LANES = 4;
    localparam integer COORD_WIDTH  = 8;

    localparam integer X_SIZE = 4;
    localparam integer Y_SIZE = 4;
    localparam integer Z_SIZE = 2;

    localparam integer ROUTER_COUNT = X_SIZE * Y_SIZE * Z_SIZE;

    localparam integer PACKET_WIDTH =
        (3 * COORD_WIDTH) + (DATA_WIDTH * VECTOR_LANES);

    localparam integer ROUTING_CASES =
        ROUTER_COUNT * ROUTER_COUNT;

    localparam integer EXPECTED_TESTS = 1030;

    reg clk;
    reg rst_n;

    reg  [ROUTER_COUNT-1:0] local_in_valid;
    wire [ROUTER_COUNT-1:0] local_in_ready;

    reg  [ROUTER_COUNT-1:0] local_out_ready;
    wire [ROUTER_COUNT-1:0] local_out_valid;

    reg  [ROUTER_COUNT-1:0][PACKET_WIDTH-1:0] local_in_data;
    wire [ROUTER_COUNT-1:0][PACKET_WIDTH-1:0] local_out_data;

    integer tests_passed;
    integer tests_failed;

    integer source_id;
    integer destination_id;
    integer router_id;
    integer timeout_count;

    reg [PACKET_WIDTH-1:0] expected_packet;

    AINeuronX_N200_3D_CARDINAL_4X4X2 dut (
        .clk            (clk),
        .rst_n          (rst_n),
        .local_in_valid (local_in_valid),
        .local_in_ready (local_in_ready),
        .local_in_data  (local_in_data),
        .local_out_valid(local_out_valid),
        .local_out_ready(local_out_ready),
        .local_out_data (local_out_data)
    );

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    function integer get_x(input integer id);
        begin
            get_x = id % X_SIZE;
        end
    endfunction

    function integer get_y(input integer id);
        begin
            get_y = (id / X_SIZE) % Y_SIZE;
        end
    endfunction

    function integer get_z(input integer id);
        begin
            get_z = id / (X_SIZE * Y_SIZE);
        end
    endfunction

    function [PACKET_WIDTH-1:0] make_packet(
        input integer destination,
        input integer payload_seed
    );
        reg [COORD_WIDTH-1:0] dx;
        reg [COORD_WIDTH-1:0] dy;
        reg [COORD_WIDTH-1:0] dz;
        reg [DATA_WIDTH*VECTOR_LANES-1:0] payload;
        begin
            dx = get_x(destination);
            dy = get_y(destination);
            dz = get_z(destination);

            payload = {
                (payload_seed + 16'h1000),
                (payload_seed + 16'h0200),
                (payload_seed + 16'h0030),
                (payload_seed + 16'h0001)
            };

            make_packet = {dx, dy, dz, payload};
        end
    endfunction

    task reset_dut;
        begin
            rst_n = 1'b0;

            local_in_valid = {ROUTER_COUNT{1'b0}};
            local_out_ready = {ROUTER_COUNT{1'b0}};
            local_in_data = {ROUTER_COUNT{ {PACKET_WIDTH{1'b0}} }};

            repeat (5) @(posedge clk);

            @(negedge clk);
            rst_n = 1'b1;

            repeat (3) @(posedge clk);
        end
    endtask

    task wait_for_delivery(
        input integer destination,
        input [PACKET_WIDTH-1:0] expected
    );
        integer cycles;
        reg delivered;
        begin
            cycles = 0;
            delivered = 1'b0;

            while (!delivered && cycles < 2000) begin
                @(posedge clk);
                #1;

                if (local_out_valid[destination] &&
                    local_out_data[destination] === expected) begin
                    delivered = 1'b1;
                end

                cycles = cycles + 1;
            end

            if (delivered) begin
                tests_passed = tests_passed + 1;
            end
            else begin
                tests_failed = tests_failed + 1;
                $display(
                    "FAIL: Delivery timeout at destination %0d",
                    destination
                );
            end
        end
    endtask

    task run_routing_case(
        input integer source,
        input integer destination
    );
        reg [PACKET_WIDTH-1:0] packet;
        integer cycles;
        reg delivered;
        begin
            packet = make_packet(destination, source * 32 + destination);

            local_in_valid = {ROUTER_COUNT{1'b0}};
            local_out_ready = {ROUTER_COUNT{1'b0}};

            local_in_data[source] = packet;
            local_in_valid[source] = 1'b1;
            local_out_ready[destination] = 1'b1;

            cycles = 0;
            delivered = 1'b0;

            while (!delivered && cycles < 2000) begin
                @(posedge clk);
                #1;

                if (local_out_valid[destination] &&
                    local_out_data[destination] === packet) begin
                    delivered = 1'b1;
                end

                cycles = cycles + 1;
            end

            @(negedge clk);
            local_in_valid[source] = 1'b0;
            local_out_ready[destination] = 1'b0;

            if (delivered) begin
                tests_passed = tests_passed + 1;
            end
            else begin
                tests_failed = tests_failed + 1;
                $display(
                    "FAIL: Routing %0d -> %0d",
                    source,
                    destination
                );
            end
        end
    endtask

    initial begin
        tests_passed = 0;
        tests_failed = 0;

        rst_n = 1'b0;
        local_in_valid = {ROUTER_COUNT{1'b0}};
        local_out_ready = {ROUTER_COUNT{1'b0}};
        local_in_data = {ROUTER_COUNT{ {PACKET_WIDTH{1'b0}} }};

        $display("");
        $display("==============================================");
        $display("N200 3D CARDINAL 4X4X2 VERIFICATION");
        $display("==============================================");
        $display("Routers: %0d", ROUTER_COUNT);
        $display("Packet width: %0d bits", PACKET_WIDTH);
        $display("Routing combinations: %0d", ROUTING_CASES);

        reset_dut();

        // TEST 1: ALL SOURCE-DESTINATION COMBINATIONS

        $display("");
        $display("TEST 1: ALL 1024 ROUTING COMBINATIONS");

        for (source_id = 0;
             source_id < ROUTER_COUNT;
             source_id = source_id + 1) begin

            for (destination_id = 0;
                 destination_id < ROUTER_COUNT;
                 destination_id = destination_id + 1) begin

                run_routing_case(source_id, destination_id);

            end
        end

        $display("TEST 1 COMPLETED");

        // TEST 2: DESTINATION BACKPRESSURE

        $display("");
        $display("TEST 2: DESTINATION BACKPRESSURE");

        reset_dut();

        expected_packet = make_packet(31, 16'h5A00);

        local_in_data[0] = expected_packet;
        local_in_valid[0] = 1'b1;

        local_out_ready[31] = 1'b0;

        repeat (10) @(posedge clk);

        @(negedge clk);
        local_out_ready[31] = 1'b1;

        timeout_count = 0;

        while (!(local_out_valid[31] &&
                 local_out_data[31] === expected_packet) &&
               timeout_count < 2000) begin
            @(posedge clk);
            #1;
            timeout_count = timeout_count + 1;
        end

        @(negedge clk);
        local_in_valid[0] = 1'b0;
        local_out_ready[31] = 1'b0;

        if (timeout_count < 2000) begin
            tests_passed = tests_passed + 1;
            $display("PASS: Backpressure delivery");
        end
        else begin
            tests_failed = tests_failed + 1;
            $display("FAIL: Backpressure delivery timeout");
        end

        $display("TEST 2 COMPLETED");

        // TEST 3: SIMULTANEOUS INDEPENDENT TRANSFERS

        $display("");
        $display("TEST 3: SIMULTANEOUS INDEPENDENT TRANSFERS");

        reset_dut();

        begin : simultaneous_test
            reg [PACKET_WIDTH-1:0] packet_a;
            reg [PACKET_WIDTH-1:0] packet_b;

            reg delivered_a;
            reg delivered_b;

            integer cycles;

            packet_a = make_packet(3, 16'h3100);
            packet_b = make_packet(19, 16'h1900);

            local_in_data[0] = packet_a;
            local_in_data[16] = packet_b;

            local_in_valid[0] = 1'b1;
            local_in_valid[16] = 1'b1;

            local_out_ready[3] = 1'b1;
            local_out_ready[19] = 1'b1;

            delivered_a = 1'b0;
            delivered_b = 1'b0;
            cycles = 0;

            while ((!delivered_a || !delivered_b) &&
                   cycles < 2000) begin

                @(posedge clk);
                #1;

                if (local_out_valid[3] &&
                    local_out_data[3] === packet_a) begin
                    delivered_a = 1'b1;
                end

                if (local_out_valid[19] &&
                    local_out_data[19] === packet_b) begin
                    delivered_b = 1'b1;
                end

                cycles = cycles + 1;
            end

            @(negedge clk);

            local_in_valid[0] = 1'b0;
            local_in_valid[16] = 1'b0;

            local_out_ready[3] = 1'b0;
            local_out_ready[19] = 1'b0;

            if (delivered_a) begin
                tests_passed = tests_passed + 1;
                $display("PASS: Simultaneous transfer 0 -> 3");
            end
            else begin
                tests_failed = tests_failed + 1;
                $display("FAIL: Simultaneous transfer 0 -> 3");
            end

            if (delivered_b) begin
                tests_passed = tests_passed + 1;
                $display("PASS: Simultaneous transfer 16 -> 19");
            end
            else begin
                tests_failed = tests_failed + 1;
                $display("FAIL: Simultaneous transfer 16 -> 19");
            end
        end

        $display("TEST 3 COMPLETED");

        // FINAL SUMMARY

        $display("");
        $display("==============================================");
        $display("VERIFICATION SUMMARY");
        $display("==============================================");
        $display("Passed: %0d", tests_passed);
        $display("Failed: %0d", tests_failed);
        $display("Expected minimum tests: %0d", EXPECTED_TESTS);

        if (tests_failed == 0 &&
            tests_passed == EXPECTED_TESTS) begin

            $display("RESULT: PASS");
            $display("N200 3D CARDINAL 4X4X2 VERIFIED");

            $finish;
        end
        else begin
            $display("RESULT: FAIL");
            $fatal(
                1,
                "N200 3D CARDINAL 4X4X2 VERIFICATION FAILED"
            );
        end
    end

    initial begin
        #5000000;
        $fatal(1, "GLOBAL WATCHDOG TIMEOUT");
    end

endmodule
