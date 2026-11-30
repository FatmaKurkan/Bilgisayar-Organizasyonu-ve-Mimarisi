
`timescale 1ns/1ps

module testbench;

    logic clk;
    logic rst;
    logic en;
    logic jump_en;
    logic [7:0] jump_addr;
    logic [7:0] pc;

    program_counter uut (
        .clk(clk),
        .rst(rst),
        .en(en),
        .jump_en(jump_en),
        .jump_addr(jump_addr),
        .pc(pc)
    );

    // Saat sinyali
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Test islemleri
    initial begin

        rst = 1;
        en = 0;
        jump_en = 0;
        jump_addr = 8'd0;

        #12;
        rst = 0;
        en = 1;

        #30;
        en = 0;

        #20;
        en = 1;
        jump_en = 1;
        jump_addr = 8'd20;

        #10;
        jump_en = 0;

        #20;
        $finish;

    end

    // VCD dosyasi olusturma
    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, testbench);
    end

    // Sonuclari ekrana yazdirma
    always @(posedge clk) begin
        #1;
        $display("Time = %0t ns | rst = %b | en = %b | jump_en = %b | pc = %d",
                 $time, rst, en, jump_en, pc);
    end

endmodule
