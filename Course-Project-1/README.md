<h1 align="center">Standard Cell Design and Characterization in SKY130</h1>

<p align="center">
  Course project for EE671 (VLSI Design), IIT Bombay, Autumn 2025
</p>

<p align="center">
  <img src="https://raw.githubusercontent.com/Yaswanth2747/vlsi-design/main/Course-Project-1/dff.png" alt="D flip flop layout in Magic" width="850">
</p>

<p align="center">
  <em>D flip flop layout in Magic, 36.18 × 3.56 µm</em>
</p>

<p align="center">
  <b>SKY130</b> &nbsp;|&nbsp; <b>3 cells</b> &nbsp;|&nbsp; <b>22 transistor flip flop</b> &nbsp;|&nbsp; <b>154 ps clock to Q</b> &nbsp;|&nbsp; <b>DRC clean</b>
</p>

## Overview

We designed three standard cells in the open source SKY130 process: an inverter, a three input NOR with one inverted input (NOR3B), and a negative edge triggered D flip flop. Each one was drawn in Magic, extracted with parasitics, and characterized in NGSpice at 1.8 V and 27 °C.

NOR3B inverts input A before the NOR, so its output is high only when A is 1 and both B and C are 0.

The flip flop is a master and slave pair built from transmission gates, with a local inverter for the clock.

## Results

<table align="center">
  <tr><th>Cell</th><th>Transistors</th><th>Size (µm)</th><th>Rise delay (ps)</th><th>Fall delay (ps)</th></tr>
  <tr><td>Inverter</td><td>2</td><td>1.83 × 2.72</td><td>74.6</td><td>83.5</td></tr>
  <tr><td>NOR3B, from A</td><td rowspan="3">10</td><td rowspan="3">9.45 × 2.72</td><td>126.6</td><td>143.1</td></tr>
  <tr><td>NOR3B, from B</td><td>180.2</td><td>218.8</td></tr>
  <tr><td>NOR3B, from C</td><td>168.2</td><td>194.9</td></tr>
  <tr><td>D flip flop, clock to Q</td><td>22</td><td>36.18 × 3.56</td><td>154</td><td>133</td></tr>
</table>

All delays are for a 100 ps input slew and a 10 fF load. We characterized each cell for slews from 10 ps to 1 ns and loads from 0.5 fF to 100 fF.

### Flip flop setup and hold

With 10 ps slew on both data and clock:

* Setup time: 210 ps (rise), 81 ps (fall)
* Hold time: 15 ps (rise), 5 ps (fall)

## Transistor sizing

All transistors have a length of 0.15 µm.

* Inverter: PMOS 1.26 µm, NMOS 0.42 µm
* NOR3B: 2.52 µm for the two series PMOS, 0.63 µm for the NAND stage PMOS, 1.26 µm for the output PMOS, and 0.42 µm for every NMOS
* D flip flop: 1.05 µm for every PMOS, 0.42 µm for every NMOS

## Verification

* All three layouts are DRC clean in Magic
* In LVS, the devices and nets of all three cells match the schematic. The tool still reports property errors, which we did not resolve.
* The Verilog models were checked in Icarus Verilog

## Known limitations

* The flip flop is taller than the other two cells, so they cannot share a placement row as they are
* The flip flop's bulk connections were changed to get LVS to match

## Tools

Magic, NGSpice, Icarus Verilog and the SKY130 PDK

## Team

* B Yaswanth Ram Kumar
* Jaswin Reddy Mandavyapuram
* Prathmesh Santhosh Baral
* Kollapudi Jithin

Guide: Prof. Laxmeesha Somappa, Department of Electrical Engineering, IIT Bombay
