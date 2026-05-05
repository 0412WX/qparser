`timescale 1ns/1ps

module qparser_final_resolver (
    input  wire       pre_hit,
    input  wire [1:0] pre_route,
    input  wire       short_hit,
    input  wire [1:0] short_addr,
    input  wire       long0_hit,
    input  wire [2:0] long0_addr,
    input  wire       long1_hit,
    input  wire [2:0] long1_addr,
    output reg  [3:0] path_id,
    output reg        error
);
    localparam [3:0] PATH_ERROR = 4'hF;

    localparam [1:0] ROUTE_SHORT = 2'd0;
    localparam [1:0] ROUTE_LONG  = 2'd1;

    localparam [2:0] LONG0_SINGLE_IPV4   = 3'd0;
    localparam [2:0] LONG0_SINGLE_IPV6   = 3'd1;
    localparam [2:0] LONG0_SINGLE_EOMPLS = 3'd2;
    localparam [2:0] LONG0_SECOND_MPLS_A = 3'd3;
    localparam [2:0] LONG0_SECOND_MPLS_B = 3'd4;

    localparam [2:0] LONG1_BYPASS_IPV4   = 3'd0;
    localparam [2:0] LONG1_BYPASS_IPV6   = 3'd1;
    localparam [2:0] LONG1_BYPASS_EOMPLS = 3'd2;
    localparam [2:0] LONG1_IPV4          = 3'd3;
    localparam [2:0] LONG1_IPV6          = 3'd4;
    localparam [2:0] LONG1_EOMPLS        = 3'd5;

    always @* begin
        path_id = PATH_ERROR;
        error = 1'b1;

        if (!pre_hit) begin
            path_id = PATH_ERROR;
            error = 1'b1;
        end else if (pre_route == ROUTE_SHORT) begin
            if (short_hit) begin
                case (short_addr)
                    2'd0: begin path_id = 4'd0; error = 1'b0; end
                    2'd1: begin path_id = 4'd1; error = 1'b0; end
                    default: begin path_id = PATH_ERROR; error = 1'b1; end
                endcase
            end
        end else if (pre_route == ROUTE_LONG) begin
            if (long0_hit && long1_hit) begin
                case (long0_addr)
                    LONG0_SINGLE_IPV4: begin
                        if (long1_addr == LONG1_BYPASS_IPV4) begin
                            path_id = 4'd2;
                            error = 1'b0;
                        end
                    end
                    LONG0_SINGLE_IPV6: begin
                        if (long1_addr == LONG1_BYPASS_IPV6) begin
                            path_id = 4'd3;
                            error = 1'b0;
                        end
                    end
                    LONG0_SINGLE_EOMPLS: begin
                        if (long1_addr == LONG1_BYPASS_EOMPLS) begin
                            path_id = 4'd6;
                            error = 1'b0;
                        end
                    end
                    LONG0_SECOND_MPLS_A,
                    LONG0_SECOND_MPLS_B: begin
                        case (long1_addr)
                            LONG1_IPV4:   begin path_id = 4'd4; error = 1'b0; end
                            LONG1_IPV6:   begin path_id = 4'd5; error = 1'b0; end
                            LONG1_EOMPLS: begin path_id = 4'd7; error = 1'b0; end
                            default: begin path_id = PATH_ERROR; error = 1'b1; end
                        endcase
                    end
                    default: begin path_id = PATH_ERROR; error = 1'b1; end
                endcase
            end
        end
    end
endmodule
