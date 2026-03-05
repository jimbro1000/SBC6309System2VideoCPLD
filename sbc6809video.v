// parallel load register

// select 1, 2 or 4 bits out according to clock divider
// route to palette selection

// use counter to select correct bits

// 4 bits = bit 0 of counter to select
// 2 bits = bit 0 and 1 of counter to select
// 1 bit = bit 0..2 of counter to select

// Inputs = D[7..0], CLK, DIV, LOAD, CSS
// Outputs = RGBY[3..0]

module sbc6809video (
    input  wire [7:0] D,
    input  wire       CLK,
    input  wire       LOAD,
    input  wire [1:0] DIV,
    input  wire [1:0] CSS,
	 input  wire       BLANK,
    output wire [3:0] RGBY
);

    reg [7:0] data_reg;
    reg [2:0] counter;
	 reg prev_load;
    wire [3:0] palette;
	 wire do_load;
	 
	 indexToPalette colour(
		.index (palette),
		.blank (BLANK),
		.RGBY (RGBY)
	 );
	 
	 dataBitFilter dataToIndex(
		.DIV (DIV),
		.data_reg (data_reg),
		.counter (counter),
		.CSS (CSS),
		.palette (palette)
	 );
	 

    // load register
    always @(posedge LOAD) begin
		  if (LOAD) begin
			   data_reg <= D;
        end
    end
	 
	 always @(posedge CLK) begin
		prev_load <= LOAD;
	 end
	 
	 assign do_load = LOAD & ~prev_load;
	 
	 always @(posedge CLK or posedge do_load) begin
		if (do_load)
			counter <= 3'd0;
		else
			counter <= counter + 3'd1;
	 end

endmodule
