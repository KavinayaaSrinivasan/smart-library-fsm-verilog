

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

```verilog
module smart_library_fsm (
    input clk,
    input rst,
    input issue_req,
    input return_req,
    input [1:0] book_id,
    output reg [2:0] book_available,
    output reg issue_done,
    output reg return_done,
    output reg error
);
    parameter IDLE         = 3'b000,
              CHECK_ISSUE  = 3'b001,
              ISSUE_BOOK   = 3'b010,
              ISSUE_DONE   = 3'b011,
              CHECK_RETURN = 3'b100,
              RETURN_BOOK  = 3'b101,
              RETURN_DONE  = 3'b110,
              ERROR_STATE  = 3'b111;

    reg [2:0] present_state, next_state;

    always @(posedge clk or posedge rst)
    begin
        if (rst)
        begin
            present_state <= IDLE;
            book_available <= 3'b111;
        end
        else
        begin
            present_state <= next_state;

            if (present_state == ISSUE_BOOK)
                book_available[book_id] <= 1'b0;
            else if (present_state == RETURN_BOOK)
                book_available[book_id] <= 1'b1;
        end
    end

    always @(*)
    begin
        next_state = present_state;

        case (present_state)
            IDLE:
            begin
                if (issue_req)
                    next_state = CHECK_ISSUE;
                else if (return_req)
                    next_state = CHECK_RETURN;
            end

            CHECK_ISSUE:
            begin
                if (book_id < 3 && book_available[book_id])
                    next_state = ISSUE_BOOK;
                else
                    next_state = ERROR_STATE;
            end

            ISSUE_BOOK:
                next_state = ISSUE_DONE;

            ISSUE_DONE:
                next_state = IDLE;

            CHECK_RETURN:
            begin
                if (book_id < 3 && !book_available[book_id])
                    next_state = RETURN_BOOK;
                else
                    next_state = ERROR_STATE;
            end

            RETURN_BOOK:
                next_state = RETURN_DONE;

            RETURN_DONE:
                next_state = IDLE;

            ERROR_STATE:
                next_state = IDLE;

            default:
                next_state = IDLE;
        endcase
    end

    always @(*)
    begin
        issue_done  = 1'b0;
        return_done = 1'b0;
        error       = 1'b0;

        case (present_state)
            ISSUE_DONE:
                issue_done = 1'b1;

            RETURN_DONE:
                return_done = 1'b1;

            ERROR_STATE:
                error = 1'b1;

            default:
            begin
                issue_done  = 1'b0;
                return_done = 1'b0;
                error       = 1'b0;
            end
        endcase
    end

endmodule
```

## 11. Testbench Code

A Verilog testbench is developed to verify the functionality of the Smart Library FSM.

The testbench generates the clock signal, applies reset and provides different book selection, issuing and returning requests.

**Complete Testbench Source Code:**


```verilog
`timescale 1ns/1ps

module smart_library_fsm_tb;

    reg clk;
    reg rst;
    reg issue_req;
    reg return_req;
    reg [1:0] book_id;

    wire [2:0] book_available;
    wire issue_done;
    wire return_done;
    wire error;

    smart_library_fsm DUT (
        .clk(clk),
        .rst(rst),
        .issue_req(issue_req),
        .return_req(return_req),
        .book_id(book_id),
        .book_available(book_available),
        .issue_done(issue_done),
        .return_done(return_done),
        .error(error)
    );

    always #5 clk = ~clk;

    initial begin

        $monitor("Time=%0t | Book_ID=%b | Issue=%b | Return=%b | Available=%b | Issue_Done=%b | Return_Done=%b | Error=%b",
                 $time, book_id, issue_req, return_req,
                 book_available, issue_done, return_done, error);

        clk = 0;
        rst = 1;
        issue_req = 0;
        return_req = 0;
        book_id = 2'b00;

        #10 rst = 0;

        // Issue Book 1
        #10 book_id = 2'b00;
        issue_req = 1;
        #10 issue_req = 0;

        // Issue Book 2
        #30 book_id = 2'b01;
        issue_req = 1;
        #10 issue_req = 0;

        // Return Book 1
        #30 book_id = 2'b00;
        return_req = 1;
        #10 return_req = 0;

        // Issue Book 1 again
        #30 book_id = 2'b00;
        issue_req = 1;
        #10 issue_req = 0;

        // Try issuing Book 2 again (Error)
        #30 book_id = 2'b01;
        issue_req = 1;
        #10 issue_req = 0;

        // Return Book 2
        #30 book_id = 2'b01;
        return_req = 1;
        #10 return_req = 0;

        // Try returning Book 2 again (Error)
        #30 book_id = 2'b01;
        return_req = 1;
        #10 return_req = 0;

        // Invalid Book ID (Error)
        #30 book_id = 2'b11;
        issue_req = 1;
        #10 issue_req = 0;

        #30;
        $display("All test scenarios completed.");
        $finish;

    end

endmodule
```

## 12. Simulation Results

Behavioural simulation is performed using Xilinx Vivado.

![Behavioural Simulation](Image/Simuation.jpeg)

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

**Profiles:**
- **GitHub:** [KavinayaaSrinivasan](https://github.com/KavinayaaSrinivasan)
- **LinkedIn:** [Kavinayaa S](https://www.linkedin.com/in/kavinayaa-srinivasan-7a2411381/)

**Project:** Smart Library Book Issuing and Return Management System Using FSM

**Year:** 2026


