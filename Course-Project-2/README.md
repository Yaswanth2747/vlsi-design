<h1 align="center">RTL-to-GDSII Design of a Streaming 5×5 Convolution Engine</h1>

<p align="center">
  Course project for EE671 (VLSI Design), IIT Bombay, Autumn 2025
</p>

<p align="center">
  <img src="Physical_Verification/layout_pnr_innovus.png" alt="Final layout in Innovus" width="650">
</p>

<p align="center">
  <em>Final routed layout in Innovus, about 157 × 156 µm</em>
</p>

<p align="center">
  <b>65 nm</b> &nbsp;|&nbsp; <b>100 MHz</b> &nbsp;|&nbsp; <b>12,931 µm²</b> &nbsp;|&nbsp; <b>2.17 mW</b> &nbsp;|&nbsp; <b>0 DRC violations</b>
</p>

## Overview

This is a 5×5 convolution engine in Verilog, taken from RTL through synthesis in Cadence Genus and place and route in Cadence Innovus. The kernel is programmable, so the same hardware can blur, sharpen, emboss or detect edges.

Data comes in as 40 bit packets, five 8 bit values at a time. An FSM runs each 5×5 window through eight multiply and accumulate stages, and each output pixel takes 9 clock cycles.

We tested it on real images. A Python script converts a PNG to hex, the testbench feeds it to the design, and a second script turns the output back into a PNG.

## Results

Post route numbers from Innovus:

* Technology: 65 nm
* Clock: 100 MHz (10 ns period)
* Worst setup slack: 1.521 ns, no violating paths (worst case corner)
* Worst hold slack: 0.000 ns, no violating paths (best case corner)
* Cell area: 12,931 µm² (3,108 cells, without fillers)
* Placement density: 79.67%
* Total power: 2.17 mW at 1.1 V (internal 1.34, switching 0.35, leakage 0.48)
* DRC, antenna and connectivity: 0 violations

Power assumes a default activity of 0.2. Timing was run with SI analysis off and low effort RC extraction, so these are not signoff numbers.

The first layout had a few hold violations and one via DRC violation. We cleared them with `ecoRoute` and post route `optDesign`.

## Verification

All 11 functional tests pass on the RTL, the synthesized netlist and the post route netlist.

<p align="center">
  <img src="Verilog/input.png" alt="Input image" width="300">
  &nbsp;&nbsp;
  <img src="Verilog/output.png" alt="Output image" width="300">
</p>

<p align="center">
  <em>Input (left) and output (right)</em>
</p>

## Repository layout

* `Verilog/` has the RTL, both testbenches and the image conversion scripts
* `Synthesis/` has the Genus netlist, the area, power and timing reports, and the gate level simulation log
* `Physical_Design/` has the post route netlist and the timing, area and power reports
* `Physical_Verification/` has the layout image and the DRC, antenna, geometry and connectivity reports

The design itself is in `Verilog/conv5x5.v`, so start there.

## Running the simulation

You need Python 3.9 or later, Pillow and Icarus Verilog.

```bash
pip install pillow
cd Verilog
./autorun.sh
```

This converts `input.png`, sets the image dimensions in the testbench, runs the simulation and writes `output.png`. To try another image, replace `input.png`. The kernels and output modes are in `img_to_mem.py`.

To run the steps by hand, convert the image first:

```bash
python3 img_to_mem.py input.png input.mem
mv input.mem input.hex
```

Set the image dimensions in `conv5x5_image_TB.v` to match `input.mem.dim`, then:

```bash
iverilog -o aout conv5x5.v conv5x5_image_TB.v
vvp aout
python3 mem_to_img.py output.hex input.mem.dim
```

## Design flow

1. Wrote the RTL and checked it on images in Icarus Verilog
2. Synthesized it in Genus and simulated the gate level netlist
3. Did placement, clock tree synthesis and routing in Innovus
4. Fixed the remaining hold and DRC violations on the routed design
5. Ran DRC, antenna and connectivity checks in Innovus
6. Simulated the post route netlist

## Team

* B Yaswanth Ram Kumar
* Prathmesh Santhosh Baral
* Jaswin Reddy Mandavyapuram
* Kollapudi Jithin

Guide: Prof. Laxmeesha Somappa, Department of Electrical Engineering, IIT Bombay
