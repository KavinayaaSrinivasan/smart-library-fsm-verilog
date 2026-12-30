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
