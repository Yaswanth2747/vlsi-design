# **Multi-Mode Spatial Compute Engine — 5×5 Convolution Accelerator**

### *EE671 – VLSI Design • Course Project – 2 • IIT Bombay*

---

## **Overview**

This repository contains the complete RTL-to-GDS flow for a **5×5 Multi-Mode Spatial Compute Engine**, including:

* Synthesizable Verilog RTL
* Image-driven verification flow
* Post-synthesis simulation
* Post-route netlists and timing/power/area reports
* Physical verification (DRC, LVS-style connectivity, antenna)

The project implements a **streaming convolution accelerator** capable of serial pixel ingestion, kernel-based filtering, and image reconstruction.

---

## 📁 **Repository Structure**

```
├── Physical_Design
│   ├── Reports
│   │   ├── postCTS_hold.rpt
│   │   ├── postCTS_setup.rpt
│   │   ├── postRoute_area.rpt
│   │   ├── postRoute_hold.rpt
│   │   ├── postRoute_power.rpt
│   │   └── postRoute_setup.rpt
│   └── RTL
│       ├── conv5x5_postRoute_netlist.v
│       ├── conv5x5_TB.vcd
│       └── simulation.txt
│
├── Physical_Verification
│   ├── antenna.rpt
│   ├── connectivity.rpt
│   ├── conv5x5.conn.rpt
│   ├── conv5x5.geom.rpt
│   ├── conv5x5.verify_antenna.rpt
│   └── drc.rpt
│
├── Synthesis
│   ├── Logs
│   │   ├── area.rpt
│   │   ├── gates.rpt
│   │   ├── power.rpt
│   │   ├── summary.rpt
│   │   └── timing.rpt
│   └── RTL
│       ├── conv5x5_netlist.v
│       ├── conv5x5_TB.vcd
│       └── simulation_post_synthesis.log
│
└── Verilog
    ├── autorun.sh
    ├── conv5x5_image_TB.v
    ├── conv5x5_TB.v
    ├── conv5x5_TB.vcd
    ├── conv5x5.v
    ├── img_to_mem.py
    ├── input.png
    ├── mem_to_img.py
    ├── output.png
    ├── README
    └── run-iverilog.sh
```

---

## **Project Goal**

Design, synthesize, place-route, and verify a **hardware convolution engine** that processes streaming image pixels with a customizable 5×5 kernel.

---

## **Block Diagram**

```
      ┌──────────────┐     Streamed   ┌─────────────┐
      │ img_to_mem.py│ ─── pixels ───▶│ conv5x5 RTL │───▶ output.hex
      └──────────────┘                └─────────────┘
              ▲                                              │
              │                                              ▼
    input.png, Kernel.hex                               mem_to_img.py
                                                             │
                                                             ▼
                                                          output.png
```

---

## **Verification Flow (Image-Based)**

The Verilog testbench `conv5x5_image_TB.v` emulates a UART-like serial interface:

1. Convert PNG → mem/hex

   ```bash
   python3 img_to_mem.py input.png input.mem
   mv input.mem input.hex
   ```

2. Run simulation (RTL / synthesized / post-route)

   * RTL (Icarus):

     ```
     iverilog -o aout conv5x5.v conv5x5_image_TB.v
     vvp aout
     ```

3. Convert output.hex → PNG

   ```
   python3 mem_to_img.py output.hex input.mem.dim
   ```

---

## **One-Shot Local Simulation**

Use `autorun.sh`:

```bash
./autorun.sh
```

This performs:
✓ PNG → HEX
✓ Auto-patch TB dimensions
✓ RTL compile
✓ Simulation
✓ HEX → PNG
✓ Cleanup

Produces: `output.png`

---

## **Synthesis (Cadence Genus)**

Folder: `Synthesis/`

Contains:

* `conv5x5_netlist.v` — synthesized gate-level netlist
* timing/area/power reports
* post-synthesis simulation logs

---

## **Physical Design (Cadence Innovus)**

Folder: `Physical_Design/`

Includes:

* **Post-CTS timing** (setup/hold)
* **Post-route timing**
* **Power report**
* **Area report**
* **Post-route netlist**
* **Simulation waveform**

---

## **Physical Verification**

Folder: `Physical_Verification/`

Contains:

* DRC violations (`drc.rpt`)
* Antenna check reports
* Geometry & connectivity verification
* Netlist-vs-layout connectivity report

---

## **Dependencies**

You only need the following on your local machine:

```
Python 3.9+
Pillow (Python imaging library)
Icarus Verilog (iverilog, vvp)
```

Install Pillow:

```
pip install pillow
```

---

## **Team**

| Roll No. | Name                       |
| -------- | -------------------------- |
| 23B1277  | B Yaswanth Ram Kumar       |
| 23B1260  | Prathmesh Santhosh Baral   |
| 23B1289  | Jaswin Reddy Mandavyapuram |
| 23B1236  | Kollapudi Jithin           |

Guided by **Prof. Lakshmeesha Somappa**,
Department of Electrical Engineering, IIT Bombay.

---

## 🏁 **End-to-End Flow Summary**

```
input.png
   │
   ▼
img_to_mem.py  →  input.hex , Kernel.hex
   │
   ▼
conv5x5 RTL / Netlist / Physical Netlist
   │
   ▼
output.hex
   │
   ▼
mem_to_img.py
   │
   ▼
output.png
```
