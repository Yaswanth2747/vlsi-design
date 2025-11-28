`timescale 1ns/1ps

module conv5x5_TB;

    reg CLK;
    reg RST;
    reg start;
    reg kernel_in;
    reg image_in;
    reg [7:0] mode_in;
    reg indata_valid;
    reg [39:0] in_data; 
    wire out_pixel_valid;
    wire [7:0] out_pixel;

    // instantiate DUT
    conv5x5 dut (
        .CLK(CLK),
        .RST(RST),
        .start(start),
        .kernel_in(kernel_in),
        .mode_in(mode_in),
        .image_in(image_in),
        .indata_valid(indata_valid),
        .in_data(in_data),
        .out_pixel_valid(out_pixel_valid),
        .out_pixel(out_pixel)
    );

    // clock: 10 ns period
    initial CLK = 1;
    always #5 CLK = ~CLK;

    // waveform
    initial begin
        $dumpfile("conv5x5_TB.vcd");
        $dumpvars(0, conv5x5_TB);
    end

    // helper: present one 40-bit word = {b4,b3,b2,b1,b0}
    // each bN is 8-bit, pack5 produces 40-bit; but your function declared [199:0] so we keep it consistent
    function [199:0] pack5;
        input [7:0] b0, b1, b2, b3, b4;
        begin
            // pack into 40 LSBs, upper bits zero (keeps the same interface you used)
            // we repeat packing 5 bytes as 40-bit word inside 200-bit return to match your in_data width expectations
            pack5 = {160'd0, b4, b3, b2, b1, b0}; // high bits zero
        end
    endfunction

    integer i;
    reg [7:0] pix_val;
    integer mode;
    integer test_passed;

    initial begin
        // reset
        RST = 0;
        start = 0;
        kernel_in = 0;
	mode_in = 8'd0;
        image_in = 0;
        indata_valid = 0;
        in_data = 40'd0;
	test_passed = 0;
        #10;
        RST = 1;    // reset
	#20
	RST = 0;

        // assert start to get out of RST to IDLE
        #10;
        start = 1;
        #10;
        start = 0;

	$display("----------------------------------------------------------------------------------------------------");
	$display("[%0t] Uploading Kernel 1 : Mode - 0000 (signed)",$time);

	$display("127, 127, 127, 127, 127");
	$display("127, 127, 127, 127, 127");
	$display("127, 127, 127, 127, 127");
	$display("127, 127, 127, 127, 127");
	$display("127, 127, 127, 127, 127");

	#10;
	kernel_in = 1;
	mode_in = 8'd0;
	#10;

	kernel_in = 0;
	
	for(i=0; i<5; i=i+1) begin
		indata_valid = 1;
		in_data = pack5(8'd127, 8'd127, 8'd127, 8'd127, 8'd127);
		#10; //one cycle per row
	end

	in_data = 0;
	indata_valid = 0;
	
	#10;
	$display("----------------------------------------");
	$display("[%0t] Kernel Loaded : Now uploading Image pixel All 255",$time);
	$display("255, 255, 255, 255, 255");
	$display("255, 255, 255, 255, 255");
	$display("255, 255, 255, 255, 255");
	$display("255, 255, 255, 255, 255");
	$display("255, 255, 255, 255, 255");

	image_in = 1;
	#5;
	for(i=0; i<5; i=i+1) begin
		indata_valid = 1;
		in_data = pack5(8'd255, 8'd255, 8'd255, 8'd255, 8'd255);
		#10; //one cycle per row
	end
	image_in = 0;
	indata_valid = 0;
	in_data = 40'd0;

	// Proper wait for result (no zero-time busy loop)
        wait (out_pixel_valid); // wait until DUT asserts valid
	indata_valid = 0;
	in_data = 0;
	$display("[%0t] -- Result generated, Calculation Pixel = 25*255*127 = 809625, Expected = 255, OUT PIXEL = %0d", $time, out_pixel);
	if (out_pixel == 8'd255) begin
    		$display("[%0t] Test Passed", $time);
    		test_passed = test_passed + 1;
	end 
	else begin
    		$display("[%0t] Test Failed", $time);
	end
        #20;

	$display("----------------------------------------------------------------------------------------------------");
	$display("[%0t] Uploading Kernel 2 : Mode - 0000 (signed)",$time);

	$display("-128, -128, -128, -128, -128");
	$display("-128, -128, -128, -128, -128");
	$display("-128, -128, -128, -128, -128");
	$display("-128, -128, -128, -128, -128");
	$display("-128, -128, -128, -128, -128");

	#10;
	kernel_in = 1;
	mode_in = 8'd0;
	#10;

	kernel_in = 0;
	
	for(i=0; i<5; i=i+1) begin
		indata_valid = 1;
		in_data = pack5(-8'sd128, -8'sd128, -8'sd128, -8'sd128, -8'sd128);
		#10; //one cycle per row
	end

	in_data = 0;
	indata_valid = 0;
	
	#10;
	$display("----------------------------------------");
	$display("[%0t] Kernel Loaded : Now uploading Image pixel All 255",$time);
	$display("255, 255, 255, 255, 255");
	$display("255, 255, 255, 255, 255");
	$display("255, 255, 255, 255, 255");
	$display("255, 255, 255, 255, 255");
	$display("255, 255, 255, 255, 255");

	image_in = 1;
	#5;
	for(i=0; i<5; i=i+1) begin
		indata_valid = 1;
		in_data = pack5(8'd255, 8'd255, 8'd255, 8'd255, 8'd255);
		#10; //one cycle per row
	end
	image_in = 0;
	indata_valid = 0;
	in_data = 40'd0;

	// Proper wait for result (no zero-time busy loop)
        wait (out_pixel_valid); // wait until DUT asserts valid
	indata_valid = 0;
	in_data = 0;
	$display("[%0t] -- Result generated, Calculation = -25*255*128 = -816000, Expected = 0, OUT PIXEL = %0d", $time, out_pixel);

	if (out_pixel == 8'd0) begin
    		$display("[%0t] Test Passed", $time);
    		test_passed = test_passed + 1;
	end 
	else begin
    		$display("[%0t] Test Failed", $time);
	end

        #20;


	$display("----------------------------------------------------------------------------------------------------");
	$display("[%0t] Uploading Kernel 3 : Mode - 0001 Only Shift by 6",$time);

	$display("60,   0, 60,   0, 60");
	$display(" 0, -64,  0, -64,  0");
	$display(" 0,   0, 64,   0,  0");
	$display(" 0, -64,  0, -64,  0");
	$display("60,   0, 60,   0, 60");

	#10;
	kernel_in = 1;
	mode_in = 8'b00010110;
	#10;

	kernel_in = 0;
	
	for(i=0; i<5; i=i+1) begin
		indata_valid = 1;
		case(i)
			0: in_data = pack5(8'sd60, 0, 8'sd60, 0, 8'd60);
			1: in_data = pack5(0, -8'd64, 0, -8'd64, 0);
			2: in_data = pack5(0, 0, 8'sd64, 0, 0);
			3: in_data = pack5(0, -8'd64, 0, -8'd64, 0);
			4: in_data = pack5(8'sd60, 0, 8'sd60, 0, 8'd60);
		endcase
		#10; //one cycle per row
	end

	in_data = 0;
	indata_valid = 0;
	
	#10;
	$display("----------------------------------------");
	$display("[%0t] Kernel Loaded : Now uploading Image pixel Test",$time);
	$display("0, 0, 125, 125,   0");
	$display("0, 0, 125, 125,   0");
	$display("0, 0, 125, 125,   0");
	$display("0, 0, 125, 125,   0");
	$display("0, 0, 125, 125,   0");

	image_in = 1;
	#5;
	for(i=0; i<5; i=i+1) begin
		indata_valid = 1;
		in_data = pack5(0, 0, 8'd125, 8'd125, 0);
		#10; //one cycle per row
	end
	image_in = 0;
	indata_valid = 0;
	in_data = 40'd0;

	// Proper wait for result (no zero-time busy loop)
        wait (out_pixel_valid); // wait until DUT asserts valid
	indata_valid = 0;
	in_data = 0;
	$display("[%0t] -- Result generated, Calculation = 125*(60*2-64)/(2^6) = 109.375, expected = 109 , OUT PIXEL = %0d", $time, out_pixel);

	if (out_pixel == 8'd109) begin
    		$display("[%0t] Test Passed", $time);
    		test_passed = test_passed + 1;
	end 
	else begin
    		$display("[%0t] Test Failed", $time);
	end

        #20;


	$display("----------------------------------------------------------------------------------------------------");
	$display("[%0t] Uploading Kernel With Mode - 0011 i.e. take absolute values not to divide",$time);

	$display(" 0,   0,  -1,   0,   0");
	$display(" 0,  -4,  -8,  -4,   0");
	$display("-2,  -8,  64,  -8,  -2");
	$display(" 0,  -4,  -8,  -4,   0");
	$display(" 0,   0,  -1,   0,   0");


	#10;
	kernel_in = 1;
	mode_in = 8'b00110000;
	#10;

	kernel_in = 0;
	
	for(i=0; i<5; i=i+1) begin
		indata_valid = 1;
		case(i)
        		0: in_data = pack5( 0, 0, -8'sd1, 0, 0 );
        		1: in_data = pack5( 0, -8'sd4, -8'sd8, -8'sd4, 0);
        		2: in_data = pack5(-8'sd2, -8'sd8, 8'sd64, -8'sd8, -8'sd2);
        		3: in_data = pack5( 0, -8'sd4, -8'sd8, -8'sd4, 0);
        		4: in_data = pack5( 0, 0, -8'sd1, 0, 0 );
		endcase
		#10; //one cycle per row
	end

	in_data = 0;
	indata_valid = 0;

	#10;
	$display("----------------------------------------");
	$display("[%0t] Kernel Loaded : Now uploading Image pixel Test 1",$time);
	$display("10, 10, 10, 10, 10");
	$display("10, 10, 10, 10, 10");
	$display("10, 10, 10, 10, 10");
	$display("10, 10, 10, 10, 10");
	$display("10, 10, 10, 10, 10");

	image_in = 1;
	#5;
	for(i=0; i<5; i=i+1) begin
		indata_valid = 1;
		in_data = pack5(8'd10, 8'd10, 8'd10, 8'd10, 8'd10);
		#10; //one cycle per row
	end
	image_in = 0;
	indata_valid = 0;
	in_data = 40'd0;

	// Proper wait for result (no zero-time busy loop)
        wait (out_pixel_valid); // wait until DUT asserts valid
	indata_valid = 0;
	in_data = 0;
	$display("[%0t] -- Result generated, Calculation = 100, expected = 100 , OUT PIXEL = %0d", $time, out_pixel);

	if (out_pixel == 8'd100) begin
    		$display("[%0t] Test Passed", $time);
    		test_passed = test_passed + 1;
	end 
	else begin
    		$display("[%0t] Test Failed", $time);
	end

        #20;

	#10;
	$display("----------------------------------------");
	$display("[%0t] Kernel Loaded : Now uploading Image pixel Test 2",$time);
	$display("20, 20, 20, 20, 20");
	$display("20, 20, 20, 20, 20");
	$display("20, 20, 13, 20, 20");
	$display("20, 20, 20, 20, 20");
	$display("20, 20, 20, 20, 20");


	image_in = 1;
	#5;
	for(i=0; i<5; i=i+1) begin
		indata_valid = 1;
		case(i)
        		0: in_data = pack5(8'd20, 8'd20, 8'd20, 8'd20, 8'd20);
        		1: in_data = pack5(8'd20, 8'd20, 8'd20, 8'd20, 8'd20);
        		2: in_data = pack5(8'd20, 8'd20, 8'd13, 8'd20, 8'd20);
        		3: in_data = pack5(8'd20, 8'd20, 8'd20, 8'd20, 8'd20);
        		4: in_data = pack5(8'd20, 8'd20, 8'd20, 8'd20, 8'd20);
		endcase
		#10; //one cycle per row
	end
	image_in = 0;
	indata_valid = 0;
	in_data = 40'd0;

	// Proper wait for result (no zero-time busy loop)
        wait (out_pixel_valid); // wait until DUT asserts valid
	indata_valid = 0;
	in_data = 0;
	$display("[%0t] -- Result generated, Calculation = -248, expected = 248 , OUT PIXEL = %0d", $time, out_pixel);

	if (out_pixel == 8'd248) begin
    		$display("[%0t] Test Passed", $time);
    		test_passed = test_passed + 1;
	end 
	else begin
    		$display("[%0t] Test Failed", $time);
	end

        #20;

	$display("----------------------------------------------------------------------------------------------------");
	$display("[%0t] Uploading Kernel With Mode - 0100 & shift by 0011 i.e. take absolute then divide by 2^3=8",$time);

	$display(" 0,   0,  -1,   0,   0");
	$display(" 0,  -4,  -8,  -4,   0");
	$display("-2,  -8,  64,  -8,  -2");
	$display(" 0,  -4,  -8,  -4,   0");
	$display(" 0,   0,  -1,   0,   0");


	#10;
	kernel_in = 1;
	mode_in = 8'b01000011;
	#10;

	kernel_in = 0;
	
	for(i=0; i<5; i=i+1) begin
		indata_valid = 1;
		case(i)
        		0: in_data = pack5( 0, 0, -8'sd1, 0, 0 );
        		1: in_data = pack5( 0, -8'sd4, -8'sd8, -8'sd4, 0);
        		2: in_data = pack5(-8'sd2, -8'sd8, 8'sd64, -8'sd8, -8'sd2);
        		3: in_data = pack5( 0, -8'sd4, -8'sd8, -8'sd4, 0);
        		4: in_data = pack5( 0, 0, -8'sd1, 0, 0 );
		endcase
		#10; //one cycle per row
	end

	in_data = 0;
	indata_valid = 0;

	#10;
	$display("----------------------------------------");
	$display("[%0t] Kernel Loaded : Now uploading Image pixel Test 1",$time);
	$display("10, 10, 10, 10, 10");
	$display("10, 10, 10, 10, 10");
	$display("10, 10, 10, 10, 10");
	$display("10, 10, 10, 10, 10");
	$display("10, 10, 10, 10, 10");

	image_in = 1;
	#5;
	for(i=0; i<5; i=i+1) begin
		indata_valid = 1;
		in_data = pack5(8'd10, 8'd10, 8'd10, 8'd10, 8'd10);
		#10; //one cycle per row
	end
	image_in = 0;
	indata_valid = 0;
	in_data = 40'd0;

	// Proper wait for result (no zero-time busy loop)
        wait (out_pixel_valid); // wait until DUT asserts valid
	indata_valid = 0;
	in_data = 0;
	$display("[%0t] -- Result generated, Calculation = 100/8 = 12.5, expected = 12 , OUT PIXEL = %0d", $time, out_pixel);

	if (out_pixel == 8'd12) begin
    		$display("[%0t] Test Passed", $time);
    		test_passed = test_passed + 1;
	end 
	else begin
    		$display("[%0t] Test Failed", $time);
	end

        #20;

	#10;
	$display("----------------------------------------");
	$display("[%0t] Kernel Loaded : Now uploading Image pixel Test 2",$time);
	$display("20, 20, 20, 20, 20");
	$display("20, 20, 20, 20, 20");
	$display("20, 20, 13, 20, 20");
	$display("20, 20, 20, 20, 20");
	$display("20, 20, 20, 20, 20");


	image_in = 1;
	#5;
	for(i=0; i<5; i=i+1) begin
		indata_valid = 1;
		case(i)
        		0: in_data = pack5(8'd20, 8'd20, 8'd20, 8'd20, 8'd20);
        		1: in_data = pack5(8'd20, 8'd20, 8'd20, 8'd20, 8'd20);
        		2: in_data = pack5(8'd20, 8'd20, 8'd13, 8'd20, 8'd20);
        		3: in_data = pack5(8'd20, 8'd20, 8'd20, 8'd20, 8'd20);
        		4: in_data = pack5(8'd20, 8'd20, 8'd20, 8'd20, 8'd20);
		endcase
		#10; //one cycle per row
	end
	image_in = 0;
	indata_valid = 0;
	in_data = 40'd0;

	// Proper wait for result (no zero-time busy loop)
        wait (out_pixel_valid); // wait until DUT asserts valid
	indata_valid = 0;
	in_data = 0;
	$display("[%0t] -- Result generated, Calculation = -248/8 = -31, expected = 31 , OUT PIXEL = %0d", $time, out_pixel);

	if (out_pixel == 8'd31) begin
    		$display("[%0t] Test Passed", $time);
    		test_passed = test_passed + 1;
	end 
	else begin
    		$display("[%0t] Test Failed", $time);
	end

        #20;


	$display("----------------------------------------------------------------------------------------------------");
	$display("[%0t] Uploading Kernel With Mode - 0101 i.e. clamp -ve values to 0",$time);

	$display(" 0,   0,  -1,   0,   0");
	$display(" 0,  -4,  -8,  -4,   0");
	$display("-2,  -8,  64,  -8,  -2");
	$display(" 0,  -4,  -8,  -4,   0");
	$display(" 0,   0,  -1,   0,   0");


	#10;
	kernel_in = 1;
	mode_in = 8'b01010000;
	#10;

	kernel_in = 0;
	
	for(i=0; i<5; i=i+1) begin
		indata_valid = 1;
		case(i)
        		0: in_data = pack5( 0, 0, -8'sd1, 0, 0 );
        		1: in_data = pack5( 0, -8'sd4, -8'sd8, -8'sd4, 0);
        		2: in_data = pack5(-8'sd2, -8'sd8, 8'sd64, -8'sd8, -8'sd2);
        		3: in_data = pack5( 0, -8'sd4, -8'sd8, -8'sd4, 0);
        		4: in_data = pack5( 0, 0, -8'sd1, 0, 0 );
		endcase
		#10; //one cycle per row
	end

	in_data = 0;
	indata_valid = 0;

	#10;
	$display("----------------------------------------");
	$display("[%0t] Kernel Loaded : Now uploading Image pixel Test 1",$time);
	$display("10, 10, 10, 10, 10");
	$display("10, 10, 10, 10, 10");
	$display("10, 10, 10, 10, 10");
	$display("10, 10, 10, 10, 10");
	$display("10, 10, 10, 10, 10");

	image_in = 1;
	#5;
	for(i=0; i<5; i=i+1) begin
		indata_valid = 1;
		in_data = pack5(8'd10, 8'd10, 8'd10, 8'd10, 8'd10);
		#10; //one cycle per row
	end
	image_in = 0;
	indata_valid = 0;
	in_data = 40'd0;

	// Proper wait for result (no zero-time busy loop)
        wait (out_pixel_valid); // wait until DUT asserts valid
	indata_valid = 0;
	in_data = 0;
	$display("[%0t] -- Result generated, Calculation = 100, expected = 100 , OUT PIXEL = %0d", $time, out_pixel);

	if (out_pixel == 8'd100) begin
    		$display("[%0t] Test Passed", $time);
    		test_passed = test_passed + 1;
	end 
	else begin
    		$display("[%0t] Test Failed", $time);
	end

        #20;

	#10;
	$display("----------------------------------------");
	$display("[%0t] Kernel Loaded : Now uploading Image pixel Test 2",$time);
	$display("20, 20, 20, 20, 20");
	$display("20, 20, 20, 20, 20");
	$display("20, 20, 13, 20, 20");
	$display("20, 20, 20, 20, 20");
	$display("20, 20, 20, 20, 20");


	image_in = 1;
	#5;
	for(i=0; i<5; i=i+1) begin
		indata_valid = 1;
		case(i)
        		0: in_data = pack5(8'd20, 8'd20, 8'd20, 8'd20, 8'd20);
        		1: in_data = pack5(8'd20, 8'd20, 8'd20, 8'd20, 8'd20);
        		2: in_data = pack5(8'd20, 8'd20, 8'd13, 8'd20, 8'd20);
        		3: in_data = pack5(8'd20, 8'd20, 8'd20, 8'd20, 8'd20);
        		4: in_data = pack5(8'd20, 8'd20, 8'd20, 8'd20, 8'd20);
		endcase
		#10; //one cycle per row
	end
	image_in = 0;
	indata_valid = 0;
	in_data = 40'd0;

	// Proper wait for result (no zero-time busy loop)
        wait (out_pixel_valid); // wait until DUT asserts valid
	indata_valid = 0;
	in_data = 0;
	$display("[%0t] -- Result generated, Calculation = -248, expected = 0 , OUT PIXEL = %0d", $time, out_pixel);

	if (out_pixel == 8'd0) begin
    		$display("[%0t] Test Passed", $time);
    		test_passed = test_passed + 1;
	end 
	else begin
    		$display("[%0t] Test Failed", $time);
	end

        #20;

	$display("----------------------------------------------------------------------------------------------------");
	$display("[%0t] Uploading Kernel With Mode - 0110 & shift by 0011 i.e. clamp negative values to 0 then divide by 2^3 = 8",$time);

	$display(" 0,   0,  -1,   0,   0");
	$display(" 0,  -4,  -8,  -4,   0");
	$display("-2,  -8,  64,  -8,  -2");
	$display(" 0,  -4,  -8,  -4,   0");
	$display(" 0,   0,  -1,   0,   0");


	#10;
	kernel_in = 1;
	mode_in = 8'b01100011;
	#10;

	kernel_in = 0;
	
	for(i=0; i<5; i=i+1) begin
		indata_valid = 1;
		case(i)
        		0: in_data = pack5( 0, 0, -8'sd1, 0, 0 );
        		1: in_data = pack5( 0, -8'sd4, -8'sd8, -8'sd4, 0);
        		2: in_data = pack5(-8'sd2, -8'sd8, 8'sd64, -8'sd8, -8'sd2);
        		3: in_data = pack5( 0, -8'sd4, -8'sd8, -8'sd4, 0);
        		4: in_data = pack5( 0, 0, -8'sd1, 0, 0 );
		endcase
		#10; //one cycle per row
	end

	in_data = 0;
	indata_valid = 0;

	#10;
	$display("----------------------------------------");
	$display("[%0t] Kernel Loaded : Now uploading Image pixel Test 1",$time);
	$display("10, 10, 10, 10, 10");
	$display("10, 10, 10, 10, 10");
	$display("10, 10, 10, 10, 10");
	$display("10, 10, 10, 10, 10");
	$display("10, 10, 10, 10, 10");

	image_in = 1;
	#5;
	for(i=0; i<5; i=i+1) begin
		indata_valid = 1;
		in_data = pack5(8'd10, 8'd10, 8'd10, 8'd10, 8'd10);
		#10; //one cycle per row
	end
	image_in = 0;
	indata_valid = 0;
	in_data = 40'd0;

	// Proper wait for result (no zero-time busy loop)
        wait (out_pixel_valid); // wait until DUT asserts valid
	indata_valid = 0;
	in_data = 0;
	$display("[%0t] -- Result generated, Calculation = 100/8 = 12.5, expected = 12 , OUT PIXEL = %0d", $time, out_pixel);

	if (out_pixel == 8'd12) begin
    		$display("[%0t] Test Passed", $time);
    		test_passed = test_passed + 1;
	end 
	else begin
    		$display("[%0t] Test Failed", $time);
	end

        #20;

	#10;
	$display("----------------------------------------");
	$display("[%0t] Kernel Loaded : Now uploading Image pixel Test 2",$time);
	$display("20, 20, 20, 20, 20");
	$display("20, 20, 20, 20, 20");
	$display("20, 20, 13, 20, 20");
	$display("20, 20, 20, 20, 20");
	$display("20, 20, 20, 20, 20");


	image_in = 1;
	#5;
	for(i=0; i<5; i=i+1) begin
		indata_valid = 1;
		case(i)
        		0: in_data = pack5(8'd20, 8'd20, 8'd20, 8'd20, 8'd20);
        		1: in_data = pack5(8'd20, 8'd20, 8'd20, 8'd20, 8'd20);
        		2: in_data = pack5(8'd20, 8'd20, 8'd13, 8'd20, 8'd20);
        		3: in_data = pack5(8'd20, 8'd20, 8'd20, 8'd20, 8'd20);
        		4: in_data = pack5(8'd20, 8'd20, 8'd20, 8'd20, 8'd20);
		endcase
		#10; //one cycle per row
	end
	image_in = 0;
	indata_valid = 0;
	in_data = 40'd0;

	// Proper wait for result (no zero-time busy loop)
        wait (out_pixel_valid); // wait until DUT asserts valid
	indata_valid = 0;
	in_data = 0;
	$display("[%0t] -- Result generated, Calculation = -248, expected = 0 , OUT PIXEL = %0d", $time, out_pixel);

	if (out_pixel == 8'd0) begin
    		$display("[%0t] Test Passed", $time);
    		test_passed = test_passed + 1;
	end 
	else begin
    		$display("[%0t] Test Failed", $time);
	end

        #20;

	$display("----------------------------------------------------------------------------------------------------");
	$display("[%0t] -- Total Test done   = 11", $time);
	$display("[%0t] -- Test Passed       = %0d", $time, test_passed);
	$display("[%0t] -- Test Failed       = %0d", $time, 11 - test_passed);
	$display("----------------------------------------------------------------------------------------------------");



        $finish;
    end


endmodule
