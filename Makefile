SRC = rtl/full_adder.v rtl/four_bit_adder.v
TB  = tb/tb_four_bit_adder.v

.PHONY: all sim wave clean

all: sim

build/sim.vvp: $(SRC) $(TB)
	mkdir -p build
	iverilog -g2012 -o $@ $(SRC) $(TB)

sim: build/sim.vvp
	vvp build/sim.vvp

wave: sim
	gtkwave adder.vcd &

clean:
	rm -rf build *.vcd
