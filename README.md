# 4-bit Adder using CMOS Logic (Sky130)

![simulate](https://github.com/sathalasaikumar/4bit-cmos-adder-sky130/actions/workflows/sim.yml/badge.svg)

![Adder waveform](waveform.png)

Live demo: Not applicable (simulation project)

## Architecture

![4-bit ripple-carry adder architecture](docs/architecture.png)

## Full adder cell

![CMOS full adder structure](docs/full_adder_cell_structure.png)

## Floorplan (concept)

![Conceptual floorplan](docs/floorplan_concept.png)

Design of a 4-bit ripple-carry adder built from 1-bit CMOS full adders, covering the RTL model, transistor-level SPICE simulation, and the open-source analog/layout flow (Xschem, Ngspice, Magic, Netgen) on the SkyWater Sky130 PDK.

## Project status

| Stage | Status |
|---|---|
| Verilog RTL + exhaustive testbench | Included (`rtl/`, `tb/`) |
| SPICE netlist of CMOS full adder + 4-bit adder | Starter netlist included (`spice/`), verify with Ngspice |
| Xschem schematics (`full_adder_1bit.sch`, `adder_4bit.sch`) | Add to `xschem/` |
| Magic layout, DRC | Add to `magic/` |
| LVS with Netgen | Add the result to `docs/` |

Update this table as you complete each stage.

## Architecture

```
A[3:0] B[3:0]                              Sum[3:0]
   |      |                                    ^
   v      v                                    |
 +------+  c1  +------+  c2  +------+  c3  +------+
 | FA0  |----->| FA1  |----->| FA2  |----->| FA3  |--> Cout
 +------+      +------+      +------+      +------+
    ^
   Cin
```

Each full adder computes `Sum = A ^ B ^ Cin` and `Cout = AB + BCin + ACin`. The SPICE version uses a static CMOS mirror adder (28 transistors): a carry stage, a sum stage that reuses the inverted carry, and two output inverters.

## Repository layout

```
rtl/full_adder.v, rtl/four_bit_adder.v   Verilog models
tb/tb_four_bit_adder.v                    Self-checking testbench (directed + all 512 combinations)
spice/full_adder_cmos.spice               CMOS full adder subcircuit (Sky130 devices)
spice/adder4_tb.spice                     4-bit adder transient testbench
xschem/                                   Schematics (add yours)
magic/                                    Layout (add yours)
docs/                                     Screenshots, LVS report
```

## 1. Tool setup (Ubuntu/Linux)

```bash
sudo apt update
sudo apt install git build-essential ngspice magic xschem netgen iverilog gtkwave
```

Install the PDK (Open_PDKs + Sky130):

```bash
git clone https://github.com/google/skywater-pdk
git clone https://github.com/RTimothyEdwards/open_pdks
cd open_pdks
./configure --enable-sky130-pdk --with-sky130-local-path=../skywater-pdk
make
sudo make install
```

## 2. Verilog simulation

```bash
make sim     # compile, run, prints PASS/FAIL
make wave    # open adder.vcd in GTKWave
```

### Test vectors

| A | B | Cin | Sum | Cout |
|---|---|---|---|---|
| 0001 (1) | 0011 (3) | 0 | 0100 (4) | 0 |
| 0101 (5) | 0110 (6) | 1 | 1100 (12) | 0 |
| 1111 (15) | 1111 (15) | 0 | 1110 (14) | 1 |
| 0000 (0) | 0000 (0) | 0 | 0000 (0) | 0 |
| 1111 (15) | 1111 (15) | 1 | 1111 (15) | 1 |
| 1001 (9) | 0111 (7) | 0 | 0000 (0) | 1 |

## 3. SPICE simulation

Edit the `.lib` path in `spice/full_adder_cmos.spice` if your PDK is installed elsewhere, then:

```bash
cd spice
ngspice adder4_tb.spice
```

Compare the `s0..s3` and `cout` waveforms against the table above.

## 4. Schematic, layout and LVS flow

1. Draw `full_adder_1bit.sch` in Xschem using Sky130 `nfet_01v8` / `pfet_01v8` devices, then `adder_4bit.sch` with four instances chained by carry.
2. Export the netlist from Xschem and simulate with Ngspice.
3. Draw the layout in Magic, run DRC (`drc check`), extract (`extract all`, `ext2spice`).
4. Run LVS with Netgen against the Sky130 setup file and save the report in `docs/`.

## Learning outcomes

- CMOS logic design with PMOS/NMOS networks
- SPICE simulation for digital circuits
- Layout with DRC and LVS checks
- Hands-on use of open-source VLSI tools

## Author

Sathala Sai Kumar

Licensed under the MIT License.
