module dataBitFilter(
	input wire [1:0] DIV,
	input wire [7:0] data_reg,
	input wire [2:0] counter,
	input wire [1:0] CSS,
	output reg [3:0] palette
);

    // Select bits based on DIV and counter
    always @(*) begin
        case (DIV)
            2'b00: // 4 bit wide data, clock on MSB of counter
                case (counter[2])
                    1'b0: palette = data_reg[7:4];
                    1'b1: palette = data_reg[3:0];
                endcase
            2'b01: // 2 bit wide data, clock on upper 2 bits of counter - MSBs of palette from CSS
                case (counter[2:1])
                    2'b00: palette = {CSS , data_reg[7:6]};
                    2'b01: palette = {CSS , data_reg[5:4]};
                    2'b10: palette = {CSS , data_reg[3:2]};
                    2'b11: palette = {CSS , data_reg[1:0]};
                endcase
            default: // 1 bit wide data, palette is always bright
                case (counter[2:0])
                    3'b000: palette = {1'b0, CSS, data_reg[7]};
                    3'b001: palette = {1'b0, CSS, data_reg[6]};
                    3'b010: palette = {1'b0, CSS, data_reg[5]};
                    3'b011: palette = {1'b0, CSS, data_reg[4]};
                    3'b100: palette = {1'b0, CSS, data_reg[3]};
                    3'b101: palette = {1'b0, CSS, data_reg[2]};
                    3'b110: palette = {1'b0, CSS, data_reg[1]};
                    3'b111: palette = {1'b0, CSS, data_reg[0]};
                endcase
        endcase
    end
	 
endmodule
