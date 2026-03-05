`timescale 1ns / 1ps

module sbc6809video_tb;

    // Testbench signals
    reg  [7:0] D;
    reg        CLK;
    reg        LOAD;
    reg  [1:0] DIV;
    reg  [1:0] CSS;
    wire [3:0] RGBY;
	 
	 reg  [3:0] index;
	 wire [3:0] expected;

    // Instantiate the module under test
    sbc6809video uut (
        .D(D),
        .CLK(CLK),
        .LOAD(LOAD),
        .DIV(DIV),
        .CSS(CSS),
        .RGBY(RGBY)
    );
	 
	 indexToPalette lookup (
		  .index(index),
		  .RGBY(expected)
	 );

    // Clock generation: 10ns period (100MHz)
    initial begin
        CLK = 0;
        forever #5 CLK = ~CLK;
    end

    // Main test sequence
    initial begin
        // Initialize signals
        D = 8'h00;
        LOAD = 0;
        DIV = 2'b00;
        CSS = 2'b00;

        // Wait for initial settling
        #10;

        $display("=== SBC6809 Video Module Testbench ===\n");

        // Test 1: DIV=2'b00 (4-bit chunks) with CSS variations
        $display("Test 1: DIV=2'b00 (4-bit chunks) with CSS variations");
        test_div_4bit_css();
        #150;

        // Test 2: DIV=2'b01 (2-bit chunks) with CSS variations
        $display("\nTest 2: DIV=2'b01 (2-bit chunks) with CSS variations");
        test_div_2bit_css();
        #150;

        // Test 3: DIV=2'b10 (1-bit chunks) with CSS variations
        $display("\nTest 3: DIV=2'b10 (1-bit chunks) with CSS variations");
        test_div_1bit_css();
        #250;

        // Test 4: Counter reset on LOAD with CSS changes
        $display("\nTest 4: Counter reset behavior with CSS changes");
        test_counter_reset_css();
        #150;

        // Test 5: No counter increment while LOAD held high with CSS changes
        $display("\nTest 5: LOAD hold behavior with CSS changes");
        test_load_hold_css();
        #150;

        // Test 6: All CSS values with palette data
        $display("\nTest 6: CSS signal sweep (all 4 values)");
        test_css_sweep();
        #200;

        // Test 7: Palette pass-through (identity mapping) across CSS values
        $display("\nTest 7: Palette pass-through verification with CSS");
        test_palette_passthrough_css();
        #100;

        $display("\n=== All tests completed ===\n");
        $finish;
    end

    // Task: Test 4-bit extraction (DIV=2'b00) with CSS variations
    task test_div_4bit_css;
        integer i, css_val;
        begin
            DIV = 2'b00;
            D = 8'b11110000;  // Upper nibble = F, lower nibble = 0

            // Test each CSS value
            for (css_val = 0; css_val < 4; css_val = css_val + 1) begin
					 index <= 4'b1111;
                CSS = css_val;
                LOAD = 1;
                #10;
                LOAD = 0;
                #10;
                $display("  CSS=%02b, Input D = 8'b11110000", css_val);
                $display("    Time(ns)  Counter      RGBY  Expected");
                $display("    --------  -------      ----  --------");

                for (i = 0; i < 2; i = i + 1) begin
                    case (i)
                        0: begin
										index <= 4'b1111;
										$display("    %5d     counter[2]=0  %04b  %04b (upper nibble)", $time, RGBY, expected);
									end
                        1: begin
										index <= 4'b0000;
										$display("    %5d     counter[2]=1  %04b  %04b (lower nibble)", $time, RGBY, expected);
									end
                    endcase
                    #40;
                end
            end
        end
    endtask

    // Task: Test 2-bit extraction (DIV=2'b01) with CSS variations
    task test_div_2bit_css;
        integer i, css_val;
        begin
            DIV = 2'b01;
            D = 8'b11100100;  // bits: 11, 10, 01, 00

            for (css_val = 0; css_val < 4; css_val = css_val + 1) begin
					 index <= {CSS, 2'b11};
                CSS = css_val;
                LOAD = 1;
                #10;
                LOAD = 0;
                #10;

                $display("  CSS=%02b, Input D = 8'b11100100", css_val);
                $display("    Time(ns)  Counter          RGBY  Expected (2-bit chunks)");
                $display("    --------  -------          ----  -----");

                for (i = 0; i < 4; i = i + 1) begin
                    case (i)
                        0: begin
										index <= {CSS, 2'b11};
										$display("    %5d     counter[1:0]=11  %04b  %04b (bits[7:6])", $time, RGBY, expected);
									end
                        1: begin
										index <= {CSS, 2'b10};
										$display("    %5d     counter[1:0]=10  %04b  %04b (bits[5:4])", $time, RGBY, expected);
									end
                        2: begin
										index <= {CSS, 2'b01};
										$display("    %5d     counter[1:0]=01  %04b  %04b (bits[3:2])", $time, RGBY, expected);
									end
                        3: begin
										index <= {CSS, 2'b00};
										$display("    %5d     counter[1:0]=00  %04b  %04b (bits[1:0])", $time, RGBY, expected);
									end
                    endcase
                    #20;
                end
            end
        end
    endtask

    // Task: Test 1-bit extraction (DIV=2'b10) with CSS variations
    task test_div_1bit_css;
        integer i, css_val;
        begin
            DIV = 2'b10;
            D = 8'b10101010;  // Alternating bits

            for (css_val = 0; css_val < 4; css_val = css_val + 1) begin
                CSS = css_val;
                LOAD = 1;
                #10;
                LOAD = 0;
                #10;

                $display("  CSS=%02b, Input D = 8'b10101010", css_val);
                $display("    Time(ns)   Counter  RGBY  Expected (1-bit chunks)");
                $display("    --------   -------  ----  -----");

                for (i = 0; i < 16; i = i + 1) begin
                    #10;
                    case (i % 8)
                        0: $display("    %5d    counter[2:0]=000  %04b  1111 (bit[7])", $time, RGBY);
                        1: $display("    %5d    counter[2:0]=001  %04b  0000 (bit[6])", $time, RGBY);
                        2: $display("    %5d    counter[2:0]=010  %04b  1111 (bit[5])", $time, RGBY);
                        3: $display("    %5d    counter[2:0]=011  %04b  0000 (bit[4])", $time, RGBY);
                        4: $display("    %5d    counter[2:0]=100  %04b  1111 (bit[3])", $time, RGBY);
                        5: $display("    %5d    counter[2:0]=101  %04b  0000 (bit[2])", $time, RGBY);
                        6: $display("    %5d    counter[2:0]=110  %04b  1111 (bit[1])", $time, RGBY);
                        7: $display("    %5d    counter[2:0]=111  %04b  0000 (bit[0])", $time, RGBY);
                    endcase
                end
            end
        end
    endtask

    // Task: Verify counter resets on LOAD with CSS changes
    task test_counter_reset_css;
        integer css_val;
        begin
            DIV = 2'b10;
            D = 8'hAA;

            for (css_val = 0; css_val < 4; css_val = css_val + 1) begin
                CSS = css_val;
                LOAD = 1;
                #10;
                LOAD = 0;

                $display("  CSS=%02b, Loading D=8'hAA with DIV=2'b10", css_val);
                #10;  // Counter at 0
                $display("    After 1 clock: RGBY = %04b (counter=0, should extract bit[7])", RGBY);

                // Clock 7 more times to get to counter=7
                repeat (7) #10;
                $display("    After 8 clocks: RGBY = %04b (counter=7, should extract bit[0])", RGBY);

                // Load new data - counter should reset to 0
                LOAD = 1;
                #10;
                LOAD = 0;
                #10;
                $display("    After new LOAD: RGBY = %04b (counter reset to 0)\n", RGBY);
            end
        end
    endtask

    // Task: Verify counter doesn't increment while LOAD held with CSS changes
    task test_load_hold_css;
        integer css_val;
        begin
            DIV = 2'b00;
            D = 8'hF0;

            for (css_val = 0; css_val < 4; css_val = css_val + 1) begin
                CSS = css_val;
                LOAD = 1;
                #50;  // Hold LOAD high for several clocks
                $display("  CSS=%02b, LOAD held high for 5 clocks", css_val);
                $display("    RGBY should remain stable: %04b", RGBY);

                LOAD = 0;
                #10;
                $display("    After releasing LOAD: RGBY = %04b (counter should now increment)", RGBY);
                #10;
                $display("    After 1 clock: RGBY = %04b\n", RGBY);
            end
        end
    endtask

    // Task: Verify palette maps 1:1 (identity mapping) across CSS values
    task test_palette_passthrough_css;
        integer color, css_val;
        begin
            DIV = 2'b00;  // Use 4-bit mode

            for (css_val = 0; css_val < 4; css_val = css_val + 1) begin
                CSS = css_val;
                $display("  Testing palette identity mapping with CSS=%b", css_val);
                $display("  Color  Expected  Actual");
                $display("  -----  --------  ------");

                for (color = 0; color < 16; color = color + 1) begin
                    D = {color[3:0], 4'b0000};  // Load color in upper nibble
                    LOAD = 1;
                    #10;
                    LOAD = 0;
                    #10;  // Wait for output
                    $display("  %04b    %04b      %04b", color[3:0], color[3:0], RGBY);
                end
                $display("");
            end
        end
    endtask

    // New Task: CSS signal sweep test
    task test_css_sweep;
        integer css_val, i;
        begin
            D = 8'b11001100;
            DIV = 2'b01;
            LOAD = 1;
            #10;
            LOAD = 0;
            #10;

            $display("  Input D = 8'b11001100, DIV=2'b01 (2-bit mode)");
            $display("  CSS Sweep Test - same data, varying CSS signal:");
            $display("  CSS  RGBY@00  RGBY@01  RGBY@10  RGBY@11  Observations");
            $display("  ---  -------  -------  -------  -------  -------");

            for (i = 0; i < 4; i = i + 1) begin
                CSS = 2'b00;
                #10;
                $display("  %02b    %04b     ", i, RGBY);
                CSS = 2'b01;
                #10;
                $display("           %04b     ", RGBY);
                CSS = 2'b10;
                #10;
                $display("           %04b     ", RGBY);
                CSS = 2'b11;
                #10;
                $display("           %04b     (CSS currently unused)", RGBY);
            end
        end
    endtask

endmodule
