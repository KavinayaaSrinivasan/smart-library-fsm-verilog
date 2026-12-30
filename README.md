

# Smart Library Book Issuing and Return Management System Using FSM

**A Verilog HDL-based digital design using Finite State Machine (FSM) architecture, simulated using Xilinx Vivado and implemented on the RealDigital Boolean Spartan-7 FPGA Board.**

## 1. Project Overview

This project implements a Smart Library Book Issuing and Return Management System using Verilog HDL and a Finite State Machine (FSM).

The system manages the issuing and returning operations of three books by checking their availability and validating user requests.

It supports successful book issuing, book returning, book availability tracking and invalid request detection.

The design is simulated using Xilinx Vivado and implemented on the RealDigital Boolean FPGA Development Board.

![RealDigital Boolean FPGA Board](Image/Boolean%20Board.jpeg)

## 2. Problem Statement

Design an FSM-based library management system that:

- Maintains the availability status of three books.
- Accepts book selection through a 2-bit input.
- Checks book availability before issuing.
- Validates book status before returning.
- Updates book availability after successful operations.
- Detects invalid book selections and requests.
- Returns to the IDLE state after completing each operation.

## 3. Features

- Three-book library management system.
- FSM-based control mechanism.
- Eight operating states.
- Two-bit binary book selection.
- Book availability tracking using a 3-bit register.
- Successful issue and return indication.
- Invalid book selection and error detection.
- Asynchronous reset functionality.
- FPGA implementation and hardware demonstration.

## 4. Tools and Hardware Used

**Software:**

- Verilog HDL
- AMD/Xilinx Vivado Design Suite 2025.2

**Hardware:**

- RealDigital Boolean FPGA Development Board
- AMD/Xilinx Spartan-7 FPGA (XC7S50)
- On-board 100 MHz clock
- Slide switches, push buttons and LEDs

## 5. Inputs

| Input        | Width  | Description               |
| ------------ | ------ | ------------------------- |
| `clk`        | 1 bit  | Clock signal              |
| `rst`        | 1 bit  | Active-high reset signal  |
| `issue_req`  | 1 bit  | Book issuing request      |
| `return_req` | 1 bit  | Book returning request    |
| `book_id`    | 2 bits | Selects the required book |

### Book Selection

| Book              | Binary Input |
| ----------------- | ------------ |
| Book 1            | `00`         |
| Book 2            | `01`         |
| Book 3            | `10`         |
| Invalid Selection | `11`         |

## 6. Outputs

| Output           | Width  | Description                               |
| ---------------- | ------ | ----------------------------------------- |
| `book_available` | 3 bits | Indicates availability of all three books |
| `issue_done`     | 1 bit  | Indicates successful issuing              |
| `return_done`    | 1 bit  | Indicates successful returning            |
| `error`          | 1 bit  | Indicates an invalid operation            |

### Book Availability Representation

| Bit                 | Book   |
| ------------------- | ------ |
| `book_available[0]` | Book 1 |
| `book_available[1]` | Book 2 |
| `book_available[2]` | Book 3 |

- `1` – Book is available.
- `0` – Book is issued.

Initially, all three books are available, represented by `3'b111`.

## 7. FSM States

The library management controller consists of eight states.

| State        | Binary Encoding | Description                    |
| ------------ | --------------- | ------------------------------ |
| IDLE         | `000`           | Waits for a user request       |
| CHECK_ISSUE  | `001`           | Checks book availability       |
| ISSUE_BOOK   | `010`           | Performs book issuing          |
| ISSUE_DONE   | `011`           | Indicates successful issuing   |
| CHECK_RETURN | `100`           | Checks book return eligibility |
| RETURN_BOOK  | `101`           | Performs book returning        |
| RETURN_DONE  | `110`           | Indicates successful returning |
| ERROR_STATE  | `111`           | Indicates an invalid operation |

## 8. FSM Transition Logic

- **IDLE:** Waits for an issue or return request.
- **CHECK_ISSUE:** Checks whether the selected book is valid and available.
- **ISSUE_BOOK:** Marks the selected book as issued.
- **ISSUE_DONE:** Indicates successful issuing and returns to IDLE.
- **CHECK_RETURN:** Checks whether the selected book is valid and already issued.
- **RETURN_BOOK:** Marks the selected book as available.
- **RETURN_DONE:** Indicates successful returning and returns to IDLE.
- **ERROR_STATE:** Activates the error output for invalid selections or operations and returns to IDLE.

## 9. FSM State Diagram

The following diagram represents the state transitions of the Smart Library FSM.

![FSM State Diagram](Image/fsm%20state%20diagram.png)

## 10. RTL Design Code

The design is implemented using Verilog HDL with separate sequential and combinational logic blocks.

The RTL implementation includes:

- State register and next-state logic.
- Asynchronous reset.
- Book availability register.
- Issue and return verification.
- Error detection.
- Status output generation.

**Complete RTL Source Code:**

[View smart_library_fsm.v](Source/smart_library_fsm.v)

## 11. Testbench Code

A Verilog testbench is developed to verify the functionality of the Smart Library FSM.

The testbench generates the clock signal, applies reset and provides different book selection, issuing and returning requests.

**Complete Testbench Source Code:**

[View smart_library_fsm_tb.v](Simulation/smart_library_fsm_tb.v)

## 12. Simulation Results

Behavioural simulation is performed using Xilinx Vivado.

![Behavioural Simulation](https://github.com/KavinayaaSrinivasan/smart-library-fsm-verilog/raw/refs/heads/main/Image/Simulation.jpeg)

The following operations are verified:

- Reset and initialisation of all three books.
- Successful issuing of Book 1.
- Successful issuing of Book 2.
- Successful returning of Book 1.
- Invalid book selection and error indication.

The Simulation folder also contains the behavioural waveform configuration file.

## 13. RTL Schematic View

The RTL schematic illustrates the hardware structure generated from the Verilog design and shows the internal logic connections.
![RTL Schematic](Image/Schematic)

## 14. I/O Ports Declaration

The following image shows the input and output port declarations of the Smart Library FSM design in Vivado.

![I/O Ports Declaration](Image/IO%20Ports%20Declaration)

## 15. FPGA Pin Assignment

The FPGA pin assignments are defined using the XDC constraints file.

| Signal              | FPGA Package Pin |
| ------------------- | ---------------- |
| `clk`               | F14              |
| `rst`               | J2               |
| `issue_req`         | J5               |
| `return_req`        | H2               |
| `book_id[0]`        | K2               |
| `book_id[1]`        | K1               |
| `book_available[0]` | G1               |
| `book_available[1]` | G2               |
| `book_available[2]` | F1               |
| `issue_done`        | F2               |
| `return_done`       | E1               |
| `error`             | E3               |

**I/O Standard:** LVCMOS33

## 16. Design Timing Constraints

The design is analysed using Vivado Static Timing Analysis with a 100 MHz clock constraint.

The clock period is defined as 10 ns in the XDC file.

```tcl
create_clock -period 10.000 -name sys_clk [get_ports {clk}]
```
![Design Timing Constraints](Image/Design%20Timing%20Constraints)

### Timing Summary

| Parameter                      |    Result |
| ------------------------------ | --------: |
| Worst Negative Slack (WNS)     | +7.517 ns |
| Total Negative Slack (TNS)     |  0.000 ns |
| Worst Hold Slack (WHS)         | +0.144 ns |
| Total Hold Slack (THS)         |  0.000 ns |
| Worst Pulse Width Slack (WPWS) | +4.500 ns |
| Number of Failing Endpoints    |         0 |

**Timing Result:** All user-specified timing constraints are met.

## 17. Power Summary

The Vivado Power Summary provides the estimated power analysis of the implemented FPGA design.

![Power Summary](Image/Power%20Summary.jpeg)

## 18. Resource Utilization

The resource utilisation report shows the FPGA hardware resources consumed by the Smart Library FSM design.
![Resource Utilization](Image/Resource%20Utilization.jpeg)
## 19. Project File Structure

The project is organised into separate folders for source code, simulation, constraints and implementation screenshots.

![Project File Structure](Image/File%20Structure.png)

### Repository Organisation

- `Source/` – Verilog RTL design.
- `Simulation/` – Testbench and waveform configuration.
- `Constraints/` – FPGA pin assignments and clock constraints.
- `Image/` – Project diagrams, simulation and implementation reports.
- `README.md` – Project documentation.

## 20. FPGA Implementation

The design is implemented on the RealDigital Boolean FPGA Development Board using Xilinx Vivado.

### Implementation Steps

1. RTL design creation.
2. Behavioural simulation.
3. Synthesis.
4. Pin assignment using the XDC constraints file.
5. Design implementation.
6. Bitstream generation.
7. FPGA programming and hardware verification.

![FPGA Implementation](Image/FPGA%20Implementation)

**FPGA Device:** Spartan-7 XC7S50
**Development Board:** RealDigital Boolean Board
**Clock Frequency:** 100 MHz

## 21. FPGA Hardware Demonstration

The completed Smart Library FSM design is demonstrated on the FPGA board using physical switches, push buttons and LEDs.

The demonstration covers book selection, successful issuing, successful returning and invalid book selection.

**FPGA Implementation Video:** [https://photos.app.goo.gl/u7XYSZ1VzztW1taj9](https://photos.app.goo.gl/u7XYSZ1VzztW1taj9)

## 22. Final Output

The Smart Library Book Issuing and Return Management System demonstrates three-book availability tracking, FSM-based issuing and returning operations, request validation and error detection.

The design was simulated using Xilinx Vivado and implemented on the RealDigital Boolean Spartan-7 FPGA board.

## 23. Author

**Kavinayaa S**
Electronics and Communication Engineering
Bannari Amman Institute of Technology

- GitHub: [https://github.com/KavinayaaSrinivasan](https://github.com/KavinayaaSrinivasan)
- LinkedIn: www\.linkedin.com/in/kavinayaa-srinivasan-7a2411381

**Project:** Smart Library Book Issuing and Return Management System Using FSM
**Year:** 2026
