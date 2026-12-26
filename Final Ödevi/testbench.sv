 module testbench;
    logic clk;
    logic rst;
    logic [31:0] pc;
    logic [31:0] instruction;
    logic [31:0] alu_result;
    logic zero;

    integer cycle_count;

    riscv_single_cycle dut (
        .clk(clk),
        .rst(rst),
        .pc(pc),
        .instruction(instruction),
        .alu_result(alu_result),
        .zero(zero)
    );

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, testbench);

        rst = 1'b1;
        cycle_count = 0;
        #12;
        rst = 1'b0;

        repeat (8) begin
            @(posedge clk);
            #1;
            cycle_count = cycle_count + 1;
            $display("Cycle=%0d PC=%h Instruction=%h ALU=%0d Zero=%b",
                     cycle_count, pc, instruction, alu_result, zero);
        end

        if (dut.registers.regs[1] !== 32'd10)
            $display("ERROR: x1 beklenen 10, bulunan %0d", dut.registers.regs[1]);
        else
            $display("PASS: x1 = 10");

        if (dut.registers.regs[2] !== 32'd6)
            $display("ERROR: x2 beklenen 6, bulunan %0d", dut.registers.regs[2]);
        else
            $display("PASS: x2 = 6");

        if (dut.registers.regs[3] !== 32'd16)
            $display("ERROR: x3 beklenen 16, bulunan %0d", dut.registers.regs[3]);
        else
            $display("PASS: x3 = 16");

        if (dut.registers.regs[4] !== 32'd4)
            $display("ERROR: x4 beklenen 4, bulunan %0d", dut.registers.regs[4]);
        else
            $display("PASS: x4 = 4");

        if (dut.registers.regs[5] !== 32'd16)
            $display("ERROR: x5 beklenen 16, bulunan %0d", dut.registers.regs[5]);
        else
            $display("PASS: x5 = 16");

        if (dut.registers.regs[6] !== 32'd0)
            $display("ERROR: x6 beklenen 0, bulunan %0d", dut.registers.regs[6]);
        else
            $display("PASS: x6 = 0, branch komutu sonraki komutu atladi");

        if (dut.registers.regs[7] !== 32'd20)
            $display("ERROR: x7 beklenen 20, bulunan %0d", dut.registers.regs[7]);
        else
            $display("PASS: x7 = 20");

        if (dut.data_mem.ram[1] !== 32'd16)
            $display("ERROR: RAM[1] beklenen 16, bulunan %0d", dut.data_mem.ram[1]);
        else
            $display("PASS: RAM byte adresi 4 konumunda = 16");

        if (pc !== 32'h00000024)
            $display("UYARI: Test sonunda PC 0x24 bekleniyordu, bulunan %h", pc);

        $finish;
    end
endmodule
