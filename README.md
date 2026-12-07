# 32-Bit 5-Stage Pipelined RV32I Processor with Machine-Mode Interrupts

A modular Verilog implementation of a 32-bit 5-stage pipelined RISC-V (`RV32I`) processor extended with **Machine-Mode (M-Mode) Control & Status Registers (CSRs) and asynchronous interrupt handling**, verified via behavioral simulation and RTL elaboration in **AMD Vivado 2025.2 (XSim)**.

---

## Architecture Overview

The processor implements classic 5-stage execution (`IF`, `ID`, `EX`, `MEM`, `WB`) with full data forwarding, load-use hazard stalling, synchronous pipeline flushing, and a dedicated Machine-Mode CSR & trap handling unit.

![Elaborated RTL Architecture](docs/architecture_block.png)

### Key Architectural Features
* **RV32I Base Integer ISA:** Supports R-type, I-type, S-type, B-type, U-type, and J-type instructions with separate instruction and data memories.
* **Data Forwarding & Hazard Unit (`hazard_unit.v`):** Resolves Read-After-Write (RAW) data dependencies via `EX/MEM` and `MEM/WB` forwarding paths, inserts pipeline bubbles on load-use hazards, and coordinates synchronous stage flushes (`FlushD`, `FlushE`, `FlushM`) during control transfers and traps.
* **Machine-Mode CSR Unit (`csr.v`):** Implements privileged M-Mode registers and atomic CSR read/modify/write instructions (`csrrw`, `csrrs`, `csrrc`) along with `mret` trap return execution.
* **Asynchronous Interrupt Handling:** Supports external (`ext_intr`) and timer (`timer_intr`) interrupts with global interrupt masking (`mstatus.MIE`), precise pipeline squashing, `mepc` context saving, and `mtvec` handler redirection.

---

## Supported Machine-Mode CSRs

| CSR Name | Address | Key Fields | Architectural Role |
| :--- | :--- | :--- | :--- |
| **`mstatus`** | `0x300` | `MIE` (bit 3), `MPIE` (bit 7) | Global interrupt enable; saves `MIE` into `MPIE` and clears `MIE` on trap entry, restoring `MIE <= MPIE` on `mret`. |
| **`mie`** | `0x304` | `MTIE` (bit 7), `MEIE` (bit 11) | Individual enable mask bits for Machine Timer and Machine External interrupts. |
| **`mtvec`** | `0x305` | `BASE[31:2]`, `MODE[1:0]` | Trap-handler base address (`0x00000040` in testbench) loaded into `PC` when an unmasked interrupt fires. |
| **`mepc`** | `0x341` | `PC[31:0]` | Latches the return Program Counter upon interrupt entry; restored to `PC` upon `mret`. |
| **`mcause`** | `0x342` | `Interrupt` (bit 31), `Code[30:0]` | Records trap source (`MSB = 1` for asynchronous interrupts; distinguishes timer vs. external sources). |
| **`mip`** | `0x344` | `MTIP` (bit 7), `MEIP` (bit 11) | Reflects pending external and timer interrupt requests. |

---

## Trap Entry & `mret` Pipeline Execution Flow

1. **Interrupt Assertion & Mask Check:** When `ext_intr` or `timer_intr` is asserted and globally enabled (`mstatus.MIE == 1` with corresponding `mie` bit set), the trap controller triggers an interrupt flush.
2. **Pipeline Squash (`FlushD`, `FlushE`, `FlushM`):** In-flight speculative instructions across the pipeline stages are converted into `NOP`s so architectural registers and data memory are not corrupted.
3. **Context Save & Vector Jump:** On the active clock edge, `mepc` latches the return address, `mcause` updates with the interrupt cause code, `mstatus` transitions from `0x00000008` (`MIE = 1`) to `0x00000080` (`MIE = 0, MPIE = 1`), and `PC` redirects to `mtvec` (`0x00000040`).
4. **ISR Execution & `mret` Recovery:** After executing the Interrupt Service Routine (ISR), decoding `mret` (`32'h30200073`) asserts `is_mretE`, flushes the pipeline, restores `PC <= mepc`, and re-enables global interrupts (`mstatus <= 0x00000008`).

---

## Verification & Waveform Analysis

The core was elaborated cleanly in **AMD Vivado 2025.2** (zero RTL synthesis errors) and verified in **Vivado XSim** across asynchronous interrupt injection, pipeline flushing, ISR execution, and `mret` return cycles:

![Interrupt Trap and Return Waveform](docs/trap_waveform.png)

### Observed Signal Transitions
* **`170 ns`:** `ext_intr` asserts high while `mstatus = 0x00000008` (`MIE = 1`).
* **`175 ns`:** `FlushD`, `FlushE`, and `FlushM` assert simultaneously to squash speculative in-flight instructions.
* **`185 ns`:** `PC` redirects to the ISR entry address `mtvec` (`0x00000040`), `mepc` latches the return address (`0x00000024`), and `mstatus` updates to `0x00000080` (`MIE = 0, MPIE = 1`).
* **`215 ns`:** `mret` (`32'h30200073`) reaches Execute (`is_mretE = 1`), returning `PC` to `mepc` and restoring `mstatus` (`0x00000008`).

---

## Repository Structure

## Repository Structure

```text
RV32I-pipelined-interrupts-core/
├── rtl/
│   ├── pipeline_top.v         # Top-level 5-stage pipelined processor + interrupt wiring
│   ├── csr.v                  # Machine-Mode CSR register file & trap control logic
│   ├── hazard_unit.v          # Data forwarding, load-use stall & trap flush unit
│   ├── fetch_stage.v          # Instruction Fetch (IF) stage & PC next-state muxing
│   ├── decode_stage.v         # Instruction Decode (ID) stage & ID/EX pipeline registers
│   ├── execute_stage.v        # Execute (EX) stage, ALU forwarding muxes & branch logic
│   ├── datamem_stage.v        # Memory Access (MEM) stage & EX/MEM pipeline registers
│   ├── writeback_stage.v      # Writeback (WB) stage & result selection
│   ├── control_unit_top.v     # Main decoder + ALU decoder wrapper
│   ├── main_decoder.v         # RV32I opcode & CSR/mret control signal decoder
│   ├── alu_decoder.v          # ALU operation decoder
│   ├── alu.v                  # 32-bit Arithmetic Logic Unit
│   ├── reg_file.v             # 32x32-bit integer register file (x0 hardwired to 0)
│   ├── instr_mem.v            # Instruction memory module
│   ├── data_mem.v             # Data memory module
│   ├── pc.v                   # Program Counter register
│   ├── pc_adder.v             # PC + 4 / branch target adder
│   ├── mux.v                  # Parameterized multiplexer modules
│   └── sign_extend.v          # Immediate sign-extension unit (I/S/B/U/J formats)
├── tb/
│   └── tb_pipeline_top.v      # Top-level simulation testbench injecting interrupts
├── docs/
│   ├── architecture_block.png # Vivado RTL elaborated schematic
│   ├── trap_waveform.png      # Annotated Vivado XSim interrupt & mret waveform
│   └── memfile.hex            # Machine code test program (main loop + ISR at 0x40)
└── README.md
