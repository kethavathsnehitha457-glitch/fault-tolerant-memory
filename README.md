
# Self-Testing and Fault-Tolerant Memory System

A Verilog-based fault-tolerant memory architecture integrating Single Error Correction and Double Error Detection (SECDED), programmable fault injection, and Built-In Self-Test (BIST).

## Project Overview

Reliable memory systems are essential in aerospace, automotive, embedded, and safety-critical electronic applications.

This project demonstrates a fault-tolerant memory architecture capable of automatically correcting single-bit errors, detecting double-bit errors, and performing built-in memory testing.

The complete architecture was designed using Verilog HDL, functionally verified using Icarus Verilog, and synthesized using Yosys.

## Project Highlights

| Parameter | Result |
|---|---:|
| Exhaustive ECC test cases | 23,552 |
| Exhaustive verification pass rate | 100% |
| Integrated system checks | 12/12 |
| Generic synthesized hardware cells | 813 |
| Flip-flops | 240 |
| Multiplexers | 263 |
| Simulated clock frequency | 100 MHz |
| Active BIST execution time | 1.92 µs |
| ECC storage overhead | 62.5% |

## Key Features

- 16-location synchronous memory architecture
- 8-bit user data width
- 13-bit SECDED encoded data width
- Automatic single-bit error correction
- Double-bit error detection
- Hamming parity generation
- Overall parity generation
- Programmable bit-level fault injection
- FSM-based Built-In Self-Test controller
- Automatic test pattern generation
- Error syndrome calculation
- Exhaustive functional verification
- RTL synthesis and hardware resource analysis

## System Architecture

![System Architecture](docs/architecture.png)

The architecture consists of six interconnected RTL modules.

During normal operation, external memory control signals and input data are selected through multiplexers.

The ECC encoder converts the original 8-bit data into a 13-bit SECDED codeword before storing it in memory.

During a read operation, the stored codeword passes through the programmable fault injector and ECC decoder.

The decoder generates the recovered data, error syndrome, single-error flag, and double-error flag.

During BIST operation, the BIST controller takes control of the memory interface and automatically performs write, read, and verification operations.

## RTL Modules

| Module | Function |
|---|---|
| ecc_encoder.v | Generates SECDED encoded data |
| ecc_decoder.v | Performs error detection and correction |
| memory_array.v | Implements synchronous 16 x 13-bit memory |
| fault_injector.v | Introduces programmable read-path bit errors |
| bist_controller.v | Performs automatic memory self-testing |
| fault_tolerant_memory.v | Integrates all RTL modules |

## SECDED ECC Architecture

SECDED stands for Single Error Correction and Double Error Detection.

Each 13-bit encoded memory word consists of:

- 8 original data bits
- 4 Hamming parity bits
- 1 overall parity bit

### Codeword Organization

| Bit Position | Function |
|---:|---|
| 1 | Hamming parity P1 |
| 2 | Hamming parity P2 |
| 3 | Data D0 |
| 4 | Hamming parity P4 |
| 5 | Data D1 |
| 6 | Data D2 |
| 7 | Data D3 |
| 8 | Hamming parity P8 |
| 9 | Data D4 |
| 10 | Data D5 |
| 11 | Data D6 |
| 12 | Data D7 |
| 13 | Overall parity P0 |

### ECC Decoder Operation

The ECC decoder calculates a four-bit syndrome and checks overall parity to identify errors.

| Syndrome | Overall Parity Check | Interpretation |
|---|---|---|
| Zero | Even | No error |
| Valid nonzero position | Odd | Single-bit error |
| Zero | Odd | Overall parity-bit error |
| Nonzero | Even | Double-bit error |

For single-bit errors, the decoder identifies the corrupted bit and corrects it automatically.

For double-bit errors, the decoder generates an error indication without guaranteeing recovery of the original data.

The SECDED guarantees apply to error patterns containing at most two corrupted bits.

## Memory Architecture

The memory array contains 16 addressable locations.

Each memory location stores a 13-bit SECDED codeword.

| Parameter | Specification |
|---|---:|
| Memory depth | 16 locations |
| Address width | 4 bits |
| User data width | 8 bits |
| Encoded data width | 13 bits |
| User data capacity | 128 bits |
| Encoded storage capacity | 208 bits |

Both memory read and write operations are synchronous.

The memory output is updated on the rising edge of the clock when read enable is asserted.

## Programmable Fault Injection

The fault injector introduces controlled bit errors into the memory read data path using a programmable 13-bit fault mask.

The implementation uses XOR logic.

```verilog
assign data_out = fault_en ?
                  (data_in ^ fault_mask) :
                  data_in;
```

### Fault Injection Examples

| Fault Mask (Hex) | Operation |
|---|---|
| 0000 | No error |
| 0040 | Single data-bit error |
| 0001 | Hamming parity-bit error |
| 1000 | Overall parity-bit error |
| 0014 | Double-bit error |

Fault injection enables controlled verification of ECC functionality without permanently modifying the stored memory codeword.

## Built-In Self-Test (BIST)

The BIST controller automatically tests memory functionality using predefined test patterns.

### Test Patterns

| Pattern | Binary Representation |
|---|---|
| 0x00 | 00000000 |
| 0xFF | 11111111 |
| 0xAA | 10101010 |
| 0x55 | 01010101 |

Each pattern is written, read, and verified at every memory address.

### BIST Finite State Machine

```text
             +--------+
             |  IDLE  |
             +---+----+
                 |
               Start
                 |
                 v
             +--------+
        +--->| WRITE  |
        |    +---+----+
        |        |
        |        v
        |    +--------+
        |    |  READ  |
        |    +---+----+
        |        |
        |        v
        |    +--------+
        +----| CHECK  |
 More tests  +---+----+
                 |
          All tests completed
                 |
                 v
             +--------+
             |  DONE  |
             +--------+
```

### BIST Status Signals

| Signal | Description |
|---|---|
| bist_start | Initiates memory testing |
| bist_busy | Indicates testing is in progress |
| bist_done | Indicates completion of testing |
| bist_fail | Indicates detection of a fault |
| bist_test_count | Number of completed comparisons |

The BIST controller checks both the recovered data and ECC error flags.

Even if ECC successfully corrects a single-bit error, BIST reports the presence of the fault.

## Functional Verification

The architecture was verified using individual module-level testbenches, integrated system verification, and exhaustive ECC verification.

All verification was performed using Icarus Verilog on EDA Playground.

### Module-Level Verification

| Module | Status |
|---|---|
| ECC Encoder | PASSED |
| ECC Decoder | PASSED |
| Memory Array | PASSED |
| Fault Injector | PASSED |
| BIST Controller | PASSED |
| Integrated Memory System | PASSED |

## Exhaustive ECC Verification

A self-checking Verilog testbench was developed to verify every possible 8-bit input value and every possible single-bit and double-bit error combination.

### Test Case Calculations

Number of possible input values:

```text
2^8 = 256
```

Single-bit error cases:

```text
256 x 13 = 3,328
```

Double-bit error combinations per codeword:

```text
C(13,2) = 78
```

Total double-bit error cases:

```text
256 x 78 = 19,968
```

Total exhaustive verification cases:

```text
256 + 3,328 + 19,968 = 23,552
```

### Exhaustive Verification Results

| Test Category | Total Cases | Passed | Failed |
|---|---:|---:|---:|
| No-error cases | 256 | 256 | 0 |
| Single-bit error cases | 3,328 | 3,328 | 0 |
| Double-bit error cases | 19,968 | 19,968 | 0 |
| **Total** | **23,552** | **23,552** | **0** |

**Overall verification pass rate: 100%**

### Actual Simulation Output

```text
================================
EXHAUSTIVE ECC VERIFICATION
================================

No Error Tests Passed     = 256
Single Error Tests Passed = 3328
Double Error Tests Passed = 19968

Total Tests               = 23552
Total Passed              = 23552
Total Failed              = 0

EXHAUSTIVE VERIFICATION PASSED

================================
```

For double-bit errors, verification checks correct error classification rather than recovery of the original data.

## Integrated System Verification

| Test Scenario | Result |
|---|---|
| Normal memory operation | PASSED |
| Multiple memory addresses | PASSED |
| Single-bit error correction | PASSED |
| Hamming parity-bit error | PASSED |
| Overall parity-bit error | PASSED |
| Double-bit error detection | PASSED |
| Fault injection disabled | PASSED |
| Healthy memory BIST | PASSED |
| BIST with single-bit fault | PASSED |
| BIST with double-bit fault | PASSED |
| Normal operation after BIST | PASSED |

The multiple-address scenario contains two individual checks, resulting in 12 integrated system checks.

```text
==============================
FINAL SYSTEM VERIFICATION

Passed = 12
Failed = 0

==============================
```

## Simulation Waveforms

### ECC Error Correction and Detection

![ECC Error Correction and Detection](results/waveforms/ecc_error_correction_detection.png)

The waveform demonstrates:

- Normal memory read and write operations
- Single-bit error correction
- Hamming parity-bit error correction
- Overall parity-bit error correction
- Double-bit error detection
- Error syndrome generation

### BIST Verification

![BIST Verification](results/waveforms/bist_verification.png)

The waveform demonstrates three automatic memory testing scenarios:

1. Healthy memory operation
2. Memory read-path single-bit fault
3. Memory read-path double-bit fault

### BIST Results

| Test Scenario | Comparisons | BIST Fail Flag | Verification |
|---|---:|---:|---|
| Healthy memory | 64 | 0 | PASSED |
| Single-bit fault | 64 | 1 | PASSED |
| Double-bit fault | 64 | 1 | PASSED |

## Memory Overhead Analysis

### Original Memory Capacity

```text
16 x 8 = 128 bits
```

### ECC-Protected Memory Capacity

```text
16 x 13 = 208 bits
```

### Additional Storage

```text
208 - 128 = 80 bits
```

### ECC Storage Overhead

```text
Overhead = (80 / 128) x 100

Overhead = 62.5%
```

### Storage Efficiency

```text
Efficiency = (128 / 208) x 100

Efficiency = 61.54%
```

### Memory Analysis Summary

| Parameter | Value |
|---|---:|
| Original storage | 128 bits |
| ECC-protected storage | 208 bits |
| Additional parity storage | 80 bits |
| ECC storage overhead | 62.5% |
| Storage efficiency | 61.54% |
| Parity storage percentage | 38.46% |

## Latency and Performance Analysis

The simulation uses a clock period of 10 ns.

```verilog
initial clk = 0;

always #5 clk = ~clk;
```

### Clock Frequency

```text
Clock period = 10 ns

Frequency = 1 / Clock period

Frequency = 100 MHz
```

### Memory Access Performance

| Operation | Registered Clock Cycles |
|---|---:|
| ECC encoding | 0 additional cycles |
| Memory write | 1 |
| Memory read | 1 |
| Fault injection | 0 additional cycles |
| ECC decoding | 0 additional cycles |

The ECC encoder, fault injector, and ECC decoder are combinational circuits.

They introduce no additional registered pipeline stages, but physical propagation delays are present.

### BIST Execution Time

Each memory comparison requires three clock cycles.

```text
WRITE = 1 cycle
READ  = 1 cycle
CHECK = 1 cycle
```

Total comparisons:

```text
16 locations x 4 patterns = 64 comparisons
```

Total memory accesses:

```text
64 writes + 64 reads = 128 accesses
```

Total active BIST clock cycles:

```text
64 x 3 = 192 cycles
```

Active BIST execution time:

```text
192 x 10 ns = 1920 ns

Active BIST execution time = 1.92 µs
```

### Performance Summary

| Parameter | Value |
|---|---:|
| Simulated clock frequency | 100 MHz |
| Clock period | 10 ns |
| Memory write access | 1 cycle |
| Memory read access | 1 cycle + combinational delay |
| BIST test patterns | 4 |
| BIST comparisons | 64 |
| BIST memory accesses | 128 |
| Active BIST cycles | 192 |
| Active BIST execution time | 1.92 µs |

The BIST duration excludes external start synchronization and idle intervals.

## RTL Synthesis and Resource Utilization

The complete RTL architecture was synthesized using Yosys 0.37 on EDA Playground.

### Synthesis Specifications

| Parameter | Value |
|---|---|
| HDL | Verilog |
| Synthesis tool | Yosys 0.37 |
| Top-level module | fault_tolerant_memory |
| Number of RTL modules | 6 |
| Synthesis status | Successful netlist generation |

### Module-Wise Hardware Resource Utilization

| Module | Generic Hardware Cells |
|---|---:|
| ECC Encoder | 26 |
| ECC Decoder | 171 |
| Memory Array | 456 |
| Fault Injector | 26 |
| BIST Controller | 120 |
| Top-Level Logic | 14 |
| **Total** | **813** |

### Detailed Hardware Cell Distribution

| Hardware Element | Count |
|---|---:|
| Multiplexers | 263 |
| D flip-flops with enable | 221 |
| D flip-flops with reset and enable | 19 |
| AND-NOT gates | 86 |
| OR gates | 74 |
| XOR gates | 65 |
| XNOR gates | 25 |
| OR-NOT gates | 25 |
| NOT gates | 13 |
| NAND gates | 10 |
| AND gates | 7 |
| NOR gates | 5 |
| **Total** | **813** |

### Register Utilization

```text
Memory storage registers:

16 x 13 = 208 flip-flops

Memory output registers:

13 flip-flops

BIST controller:

19 flip-flops

Total:

208 + 13 + 19 = 240 flip-flops
```

### Generated Synthesis Files

- [Synthesized Verilog Netlist](synthesis/synthesized_netlist.v)
- [Synthesized JSON Netlist](synthesis/synthesized_netlist.json)
- [Yosys Synthesis Script](synthesis/synth.ys)
- [Synthesis Results](results/synthesis_results.txt)

The reported hardware cell counts represent generic Yosys synthesis resources rather than FPGA-specific LUT utilization.

Module instances are excluded from the primitive cell count to avoid double counting.

## Tools and Technologies

| Category | Technology |
|---|---|
| Hardware Description Language | Verilog HDL |
| Digital Design | Combinational and Sequential Logic |
| Error Correction | Hamming Code and SECDED |
| Control Architecture | Finite State Machine |
| Memory Testing | Built-In Self-Test |
| Verification | Self-Checking Testbenches |
| Simulation | Icarus Verilog |
| Waveform Analysis | EPWave |
| RTL Synthesis | Yosys 0.37 |
| Online Development | EDA Playground |
| Code Editor | Visual Studio Code |
| Version Control | Git and GitHub |

## Repository Structure

```text
fault-tolerant-memory/
|
|-- rtl/
|   |-- ecc_encoder.v
|   |-- ecc_decoder.v
|   |-- memory_array.v
|   |-- fault_injector.v
|   |-- bist_controller.v
|   |-- fault_tolerant_memory.v
|
|-- testbench/
|   |-- Module-level testbenches
|   |-- Integrated system testbench
|   |-- Exhaustive ECC testbench
|
|-- results/
|   |-- ecc_encoder_waveform.png
|   |-- ecc_decoder_results.txt
|   |-- memory_array_results.txt
|   |-- fault_injector_results.txt
|   |-- bist_controller_results.txt
|   |-- final_system_results.txt
|   |-- ecc_exhaustive_results.txt
|   |-- performance_analysis.txt
|   |-- synthesis_results.txt
|   |
|   |-- waveforms/
|       |-- ecc_error_correction_detection.png
|       |-- bist_verification.png
|
|-- synthesis/
|   |-- synth.ys
|   |-- synthesized_netlist.v
|   |-- synthesized_netlist.json
|
|-- docs/
|   |-- architecture.png
|
|-- README.md
```

## How to Run the Project

### Functional Simulation Using EDA Playground

1. Open https://www.edaplayground.com/
2. Select SystemVerilog/Verilog.
3. Select Icarus Verilog.
4. Combine the required RTL modules in the design editor.
5. Paste the corresponding testbench into the testbench editor.
6. Click Run.
7. Inspect the simulation output.
8. Enable Open EPWave after run to analyze waveforms.

### Local Functional Simulation

Install Icarus Verilog and execute the following commands from the repository root.

```bash
iverilog -g2012 -s tb_fault_tolerant_memory -o simulation rtl/*.v testbench/tb_fault_tolerant_memory.v

vvp simulation
```

The generated VCD file can be opened using GTKWave.

```bash
gtkwave dump.vcd
```

### RTL Synthesis Using Yosys

Install Yosys and execute the following command from the repository root.

```bash
yosys -s synthesis/synth.ys
```

The synthesis script reads all RTL modules, identifies the top-level design, performs synthesis, checks structural correctness, and generates hardware netlists.

### Online RTL Synthesis

1. Open EDA Playground.
2. Select SystemVerilog/Verilog.
3. Select Yosys 0.37.
4. Paste all six RTL modules into design.sv.
5. Create a run.ys file.
6. Enable Use run.ys file instead.
7. Enable Download files after run.
8. Execute synthesis.
9. Extract the generated result.zip file.

## Engineering Concepts Demonstrated

- RTL hardware architecture design
- Combinational logic implementation
- Sequential logic implementation
- Synchronous memory design
- Error detection and correction
- Hamming parity generation
- Syndrome calculation
- Programmable fault injection
- Multiplexer-based resource sharing
- Finite State Machine design
- Automated memory testing
- Self-checking testbench development
- Exhaustive functional verification
- Digital waveform analysis
- Hardware resource utilization
- RTL synthesis
- Memory overhead and latency analysis

## Potential Applications

The architecture demonstrates concepts relevant to:

- Aerospace electronic systems
- Automotive electronics
- Embedded memory controllers
- FPGA-based digital systems
- Industrial control systems
- Reliable computing architectures
- Safety-critical memory research
- VLSI design and verification

The prototype has not been qualified for deployment in safety-critical applications.

## Limitations

- Physical FPGA implementation has not been performed.
- The 100 MHz clock frequency represents a simulation setting.
- Maximum achievable hardware frequency has not been measured.
- FPGA-specific LUT utilization has not been evaluated.
- Physical chip area has not been measured.
- Power consumption has not been measured.
- Static timing analysis is pending.
- Post-synthesis functional verification is pending.
- BIST is destructive and overwrites existing memory contents.
- Fault injection modifies the memory read data path rather than permanently corrupting stored codewords.
- Corrected data is not automatically written back into memory.
- Pattern-based BIST does not guarantee coverage of every physical memory fault model.
- SECDED does not guarantee correct classification of errors involving three or more corrupted bits.

## Future Improvements

- Physical FPGA implementation
- FPGA-specific resource utilization analysis
- Static timing analysis
- Post-synthesis functional verification
- Power and area optimization
- Parameterized memory depth and data width
- March algorithm-based memory testing
- Non-destructive BIST
- Automatic memory scrubbing
- Error logging and fault counters
- Address-specific fault injection
- Persistent memory fault modeling
- Advanced memory fault coverage analysis
- Integration with embedded processor architectures

## Project Results

The implemented architecture demonstrates successful integration of SECDED ECC, synchronous memory, programmable fault injection, and automatic memory self-testing.

The ECC data path passed all 23,552 exhaustive verification cases with zero failures.

The integrated memory system passed all 12 functional verification checks.

Generic RTL synthesis produced 813 hardware cells, including 240 flip-flops and 263 multiplexers.

The BIST controller completes 64 memory comparisons in 192 active clock cycles, corresponding to 1.92 µs at the simulated clock frequency of 100 MHz.

## Project Status

- [x] RTL architecture design
- [x] ECC encoder implementation
- [x] ECC decoder implementation
- [x] Memory array implementation
- [x] Programmable fault injection
- [x] BIST controller implementation
- [x] System integration
- [x] Module-level verification
- [x] Integrated system verification
- [x] Exhaustive ECC verification
- [x] Waveform analysis
- [x] Memory overhead analysis
- [x] Performance analysis
- [x] Generic RTL synthesis
- [x] Architecture documentation
- [ ] Physical FPGA implementation
- [ ] Static timing analysis
- [ ] Post-synthesis functional verification
- [ ] Power and area optimization

## Author

**Kethavath Snehitha**

B.Tech - Electronics and Communication Engineering

Indian Institute of Technology Patna

## Acknowledgements

This project was developed as an independent hardware design and verification learning project using open-source digital design tools.
