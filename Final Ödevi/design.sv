 module program_counter (
    input logic clk,
    input logic rst,
    input logic pc_src,
    input logic [31:0] imm_ext,
    output logic [31:0] pc
);
    always_ff @(posedge clk or posedge rst) begin
        if (rst)
            pc <= 32'd0;
        else if (pc_src)
            pc <= pc + imm_ext;
        else
            pc <= pc + 32'd4;
    end
endmodule

module instruction_memory (
    input logic [31:0] addr,
    output logic [31:0] instruction
);
    logic [31:0] rom [0:255];

    initial begin
        $readmemh("program.mem", rom);
    end

    always_comb begin
        instruction = rom[addr[9:2]];
    end
endmodule

module register_file (
    input logic clk,
    input logic rst,
    input logic reg_write,
    input logic [4:0] a1,
    input logic [4:0] a2,
    input logic [4:0] a3,
    input logic [31:0] wd3,
    output logic [31:0] rd1,
    output logic [31:0] rd2
);
    logic [31:0] regs [0:31];
    integer i;

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            for (i = 0; i < 32; i = i + 1)
                regs[i] <= 32'd0;
        end
        else if (reg_write && (a3 != 5'd0)) begin
            regs[a3] <= wd3;
        end
    end

    always_comb begin
        if (a1 == 5'd0)
            rd1 = 32'd0;
        else
            rd1 = regs[a1];

        if (a2 == 5'd0)
            rd2 = 32'd0;
        else
            rd2 = regs[a2];
    end
endmodule

module imm_gen (
    input logic [31:0] instr,
    output logic [31:0] imm_ext
);
    always_comb begin
        case (instr[6:0])
            7'b0010011,
            7'b0000011:
                imm_ext = {{20{instr[31]}}, instr[31:20]};
            7'b0100011:
                imm_ext = {{20{instr[31]}}, instr[31:25], instr[11:7]};
            7'b1100011:
                imm_ext = {{19{instr[31]}}, instr[31], instr[7], instr[30:25], instr[11:8], 1'b0};
            default:
                imm_ext = 32'd0;
        endcase
    end
endmodule

module control_unit (
    input logic [6:0] opcode,
    input logic [2:0] funct3,
    input logic funct7_5,
    output logic reg_write,
    output logic alu_src,
    output logic mem_read,
    output logic mem_write,
    output logic result_src,
    output logic branch,
    output logic [2:0] alu_control
);
    always_comb begin
        reg_write = 1'b0;
        alu_src = 1'b0;
        mem_read = 1'b0;
        mem_write = 1'b0;
        result_src = 1'b0;
        branch = 1'b0;
        alu_control = 3'b000;

        case (opcode)
            7'b0110011: begin
                reg_write = 1'b1;
                case (funct3)
                    3'b000: begin
                        if (funct7_5)
                            alu_control = 3'b001;
                        else
                            alu_control = 3'b000;
                    end
                    3'b111: alu_control = 3'b010;
                    3'b110: alu_control = 3'b011;
                    default: begin
                        reg_write = 1'b0;
                        alu_control = 3'b000;
                    end
                endcase
            end

            7'b0010011: begin
                reg_write = 1'b1;
                alu_src = 1'b1;
                case (funct3)
                    3'b000: alu_control = 3'b000;
                    default: begin
                        reg_write = 1'b0;
                        alu_control = 3'b000;
                    end
                endcase
            end

            7'b0000011: begin
                reg_write = 1'b1;
                alu_src = 1'b1;
                mem_read = 1'b1;
                result_src = 1'b1;
                alu_control = 3'b000;
            end

            7'b0100011: begin
                alu_src = 1'b1;
                mem_write = 1'b1;
                alu_control = 3'b000;
            end

            7'b1100011: begin
                branch = 1'b1;
                alu_control = 3'b001;
            end

            default: begin
                reg_write = 1'b0;
                alu_src = 1'b0;
                mem_read = 1'b0;
                mem_write = 1'b0;
                result_src = 1'b0;
                branch = 1'b0;
                alu_control = 3'b000;
            end
        endcase
    end
endmodule

module alu_32bit (
    input logic [31:0] a,
    input logic [31:0] b,
    input logic [2:0] alu_control,
    output logic [31:0] result,
    output logic zero
);
    always_comb begin
        case (alu_control)
            3'b000: result = a + b;
            3'b001: result = a - b;
            3'b010: result = a & b;
            3'b011: result = a | b;
            default: result = 32'd0;
        endcase
        zero = (result == 32'd0);
    end
endmodule

module data_memory (
    input logic clk,
    input logic mem_read,
    input logic mem_write,
    input logic [31:0] addr,
    input logic [31:0] wd,
    output logic [31:0] rd
);
    logic [31:0] ram [0:255];

    integer i;
    initial begin
        for (i = 0; i < 256; i = i + 1)
            ram[i] = 32'd0;
    end

    always_ff @(posedge clk) begin
        if (mem_write)
            ram[addr[9:2]] <= wd;
    end

    always_comb begin
        if (mem_read)
            rd = ram[addr[9:2]];
        else
            rd = 32'd0;
    end
endmodule

module riscv_single_cycle (
    input logic clk,
    input logic rst,
    output logic [31:0] pc,
    output logic [31:0] instruction,
    output logic [31:0] alu_result,
    output logic zero
);
    
    logic [31:0] imm_ext;
    logic [31:0] rd1;
    logic [31:0] rd2;
    logic [31:0] alu_b;
    logic [31:0] mem_data;
    logic [31:0] write_back_data;

    logic reg_write;
    logic alu_src;
    logic mem_read;
    logic mem_write;
    logic result_src;
    logic branch;
    logic [2:0] alu_control;
    logic pc_src;

    assign pc_src = branch & zero;

    program_counter pc_unit (
        .clk(clk),
        .rst(rst),
        .pc_src(pc_src),
        .imm_ext(imm_ext),
        .pc(pc)
    );

    instruction_memory instruction_mem (
        .addr(pc),
        .instruction(instruction)
    );

    register_file registers (
        .clk(clk),
        .rst(rst),
        .reg_write(reg_write),
        .a1(instruction[19:15]),
        .a2(instruction[24:20]),
        .a3(instruction[11:7]),
        .wd3(write_back_data),
        .rd1(rd1),
        .rd2(rd2)
    );

    imm_gen immediate_generator (
        .instr(instruction),
        .imm_ext(imm_ext)
    );

    control_unit control (
        .opcode(instruction[6:0]),
        .funct3(instruction[14:12]),
        .funct7_5(instruction[30]),
        .reg_write(reg_write),
        .alu_src(alu_src),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .result_src(result_src),
        .branch(branch),
        .alu_control(alu_control)
    );

    assign alu_b = alu_src ? imm_ext : rd2;

    alu_32bit alu (
        .a(rd1),
        .b(alu_b),
        .alu_control(alu_control),
        .result(alu_result),
        .zero(zero)
    );

    data_memory data_mem (
        .clk(clk),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .addr(alu_result),
        .wd(rd2),
        .rd(mem_data)
    );

    assign write_back_data = result_src ? mem_data : alu_result;
endmodule
