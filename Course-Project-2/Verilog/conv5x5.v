// conv5x5_verilog.v
// - Kernel load: kernel_in + indata_valid => accepts one 40-bit row per cycle (5 rows => full 5x5 kernel)
// - Image input: in_image + indata_valid => accepts one 40-bit group per cycle (5 pixels packed as bytes)
// - Processes the 8-stage sequence described and produces out_pixel at the end.

module conv5x5 (
    input  wire         CLK,
    input  wire         RST,            
    input  wire         start,          // when asserted moves FSM from idle -> start
    input  wire         kernel_in,      // when high + indata_valid: load kernel rows (40-bit)
    input  wire [7:0]   mode_in,
    input  wire         image_in,       // when high + indata_valid: stream image data (40-bit)
    input  wire         indata_valid,   // input data valid for either kernel_in or in_image
    input  wire [39:0]  in_data,        // 5 bytes packed
    output reg          out_pixel_valid,
    output reg  [7:0]  out_pixel       // final result
);
	// FSM state encodings
	parameter ST_RESET            = 4'd0;
	parameter ST_IDLE             = 4'd1;
	parameter ST_WAIT_DATA_IN     = 4'd2;
	parameter ST_KERNEL1          = 4'd3;
	parameter ST_KERNEL2          = 4'd4;
	parameter ST_KERNEL3          = 4'd5;
	parameter ST_KERNEL4          = 4'd6;
	parameter ST_KERNEL5          = 4'd7;
	parameter ST_STAGE1           = 4'd8;
	parameter ST_STAGE2           = 4'd9;
	parameter ST_STAGE3           = 4'd10;
	parameter ST_STAGE4           = 4'd11;
	parameter ST_STAGE5           = 4'd12;
	parameter ST_STAGE6           = 4'd13;
	parameter ST_STAGE7           = 4'd14;
	parameter ST_STAGE8           = 4'd15;

	integer i;

	// State registers
	reg [3:0] state, next_state;
	
	reg signed [7:0] K [24:0];
	reg signed [16:0] R1 [4:0];
	reg signed [18:0] R2 [4:0];
	reg signed [23:0] R3;

	reg [7:0] mode_reg;


  	// Helper: load 5 bytes from in_data into 5 variables of B

	wire [7:0] B [4:0];

	genvar j;
	generate
    		for (j = 0; j < 5; j = j + 1) begin : EXT
        		assign B[j] = in_data[j*8 +: 8];
   		end
	endgenerate

	
	
	//Multiplier elements
    	reg signed [16:0] M [4:0];

	//Addition elements
	reg signed [18:0] Add_result;
	reg signed [23:0] Add_result_final;
	

	// Sequential state update
	always @(posedge CLK or posedge RST) begin
		if (RST)
        		state <= ST_RESET;
    		else
        		state <= next_state;
	end

	// Next state logic
	always @(negedge CLK) begin
    		next_state = state;
    		case (state)
        		ST_RESET: begin
				next_state = ST_IDLE;
        		end

        		ST_IDLE: begin
            			if (start)
                			next_state = ST_WAIT_DATA_IN;
				else 
					next_state = ST_IDLE;
        		end

			ST_WAIT_DATA_IN: begin
				if (kernel_in)
					next_state = ST_KERNEL1;
				else if (image_in)
					next_state = ST_STAGE1;
				else
					next_state = ST_WAIT_DATA_IN;
			end
			
			ST_KERNEL1: begin
				next_state = ST_KERNEL2;
			end

			ST_KERNEL2: begin
                                next_state = ST_KERNEL3;
                        end

			ST_KERNEL3: begin
                                next_state = ST_KERNEL4;
                        end

			ST_KERNEL4: begin
                                next_state = ST_KERNEL5;
                        end

			ST_KERNEL5: begin
                                next_state = ST_WAIT_DATA_IN;
                        end
			

			ST_STAGE1: begin
				next_state = ST_STAGE2;
			end

			ST_STAGE2: begin
				next_state = ST_STAGE3;
			end

			ST_STAGE3: begin
				next_state = ST_STAGE4;
			end

			ST_STAGE4: begin
				next_state = ST_STAGE5;
			end

			ST_STAGE5: begin
				next_state = ST_STAGE6;
			end

			ST_STAGE6: begin
				next_state = ST_STAGE7;
			end

			ST_STAGE7: begin
				next_state = ST_STAGE8;
			end

			ST_STAGE8: begin
				next_state = ST_WAIT_DATA_IN;
			end

			default: begin
				next_state = ST_RESET;
			end

		endcase
	end

	// -----------------------------------------------------------------------------
	// What the FSM is doing as positive edge of clock
	// -----------------------------------------------------------------------------
	always @(posedge CLK) begin
		out_pixel_valid <= 1'b0;
		case (next_state)
			
			ST_RESET: begin
			end

			ST_IDLE: begin
			end

			ST_WAIT_DATA_IN: begin
			end
			
			ST_KERNEL1: begin
			end

			ST_KERNEL2: begin
			end

			ST_KERNEL3: begin
			end

			ST_KERNEL4: begin
			end

			ST_KERNEL5: begin
			end

			ST_STAGE1: begin
				for (i = 0; i < 5; i = i+1) M[i] <= $signed({1'b0, B[i]})*K[i]; // Multiplying the first 5 pixels with respective kernel elements
			end

			ST_STAGE2: begin
				Add_result <= R1[0] + R1[1] + R1[2] + R1[3] + R1[4];	// Adding the 5 product terms from prev stage (first 5 pixels)
				for (i = 0; i < 5; i = i+1) M[i] <= $signed({1'b0, B[i]})*K[i+5];	// Multiplying the next 5 pixels with respective kernel elements
			end

			ST_STAGE3: begin
				Add_result <= R1[0] + R1[1] + R1[2] + R1[3] + R1[4]; // same logic for following stages, next 5 kernel elements, happens only at the start
				for (i = 0; i < 5; i = i+1) M[i] <= $signed({1'b0, B[i]})*K[i+10];
			end

			ST_STAGE4: begin
				Add_result <= R1[0] + R1[1] + R1[2] + R1[3] + R1[4];
				for (i = 0; i < 5; i = i+1) M[i] <= $signed({1'b0, B[i]})*K[i+15];
			end

			ST_STAGE5: begin
				Add_result <= R1[0] + R1[1] + R1[2] + R1[3] + R1[4];
				for (i = 0; i < 5; i = i+1) M[i] <= $signed({1'b0, B[i]})*K[i+20];
			end

			ST_STAGE6: begin
				Add_result <= R1[0] + R1[1] + R1[2] + R1[3] + R1[4];
			end

			ST_STAGE7: begin
				Add_result_final <= R2[0] + R2[1] + R2[2] + R2[3] + R2[4]; // Final sum of all 25 products
			end

			ST_STAGE8: begin
			    if (R3 > 255) begin 		// Clamping the output to (0-255)
				out_pixel    <= 8'hFF;
			    end
			    else if (R3 < 0) begin
				out_pixel    <= 8'h00;
			    end
			    else begin
				out_pixel    <= R3[7:0];
			    end

			    out_pixel_valid <= 1'b1;
			end	

			default: begin
			end

		endcase
	end

	//---------------------------------------------------------------------
	// What to do at negative edge of CLK
	//---------------------------------------------------------------------

	always @(negedge CLK) begin

		
		case (state)
			
			ST_RESET: begin
				// resetting used registers
            			for (i = 0; i < 25; i = i+1) K[i] <= 8'd0;
				for (i = 0; i < 5; i = i+1) R1[i] <= 17'd0;
				for (i = 0; i < 5; i = i+1) R2[i] <= 19'd0;
				R3 <= 24'd0;
				mode_reg <= 0;

			end

			ST_IDLE: begin
			end

			ST_WAIT_DATA_IN: begin
			end

			ST_KERNEL1: begin
				for (i = 0; i < 5; i = i+1) K[i] <= B[i]; //loading first 5 kernel vals
				mode_reg <= mode_in; // picking out the output decode mode at the beginning itself, for more details see report!!
			end

			ST_KERNEL2: begin
                                for (i = 0; i < 5; i = i+1) K[i+5] <= B[i]; // loading the next 5 elements of the kernel
                        end

			ST_KERNEL3: begin
                                for (i = 0; i < 5; i = i+1) K[i+10] <= B[i];
                        end

			ST_KERNEL4: begin
                                for (i = 0; i < 5; i = i+1) K[i+15] <= B[i];
                        end

			ST_KERNEL5: begin
                                for (i = 0; i < 5; i = i+1) K[i+20] <= B[i];
                        end

			ST_STAGE1: begin
				for (i = 0; i < 5; i = i+1) R1[i] <= M[i];
			end

			ST_STAGE2: begin
				for (i = 0; i < 5; i = i+1) R1[i] <= M[i];
				R2[0] <= Add_result;

			end

			ST_STAGE3: begin
				for (i = 0; i < 5; i = i+1) R1[i] <= M[i];
				R2[1] <= Add_result;

			end

			ST_STAGE4: begin
				for (i = 0; i < 5; i = i+1) R1[i] <= M[i];
				R2[2] <= Add_result;

			end

			ST_STAGE5: begin
				for (i = 0; i < 5; i = i+1) R1[i] <= M[i];
				R2[3] <= Add_result;
			end

			ST_STAGE6: begin
				R2[4] <= Add_result;
			end

			ST_STAGE7: begin
			    case(mode_reg[7:4])
				 // 0: raw (no scaling)
				 4'd0: R3 <= Add_result_final;
	
				 // 1: logical right shift (unsigned)
				 4'd1: R3 <= Add_result_final >>> mode_reg[3:0];
	
				 // 2: arithmetic right shift (signed)
				 4'd2: R3 <= $signed(Add_result_final) >>> mode_reg[3:0];
	
				 // 3: absolute magnitude
				 4'd3: R3 <= (Add_result_final < 0) ? -Add_result_final : Add_result_final;
	
				 // 4: absolute + shift
				 4'd4: R3 <= ((Add_result_final < 0) ? -Add_result_final : Add_result_final)
						   >>> mode_reg[3:0];
	
				 // 5: ReLU (negative → 0)
				 4'd5: R3 <= (Add_result_final < 0) ? 0 : Add_result_final;
	
				 // 6: ReLU + shift
				 4'd6: R3 <= ((Add_result_final < 0) ? 0 : Add_result_final)
						   >>> mode_reg[3:0];
				 default: R3 <= Add_result_final;
			    endcase
			end

			ST_STAGE8: begin	
			end

			default: begin
			end

		endcase



	end

endmodule
