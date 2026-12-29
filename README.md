# APB3 and APB4 Slaves with a UVM Testbench

Two APB slaves behind one bus interface, written in SystemVerilog and verified with a UVM environment.

- **APB3 slave:** byte addresses 400 to 4095
- **APB4 slave:** byte addresses 0 to 399, with byte strobes (`PSTRB`) and protection checks (`PPROT`)

![Pin diagram](docs/pin_diagram.png)

## Design

`apb_bus_top` decodes `PADDR`, selects one slave and returns its response. Neither slave uses a state register. SETUP and ACCESS are decoded from `PSELx` and `PENABLE`, and the request is saved in SETUP.

### Memory map

The design has 4 KB of memory, 32 bits wide.

| Byte address | Slave | Accepted `PPROT` |
|---|---|---|
| 0 to 99 | APB4 | `001` only (data, secure, privileged) |
| 100 to 199 | APB4 | `101` only (instruction, secure, privileged) |
| 200 to 399 | APB4 | All except `110` |
| 400 to 4095 | APB3 | Not checked |
| 4096 and above | APB3 | None, always an error |

### Error response

`PSLVERR` goes high in the last cycle of a transfer, and memory is not written, when:

- the address is not aligned to 4 bytes
- the address is outside the memory map
- `PPROT` is not accepted by the region (APB4)
- `PSTRB` is not zero on a read (APB4)
- the request changes after SETUP

### Parameters

| Parameter | Default | Description |
|---|---|---|
| `ADDR_WIDTH` | 32 | Address width |
| `DATA_WIDTH` | 32 | Data width |
| `WAIT_CYCLES_S1` | 3 | Wait states in the APB3 slave |
| `WAIT_CYCLES_S2` | 3 | Wait states in the APB4 slave |

The testbench sets both wait states from `WAIT_CYCLES` in `defines_apb.sv`.

## UVM environment

| Component | File | Role |
|---|---|---|
| Sequence item | `seq_item_apb.sv` | One APB phase, with constraints for region, protection, strobes and alignment |
| Sequences | `seq_apb.sv` | Base sequence with helper tasks, and the test cases |
| Sequencer | `sqr_apb.sv` | Passes items to the driver |
| Driver | `driver_apb.sv` | Drives each phase and holds ACCESS until `PREADY` |
| Input monitor | `input_monitor_apb.sv` | Samples the request and predicts the response with a reference model |
| Output monitor | `output_monitor_apb.sv` | Samples the response from the design |
| Agents | `active_agent_apb.sv`, `passive_agent_apb.sv` | Group the driver side and the output side |
| Scoreboard | `scoreboard_apb.sv` | Compares the expected and actual responses |
| Environment and test | `env_apb.sv`, `test_apb.sv` | Build the environment and run the sequences |

### Test cases

| Test | What it does |
|---|---|
| `seq_TC_1_APB4_WR_RD` | Random legal write to the APB4 slave, then read back |
| `seq_TC_2_APB3_WR_RD` | Random legal write to the APB3 slave, then read back |

## Run it

Needs QuestaSim and `make`.

```sh
cd sim
make
```

The scoreboard prints the pass and fail counts at the end.

## Files

```
rtl/     APB slaves and bus top
uvm/     UVM environment
sim/     Makefile
docs/    pin diagram
```

## Author

Sanidya Benarjee Yajjala
