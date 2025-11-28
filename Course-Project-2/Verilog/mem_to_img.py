# mem_to_img.py
# Convert memory hex file back to PNG image
# Usage: python3 mem_to_img.py <output.hex> <input.mem.dim>

import sys
from PIL import Image

def read_dim(dim_file):
    with open(dim_file, 'r') as f:
        w, h = map(int, f.read().split())
    return w, h

def read_pixels(hex_file):
    pixels = []
    with open(hex_file, 'r') as f:
        for line in f:
            line = line.strip()
            if not line:
                continue
            px = int(line, 16) & 0xFF     # final 8-bit pixel
            pixels.append(px)
    return pixels

def main():
    if len(sys.argv) != 3:
        print("Usage: python3 mem_to_img.py <output.hex> <input.mem.dim>")
        sys.exit(1)

    hex_file = sys.argv[1]
    dim_file = sys.argv[2]

    width, height = read_dim(dim_file)

    pixels = read_pixels(hex_file)

    if len(pixels) != width * height:
        raise ValueError(f"Pixel count mismatch: {len(pixels)} vs expected {width*height}")

    img = Image.new("L", (width, height))
    img.putdata(pixels)
    out = hex_file.replace(".hex", ".png")
    img.save(out)
    print(f"Saved: {out}")

if __name__ == "__main__":
    main()
