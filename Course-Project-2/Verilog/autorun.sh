#!/bin/bash
set -e

echo "====================================="
echo " STEP 1: Convert PNG → input.mem"
echo "====================================="
python3 img_to_mem.py input.png input.mem

echo
echo "[INFO] Generated:"
echo "  - input.mem"
echo "  - input.mem.dim"

# ----------------------------
# Read width and height
# ----------------------------
WIDTH=$(awk '{print $1}' input.mem.dim)
HEIGHT=$(awk '{print $2}' input.mem.dim)

echo
echo "Image dimensions read from input.mem.dim:"
echo "  WIDTH  = $WIDTH"
echo "  HEIGHT = $HEIGHT"

# ----------------------------
# STEP 2: Rename input.mem → input.hex
# ----------------------------
echo "====================================="
echo " STEP 2: Rename input.mem → input.hex"
echo "====================================="
mv -f input.mem input.hex

echo "[INFO] input.hex ready"

# ----------------------------
# STEP 3: Patch TB parameters
# ----------------------------
echo
echo "====================================="
echo " STEP 3: Updating testbench parameters"
echo "====================================="

# Replace col_width and row_width lines in tb_conv5x5.v
sed -i "s/parameter col_width = .*/parameter col_width = $WIDTH;/" conv5x5_image_TB.v
sed -i "s/parameter row_width = .*/parameter row_width = $HEIGHT;/" conv5x5_image_TB.v

echo "[INFO] Updated tb_conv5x5.v:"
echo "  col_width = $WIDTH"
echo "  row_width = $HEIGHT"

# ----------------------------
# STEP 4: Compile Verilog
# ----------------------------
echo
echo "====================================="
echo " STEP 4: Compile DUT + TB"
echo "====================================="
iverilog -o aout conv5x5.v conv5x5_image_TB.v
echo "[INFO] Compilation successful"

# ----------------------------
# STEP 5: Run Simulation
# ----------------------------
echo
echo "====================================="
echo " STEP 5: Run Simulation"
echo "====================================="
vvp aout
echo "[INFO] Simulation finished"
echo "Output file: output.hex"

# ----------------------------
# STEP 6: Convert HEX → PNG
# ----------------------------
echo
echo "====================================="
echo " STEP 6: Convert input_new.hex → output.png"
echo "====================================="
python3 mem_to_img.py output.hex input.mem.dim
rm input.mem.dim input.hex output.hex Kernel.hex conv5x5_img_TB.vcd

echo
echo "==================================================================================="
echo " DONE — final image written to output.png"
echo " Removed input.mem.dim input.hex output.hex Kernel.hex conv5x5_img_TB.vcd"
echo "==================================================================================="
echo " To Change the kernel, go to img_to_mem.py, it also has a few commented standard kernels "
echo "==================================================================================="

