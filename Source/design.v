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
