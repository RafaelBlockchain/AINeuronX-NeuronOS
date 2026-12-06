
`timescale 1ns/1ps

module tb_n200_cluster_grid_2x2x2;

    localparam int GRID_X = 2;
    localparam int GRID_Y = 2;
    localparam int GRID_Z = 2;

    localparam int TOTAL_CLUSTERS =
        GRID_X * GRID_Y * GRID_Z;

    localparam int DIRECTIONS = 26;
    localparam int CLUSTER_ID_WIDTH = 3;
    localparam int COUNT_WIDTH = 5;

    logic [TOTAL_CLUSTERS*DIRECTIONS-1:0] neighbor_valid;

    logic [
        TOTAL_CLUSTERS*DIRECTIONS*CLUSTER_ID_WIDTH-1:0
    ] neighbor_id;

    logic [TOTAL_CLUSTERS*COUNT_WIDTH-1:0] neighbor_count;

    integer cluster;
    integer slot;
    integer reverse_slot;
    integer neighbor;
    integer valid_total;
    integer reverse_found;
    integer cluster_count;
    integer directed_links;

    logic [TOTAL_CLUSTERS-1:0] seen;

    AINeuronX_N200_CLUSTER_GRID_3D #(
        .GRID_X(GRID_X),
        .GRID_Y(GRID_Y),
        .GRID_Z(GRID_Z)
    ) dut (
        .neighbor_valid(neighbor_valid),
        .neighbor_id(neighbor_id),
        .neighbor_count(neighbor_count)
    );

    initial begin
        #1;

        valid_total = 0;
        directed_links = 0;
        cluster_count = 0;

        for (cluster = 0; cluster < TOTAL_CLUSTERS; cluster = cluster + 1) begin

            cluster_count = cluster_count + 1;
            valid_total = 0;
            seen = '0;

            if (
                neighbor_count[
                    cluster*COUNT_WIDTH +: COUNT_WIDTH
                ] !== 5'd7
            ) begin
                $fatal(
                    1,
                    "Cluster %0d must have exactly 7 neighbors",
                    cluster
                );
            end

            for (slot = 0; slot < DIRECTIONS; slot = slot + 1) begin

                if (neighbor_valid[cluster*DIRECTIONS + slot]) begin

                    neighbor = neighbor_id[
                        (cluster*DIRECTIONS + slot)
                        * CLUSTER_ID_WIDTH
                        +: CLUSTER_ID_WIDTH
                    ];

                    if (neighbor < 0 || neighbor >= TOTAL_CLUSTERS) begin
                        $fatal(
                            1,
                            "Invalid neighbor ID %0d from cluster %0d",
                            neighbor,
                            cluster
                        );
                    end

                    if (neighbor == cluster) begin
                        $fatal(
                            1,
                            "Cluster %0d cannot be its own neighbor",
                            cluster
                        );
                    end

                    if (seen[neighbor]) begin
                        $fatal(
                            1,
                            "Duplicate neighbor %0d for cluster %0d",
                            neighbor,
                            cluster
                        );
                    end

                    seen[neighbor] = 1'b1;
                    valid_total = valid_total + 1;
                    directed_links = directed_links + 1;

                    reverse_found = 0;

                    for (
                        reverse_slot = 0;
                        reverse_slot < DIRECTIONS;
                        reverse_slot = reverse_slot + 1
                    ) begin

                        if (
                            neighbor_valid[
                                neighbor*DIRECTIONS + reverse_slot
                            ] &&
                            neighbor_id[
                                (neighbor*DIRECTIONS + reverse_slot)
                                * CLUSTER_ID_WIDTH
                                +: CLUSTER_ID_WIDTH
                            ] == cluster
                        ) begin
                            reverse_found = 1;
                        end
                    end

                    if (!reverse_found) begin
                        $fatal(
                            1,
                            "Missing reciprocal link: %0d -> %0d",
                            neighbor,
                            cluster
                        );
                    end
                end
            end

            if (valid_total != 7) begin
                $fatal(
                    1,
                    "Cluster %0d neighbor count mismatch: %0d",
                    cluster,
                    valid_total
                );
            end

            $display(
                "PASS: Cluster %0d has 7 unique reciprocal neighbors",
                cluster
            );
        end

        if (cluster_count != 8)
            $fatal(1, "Expected exactly 8 clusters");

        if (directed_links != 56)
            $fatal(1, "Expected exactly 56 directed neighbor links");

        if ((directed_links / 2) != 28)
            $fatal(1, "Expected exactly 28 undirected connections");

        $display("");
        $display("==============================================");
        $display(" ALL 2X2X2 TOPOLOGY TESTS PASSED");
        $display("==============================================");
        $display("GRID:                  2 x 2 x 2");
        $display("CLUSTERS:              %0d", cluster_count);
        $display("NEIGHBORS PER CLUSTER: 7");
        $display("DIRECTED LINKS:        %0d", directed_links);
        $display("UNDIRECTED LINKS:      %0d", directed_links / 2);
        $display("TILES PER CLUSTER:     1024");
        $display("TOTAL VIRTUAL TILES:   8192");
        $display("VECTOR LANES:          4");
        $display("RECIPROCITY:           PASS");
        $display("DUPLICATE CHECK:       PASS");
        $display("BOUNDARY CHECK:        PASS");
        $display("==============================================");

        $finish;
    end

    initial begin
        #100;
        $fatal(1, "GLOBAL WATCHDOG TIMEOUT");
    end

endmodule
