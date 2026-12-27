
module pctb;

    logic signed [31:0] rs1;
    logic signed [31:0] rs2;
    logic [2:0] funct3;
    logic branch_taken;

    int errors = 0;

    pc_branch dut(.rs1(rs1), .rs2(rs2), .funct3(funct3), .branch_taken(branch_taken));



    task automatic scoreboard(
        input logic expected
    );

        if(branch_taken !== expected) begin

            $display("FAIL at time %0t", $time);

            $display("Expected: %0d", expected);
            $display("Got: %0d", branch_taken);

            errors++;

        end

        else begin
            $display("PASS at time %0d", $time);
        end


    endtask



    initial begin

        rs1 = 0; rs2 = 0; funct3 = 3'b000;
        #10; scoreboard(1);

    // BEQ (funct3 = 000)
        rs1 = 10; rs2 = 10; funct3 = 3'b000;
        #10; scoreboard(1);

        rs1 = 10; rs2 = 20; funct3 = 3'b000;
        #10; scoreboard(0);

        rs1 = -10; rs2 = -10; funct3 = 3'b000;
        #10; scoreboard(1);


        // BNE (funct3 = 001)
        rs1 = 10; rs2 = 20; funct3 = 3'b001;
        #10; scoreboard(1);

        rs1 = 10; rs2 = 10; funct3 = 3'b001;
        #10; scoreboard(0);

        rs1 = -10; rs2 = 10; funct3 = 3'b001;
        #10; scoreboard(1);


        // BLT (funct3 = 100) SIGNED
        rs1 = 5; rs2 = 10; funct3 = 3'b100;
        #10; scoreboard(1);

        rs1 = 10; rs2 = 5; funct3 = 3'b100;
        #10; scoreboard(0);

        rs1 = -10; rs2 = 5; funct3 = 3'b100;
        #10; scoreboard(1);

        rs1 = -5; rs2 = -10; funct3 = 3'b100;
        #10; scoreboard(0);


        // BGE (funct3 = 101) SIGNED
        rs1 = 10; rs2 = 5; funct3 = 3'b101;
        #10; scoreboard(1);

        rs1 = 5; rs2 = 10; funct3 = 3'b101;
        #10; scoreboard(0);

        rs1 = -5; rs2 = -10; funct3 = 3'b101;
        #10; scoreboard(1);

        rs1 = -10; rs2 = 5; funct3 = 3'b101;
        #10; scoreboard(0);


        // BLTU (funct3 = 110) UNSIGNED
        rs1 = 5; rs2 = 10; funct3 = 3'b110;
        #10; scoreboard(1);

        rs1 = 10; rs2 = 5; funct3 = 3'b110;
        #10; scoreboard(0);

        rs1 = -1; rs2 = 10; funct3 = 3'b110;
        #10; scoreboard(0); // 0xFFFFFFFF > 10

        rs1 = 10; rs2 = -1; funct3 = 3'b110;
        #10; scoreboard(1); // 10 < 0xFFFFFFFF


        // BGEU (funct3 = 111) UNSIGNED
        rs1 = 10; rs2 = 5; funct3 = 3'b111;
        #10; scoreboard(1);

        rs1 = 5; rs2 = 10; funct3 = 3'b111;
        #10; scoreboard(0);

        rs1 = -1; rs2 = 10; funct3 = 3'b111;
        #10; scoreboard(1); // 0xFFFFFFFF >= 10

        rs1 = 10; rs2 = -1; funct3 = 3'b111;
        #10; scoreboard(0);


        // INVALID funct3 VALUES
        rs1 = 10; rs2 = 10; funct3 = 3'b010;
        #10; scoreboard(0);

        rs1 = 10; rs2 = 10; funct3 = 3'b011;
        #10; scoreboard(0);


        // Final result
        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $fatal(1, "FAILED: %0d errors", errors);

        $finish;

end


endmodule

