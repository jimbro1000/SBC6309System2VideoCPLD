module indexToPalette(
	input wire [3:0] index,
	input wire blank,
	output reg [3:0] RGBY
);

always @(*) begin
        case ({blank, index})
            5'b10000: RGBY = 4'b0000; // Color 0 black
            5'b10001: RGBY = 4'b0111; // Color 1 white
            5'b10010: RGBY = 4'b0100; // Color 2 red
            5'b10011: RGBY = 4'b0010; // Color 3 green
            5'b10100: RGBY = 4'b0001; // Color 4 blue
            5'b10101: RGBY = 4'b0110; // Color 5 yellow
            5'b10110: RGBY = 4'b0101; // Color 6 magenta
            5'b10111: RGBY = 4'b0011; // Color 7 cyan
            5'b11000: RGBY = 4'b1000; // Color 8 black
            5'b11001: RGBY = 4'b1111; // Color 9 grey
            5'b11010: RGBY = 4'b1100; // Color A dark red
            5'b11011: RGBY = 4'b1010; // Color B dark green
            5'b11100: RGBY = 4'b1001; // Color C dark blue
            5'b11101: RGBY = 4'b1110; // Color D gold
            5'b11110: RGBY = 4'b1101; // Color E dark pink
            5'b11111: RGBY = 4'b1011; // Color F dark cyan
            default: RGBY = 4'b0000;
        endcase
    end

endmodule
