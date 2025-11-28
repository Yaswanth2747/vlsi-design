# img_to_mem.py
# Converts:
#   input.png → input.mem (1 byte per line)
#   input.mem.dim
# Also generates:
#   Kernel.hex in THIS FORMAT:
#   Line 1  : chip_mode (8-bit hex)
#   Line 2-26 : 25 signed 8-bit kernel coeffs (one per line)
# Image is ALSO overwritten as grayscale.

# --------------------------------------------------------------------
# CHIP MODE functional table
# --------------------------------------------------------------------
# chip_mode is an 8-bit value:
#      [7:4]  → mode selector
#      [3:0]  → right-shift amount (0–15)
#
# The HDL behaves exactly as follows:
#
#   mode = mode_reg[7:4]
#   shift = mode_reg[3:0]
#
#   case(mode)
#
#   0 : RAW output (no absolute, no ReLU)
#       R3_full = Add_result_final
#
#   1 : Unsigned right-shift
#       R3_full = Add_result_final >>> shift
#       (logical shift → fills with zeros)
#
#   2 : Signed right-shift
#       R3_full = (signed)Add_result_final >>> shift
#       (arithmetic shift → preserves sign)
#
#   3 : ABSOLUTE magnitude
#       R3_full = abs(Add_result_final)
#
#   4 : ABSOLUTE magnitude + right shift
#       R3_full = abs(Add_result_final) >>> shift
#
#   5 : ReLU (negative → 0)
#       R3_full = max(Add_result_final, 0)
#
#   6 : ReLU + right shift
#       R3_full = max(Add_result_final, 0) >>> shift
#
#   default:
#       R3_full = Add_result_final
#
# After this, hardware performs SATURATION to 0..255:
#       if R3_full > 255 → output = 255
#       if R3_full <   0 → output = 0
#       else → output = R3_full[7:0]
#
# --------------------------------------------------------------------
# EXAMPLES:
#
#   chip_mode = 0x30   → mode=3 (ABS),       shift=0     → abs()
#   chip_mode = 0x18   → mode=1 (unsigned),  shift=8     → >>>8
#   chip_mode = 0x12   → mode=1 (unsigned),  shift=2     → blur/sharpen scaling
#   chip_mode = 0x52   → mode=5 (ReLU),      shift=2     → ReLU + divide by 4
#
# --------------------------------------------------------------------



# Edge detection kernel
kernel_5x5 = [
    [ 0,  0, -1,  0,  0],
    [ 0,  0, -1,  0,  0],
    [-1, -1,  8, -1, -1],
    [ 0,  0, -1,  0,  0],
    [ 0,  0, -1,  0,  0]
]
chip_mode = 0x30   # abs
# ----------------------------------------------------------

# Box Blur
# kernel_5x5 = [
#     [1, 1, 3, 1, 1],
#     [1, 1, 1, 1, 1],
#     [3, 1, 1, 1, 3],
#     [1, 1, 1, 1, 1],
#     [1, 1, 3, 1, 1]
# ]
# chip_mode = 0x25   # arithmetic >>5   (divide by 32 approx)
# ----------------------------------------------------------

# Sharpener
# kernel_5x5 = [
#     [ 0,  0, -1,  0,  0],
#     [ 0,  -1, -2,  -1,  0],
#     [-1, -2,  20, -2, -1],
#     [ 0,  -1, -2,  -1,  0],
#     [ 0,  0, -1,  0,  0]
# ] 
# chip_mode = 0x22
# ----------------------------------------------------------

# Gaussian blur kernel
# kernel_5x5 = [
#     [1,  14,  20,  14,  1],
#     [14, 16, 26, 16,  14],
#     [20, 26, 20, 26, 20],
#     [14, 16, 26, 16,  14],
#     [1,  14,  20,  14,  1]
# ]
# chip_mode = 0x18    # abs + shift 8

# ----------------------------------------------------------

# Emboss Vertical
# kernel_5x5 = [
#     [-1, -1,  0,  1,  1],
#     [-1, -1,  0,  1,  1],
#     [-1, -1,  0,  1,  1],
#     [-1, -1,  0,  1,  1],
#     [-1, -1,  0,  1,  1]
# ]
# chip_mode = 0x30    # ABS
# ----------------------------------------------------------

# Emboss Diagonal
# kernel_5x5 = [
#     [-1, -1,  -1,  1,  1],
#     [-1, -1,  -1,  1,  1],
#     [-1, -1,  0,  1,  1],
#     [-1, -1,  1,  1,  1],
#     [-1, -1,  1,  1,  1]
# ]
# chip_mode = 0x30    # ABS
# ----------------------------------------------------------

from PIL import Image
import sys

if len(sys.argv) != 3:
    print("Usage: python3 img_to_mem.py <input.png> <output.mem>")
    sys.exit(1)

infile = sys.argv[1]
outmem = sys.argv[2]
dimfile = outmem + ".dim"
kernel_file = "Kernel.hex"

# ----------------------------------------------------------
# LOAD IMAGE + CONVERT TO GRAYSCALE + OVERWRITE ORIGINAL
# ----------------------------------------------------------
try:
    im = Image.open(infile).convert("L")
except Exception as e:
    print("Error loading image:", e)
    sys.exit(1)

# Overwrite original PNG as grayscale
im.save(infile)

w, h = im.size
print(f"Loaded + converted '{infile}' to grayscale. Size: {w} x {h}")

pixels = list(im.getdata())

# ----------------------------------------------------------
# WRITE input.mem
# ----------------------------------------------------------
with open(outmem, "w") as f:
    for p in pixels:
        f.write("{:02x}\n".format(p & 0xFF))

# ----------------------------------------------------------
# WRITE input.mem.dim
# ----------------------------------------------------------
with open(dimfile, "w") as f:
    f.write(f"{w} {h}\n")

print(f"Generated:")
print(f"  {outmem}")
print(f"  {dimfile} (width={w}, height={h})")

# ----------------------------------------------------------
# WRITE Kernel.hex
# ----------------------------------------------------------
with open(kernel_file, "w") as f:

    # Line 1: chip mode
    f.write("{:02x}\n".format(chip_mode & 0xFF))

    # Lines 2–26: kernel values
    for row in kernel_5x5:
        for coeff in row:
            f.write("{:02x}\n".format(coeff & 0xFF))

print("Generated:")
print(f"  {kernel_file}  (chip_mode + 25 kernel entries)")
