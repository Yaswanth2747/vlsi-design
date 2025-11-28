`timescale 1ns/1ps

module conv5x5_img_TB;

     reg CLK;
    reg RST;
    reg start;
    reg kernel_in;
    reg [7:0] mode_in;
    reg image_in;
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
        $dumpfile("conv5x5_img_TB.vcd");
        $dumpvars(0, conv5x5_img_TB);
    end

    // helper: present one 40-bit word = {b4,b3,b2,b1,b0}
    function [199:0] pack5;
        input [7:0] b0, b1, b2, b3, b4;
        begin
            pack5 = {b4, b3, b2, b1, b0};
        end
    endfunction


	parameter col_width = 450;
	parameter row_width = 450;

	reg [7:0] image_mem [0:col_width*row_width-1];

	reg signed [7:0] Kernel_mem [0:25];

	function [7:0] get_pixel;
                input integer x;
                input integer y;

                begin
                        if((x>=0 && x < row_width) && ( y>=0 && y < col_width))
                                get_pixel = image_mem[ y + x*col_width];
                        else
                                get_pixel = 8'd0; //return 0
                end
        endfunction


    integer i, j, k, l, addr;
    reg [39:0] tmp_pack; // helper pack for streaming
    reg [7:0] pixel_temp;

    // file pointer for output pixels
    integer fp;

    initial begin

	    //--------------------------------------------------
	    //Read kernel from hex file
	    //--------------------------------------------------

	    $readmemh("Kernel.hex", Kernel_mem);

	    //--------------------------------------------------
	    // Read Image pixel from hex file
	    //--------------------------------------------------

	    $readmemh("input.hex" ,image_mem);

	    //--------------------------------------------------
	    // Write output hex file from generated pixels
	    //--------------------------------------------------
	    fp = $fopen("output.hex", "w");
	    if (fp == 0) begin
		    $display("ERROR: Unable to open img_new.hex for writing!");
		    $finish;
 	    end

	    //initiate signals

	    RST = 0;
	    start = 0;
	    kernel_in = 0;
	    image_in = 0;
	    in_data = 0;
	    indata_valid = 0;
	    mode_in = 0;

	    #10;
	    RST = 1;
	    #10;
	    RST = 0;

	    // start the chip
	    #10;
	    start = 1;
	    #10;
	    start = 0;
	    

	    //-------------------------------------------------------------------
	    //Start Kernel Load
	    //-------------------------------------------------------------------

	    #10;
	    kernel_in = 1;
	    mode_in = Kernel_mem[0];
	    #10;
	    kernel_in = 0;
	    for(i=0; i<5; i=i+1) begin
		indata_valid = 1;
		in_data = pack5(Kernel_mem[i*5+1], Kernel_mem[i*5+2], Kernel_mem[i*5+3], Kernel_mem[i*5+4], Kernel_mem[i*5+5]);
		 
		#10; //one cycle per row
	    end
	    indata_valid = 0;
	    mode_in = 0;
	    in_data = 0;

	    $display("[%0t] -- Kernel loaded.", $time);	
		

        #20;
        $display("[%0t] -- Now reading image hex and streaming.", $time);

        // Quick display of first few pixels (optional)
        $display("First 8 pixels from image_mem:");
        for (i = 0; i < 8; i = i + 1)
            $display(" image_mem[%0d] = %0d (0x%02h)", i, image_mem[i], image_mem[i]);


        // Loading each pixel one by one
	
	for(i=0; i<row_width; i=i+1) begin
		for(j=0; j<col_width; j = j + 1) begin
			image_in = 1;
			#5;
			for(k=-2; k<3; k=k+1) begin
				indata_valid = 1;
				in_data = pack5( get_pixel(i+k, j-2), get_pixel(i+k, j-1), get_pixel(i+k, j), get_pixel(i+k, j+1), get_pixel(i+k, j+2));
				#10;
			end
			image_in = 0;

			wait(out_pixel_valid);
			$fwrite(fp, "%06h\n", out_pixel);  // Writing hex (6 hex digit) per line
			indata_valid = 0;
			in_data = 0;
			// Comment the below line for not overflowing terminal, this is only for debugging
			$display("[%0t] Pixel number [%0d, %0d] Generated : %0h", $time, i, j, out_pixel);

			#10;
		end
	end

        $display("[%0t] -- All done. Closing file and finishing test.", $time);

        // close file and finish
        $fclose(fp);
        #20;
        $finish;
    end

endmodule
