`timescale 1ns/1ps

module qparser_hw_static (
    input  wire          clk,
    input  wire          rst,
    input  wire          in_valid,
    output wire          in_ready,
    input  wire [2047:0] in_header,
    output wire          out_valid,
    input  wire          out_ready,
    output wire [3:0]    out_path_id,
    output wire          out_error,
    output wire [511:0]  out_phv
);
    localparam PATH_ERROR = 4'hF;
    localparam TENANT_W = 12;
    localparam ACTION_DESC_COUNT = 26;
    localparam ACTION_DESC_W = 9;

    localparam [1:0] ROUTE_SHORT = 2'd0;
    localparam [1:0] ROUTE_LONG  = 2'd1;

    localparam [2:0] LONG0_SINGLE_IPV4   = 3'd0;
    localparam [2:0] LONG0_SINGLE_IPV6   = 3'd1;
    localparam [2:0] LONG0_SINGLE_EOMPLS = 3'd2;

    reg              s0_valid;
    reg [2047:0]     s0_header;
    reg [15:0]       s0_pre_key;
    reg [15:0]       s0_short_key;
    reg [15:0]       s0_long0_key;
    reg [15:0]       s0_long1_key;

    reg              s0d_valid;
    reg [2047:0]     s0d_header;
    reg [15:0]       s0d_short_key;
    reg [15:0]       s0d_long0_key;
    reg [15:0]       s0d_long1_key;

    reg              s1_valid;
    reg [2047:0]     s1_header;
    reg [15:0]       s1_short_key;
    reg [15:0]       s1_long0_key;
    reg [15:0]       s1_long1_key;
    reg              s1_pre_hit;
    reg [1:0]        s1_pre_route;

    reg              s1d_valid;
    reg [2047:0]     s1d_header;
    reg              s1d_pre_hit;
    reg [1:0]        s1d_pre_route;
    reg [15:0]       s1d_long1_key;

    reg              s2_valid;
    reg [2047:0]     s2_header;
    reg              s2_pre_hit;
    reg [1:0]        s2_pre_route;
    reg              s2_short_hit;
    reg [1:0]        s2_short_addr;
    reg              s2_long0_hit;
    reg [2:0]        s2_long0_addr;
    reg [15:0]       s2_long1_key;

    reg              s2d_valid;
    reg [2047:0]     s2d_header;
    reg              s2d_pre_hit;
    reg [1:0]        s2d_pre_route;
    reg              s2d_short_hit;
    reg [1:0]        s2d_short_addr;
    reg              s2d_long0_hit;
    reg [2:0]        s2d_long0_addr;

    reg              s3_valid;
    reg [2047:0]     s3_header;
    reg              s3_pre_hit;
    reg [1:0]        s3_pre_route;
    reg              s3_short_hit;
    reg [1:0]        s3_short_addr;
    reg              s3_long0_hit;
    reg [2:0]        s3_long0_addr;
    reg              s3_long1_hit;
    reg [2:0]        s3_long1_addr;

    reg              s4_valid;
    reg [2047:0]     s4_header;
    reg [3:0]        s4_path_id;
    reg              s4_error;

    reg              s5_valid;
    reg [511:0]      s5_phv;
    reg [3:0]        s5_path_id;
    reg              s5_error;

    wire             s5_ready;
    wire             s4_ready;
    wire             s3_ready;
    wire             s2d_ready;
    wire             s2_ready;
    wire             s1d_ready;
    wire             s1_ready;
    wire             s0d_ready;
    wire             s0_ready;

    wire [15:0]      pre_key_from_input;
    wire [15:0]      short_key_from_input;
    wire [15:0]      long0_key_from_input;
    wire [15:0]      long1_key_from_input;
    wire [16*11-1:0] pre_descs_flat;
    wire [16*11-1:0] short_descs_flat;
    wire [16*11-1:0] long0_descs_flat;
    wire [16*11-1:0] long1_descs_flat;
    wire             pre_desc_ready;
    wire             short_desc_ready;
    wire             long0_desc_ready;
    wire             long1_desc_ready;

    wire             pre_table_ready;
    wire             pre_hit_comb;
    wire [1:0]       pre_route_comb;
    wire             short_table_ready;
    wire             short_hit_comb;
    wire [1:0]       short_addr_comb;
    wire             long0_table_ready;
    wire             long0_hit_comb;
    wire [2:0]       long0_addr_comb;
    wire             long1_table_ready;
    wire             long1_hit_comb;
    wire [2:0]       long1_addr_comb;
    wire [1:0]       long1_class_comb;

    wire [3:0]       resolved_path_comb;
    wire             resolved_error_comb;
    wire             s2_is_long;
    wire             s2_to_resolve_valid;
    wire             resolve_use_long;
    wire             resolve_valid;
    wire [2047:0]    resolve_header;
    wire             resolve_pre_hit;
    wire [1:0]       resolve_pre_route;
    wire             resolve_short_hit;
    wire [1:0]       resolve_short_addr;
    wire             resolve_long0_hit;
    wire [2:0]       resolve_long0_addr;
    wire             resolve_long1_hit;
    wire [2:0]       resolve_long1_addr;
    wire [TENANT_W-1:0] tenant_id_comb;
    wire [ACTION_DESC_COUNT*ACTION_DESC_W-1:0] action_descs_comb;
    wire [511:0]     s4_phv_comb;
    wire             tables_ready;

    assign tenant_id_comb = {TENANT_W{1'b0}};
    assign tables_ready = pre_desc_ready & short_desc_ready & long0_desc_ready & long1_desc_ready &
                          pre_table_ready & short_table_ready & long0_table_ready & long1_table_ready;

    qparser_rule_bram #(.DATA_W(16 * 11), .ADDR_W(1), .DEPTH(2), .INIT_FILE("qparser_pre_desc.mem"))
    u_pre_desc_bram (.clk(clk), .rst(rst), .en(1'b1), .addr(1'b0), .data(pre_descs_flat), .ready(pre_desc_ready));

    qparser_rule_bram #(.DATA_W(16 * 11), .ADDR_W(1), .DEPTH(2), .INIT_FILE("qparser_short_desc.mem"))
    u_short_desc_bram (.clk(clk), .rst(rst), .en(1'b1), .addr(1'b0), .data(short_descs_flat), .ready(short_desc_ready));

    qparser_rule_bram #(.DATA_W(16 * 11), .ADDR_W(1), .DEPTH(2), .INIT_FILE("qparser_long0_desc.mem"))
    u_long0_desc_bram (.clk(clk), .rst(rst), .en(1'b1), .addr(1'b0), .data(long0_descs_flat), .ready(long0_desc_ready));

    qparser_rule_bram #(.DATA_W(16 * 11), .ADDR_W(1), .DEPTH(2), .INIT_FILE("qparser_long1_desc.mem"))
    u_long1_desc_bram (.clk(clk), .rst(rst), .en(1'b1), .addr(1'b0), .data(long1_descs_flat), .ready(long1_desc_ready));

    qparser_key_extractor #(.HEADER_W(2048), .OUTPUT_W(16))
    u_pre_key_extractor (.header(in_header), .descs_flat(pre_descs_flat), .key_bits(pre_key_from_input));

    qparser_key_extractor #(.HEADER_W(2048), .OUTPUT_W(16))
    u_short_key_extractor (.header(in_header), .descs_flat(short_descs_flat), .key_bits(short_key_from_input));

    qparser_key_extractor #(.HEADER_W(2048), .OUTPUT_W(16))
    u_long0_key_extractor (.header(in_header), .descs_flat(long0_descs_flat), .key_bits(long0_key_from_input));

    qparser_key_extractor #(.HEADER_W(2048), .OUTPUT_W(16))
    u_long1_key_extractor (.header(in_header), .descs_flat(long1_descs_flat), .key_bits(long1_key_from_input));

    qparser_pre_tcam u_pre_tcam (
        .clk(clk), .rst(rst), .key(s0_pre_key),
        .ready(pre_table_ready), .hit(pre_hit_comb), .route(pre_route_comb)
    );

    qparser_short_tcam u_short_tcam (
        .clk(clk), .rst(rst), .key(s1_short_key),
        .ready(short_table_ready), .hit(short_hit_comb), .addr(short_addr_comb)
    );

    qparser_long0_tcam u_long0_tcam (
        .clk(clk), .rst(rst), .key(s1_long0_key),
        .ready(long0_table_ready), .hit(long0_hit_comb), .addr(long0_addr_comb)
    );

    assign long1_class_comb =
        (s2_long0_addr == LONG0_SINGLE_IPV4)   ? 2'd0 :
        (s2_long0_addr == LONG0_SINGLE_IPV6)   ? 2'd1 :
        (s2_long0_addr == LONG0_SINGLE_EOMPLS) ? 2'd2 : 2'd3;

    qparser_long1_tcam u_long1_tcam (
        .clk(clk), .rst(rst), .long0_class(long1_class_comb), .key(s2_long1_key),
        .ready(long1_table_ready), .hit(long1_hit_comb), .addr(long1_addr_comb)
    );

    qparser_final_resolver u_final_resolver (
        .pre_hit(resolve_pre_hit),
        .pre_route(resolve_pre_route),
        .short_hit(resolve_short_hit),
        .short_addr(resolve_short_addr),
        .long0_hit(resolve_long0_hit),
        .long0_addr(resolve_long0_addr),
        .long1_hit(resolve_long1_hit),
        .long1_addr(resolve_long1_addr),
        .path_id(resolved_path_comb),
        .error(resolved_error_comb)
    );

    qparser_action_table #(
        .DESC_COUNT(ACTION_DESC_COUNT),
        .DESC_W(ACTION_DESC_W),
        .TENANT_W(TENANT_W),
        .INIT_FILE("qparser_action_table.mem")
    ) u_action_table (
        .clk(clk),
        .rst(rst),
        .tenant_id(tenant_id_comb),
        .path_id(resolved_path_comb),
        .action_descs(action_descs_comb)
    );

    qparser_phv_builder u_phv_builder (
        .header(s4_header),
        .action_descs(action_descs_comb),
        .path_id(s4_path_id),
        .error(s4_error),
        .phv(s4_phv_comb)
    );

    assign s5_ready = out_ready | ~s5_valid;
    assign s4_ready = ~s4_valid | s5_ready;
    assign s3_ready = ~s3_valid | s4_ready;
    assign s2d_ready = ~s2d_valid | s3_ready;
    assign s2_is_long = s2_valid & s2_pre_hit & (s2_pre_route == ROUTE_LONG);
    assign s2_to_resolve_valid = s2_valid & ~s2_is_long & ~s3_valid;
    assign s2_ready = ~s2_valid | (s2_is_long ? s2d_ready : (s4_ready & ~s3_valid));
    assign s1d_ready = ~s1d_valid | s2_ready;
    assign s1_ready = ~s1_valid | s1d_ready;
    assign s0d_ready = ~s0d_valid | s1_ready;
    assign s0_ready = (~s0_valid | s0d_ready) & tables_ready;

    assign resolve_use_long = s3_valid;
    assign resolve_valid = s3_valid | s2_to_resolve_valid;
    assign resolve_header = resolve_use_long ? s3_header : s2_header;
    assign resolve_pre_hit = resolve_use_long ? s3_pre_hit : s2_pre_hit;
    assign resolve_pre_route = resolve_use_long ? s3_pre_route : s2_pre_route;
    assign resolve_short_hit = resolve_use_long ? s3_short_hit : s2_short_hit;
    assign resolve_short_addr = resolve_use_long ? s3_short_addr : s2_short_addr;
    assign resolve_long0_hit = resolve_use_long ? s3_long0_hit : s2_long0_hit;
    assign resolve_long0_addr = resolve_use_long ? s3_long0_addr : s2_long0_addr;
    assign resolve_long1_hit = resolve_use_long ? s3_long1_hit : 1'b0;
    assign resolve_long1_addr = resolve_use_long ? s3_long1_addr : 3'd7;

    assign in_ready = s0_ready;
    assign out_valid = s5_valid;
    assign out_path_id = s5_path_id;
    assign out_error = s5_error;
    assign out_phv = s5_phv;

    always @(posedge clk) begin
        if (rst) begin
            s0_valid <= 1'b0;
            s0d_valid <= 1'b0;
            s1_valid <= 1'b0;
            s1d_valid <= 1'b0;
            s2_valid <= 1'b0;
            s2d_valid <= 1'b0;
            s3_valid <= 1'b0;
            s4_valid <= 1'b0;
            s5_valid <= 1'b0;
            s5_path_id <= PATH_ERROR;
            s5_error <= 1'b0;
            s5_phv <= {512{1'b0}};
        end else begin
            if (s5_ready) begin
                s5_valid <= s4_valid;
                if (s4_valid) begin
                    s5_path_id <= s4_path_id;
                    s5_error <= s4_error;
                    s5_phv <= s4_phv_comb;
                end
            end

            if (s4_ready) begin
                s4_valid <= resolve_valid;
                if (resolve_valid) begin
                    s4_header <= resolve_header;
                    s4_path_id <= resolved_path_comb;
                    s4_error <= resolved_error_comb;
                end
            end

            if (s3_ready) begin
                s3_valid <= s2d_valid;
                if (s2d_valid) begin
                    s3_header <= s2d_header;
                    s3_pre_hit <= s2d_pre_hit;
                    s3_pre_route <= s2d_pre_route;
                    s3_short_hit <= s2d_short_hit;
                    s3_short_addr <= s2d_short_addr;
                    s3_long0_hit <= s2d_long0_hit;
                    s3_long0_addr <= s2d_long0_addr;
                    s3_long1_hit <= long1_hit_comb;
                    s3_long1_addr <= long1_addr_comb;
                end
            end

            if (s2d_ready) begin
                s2d_valid <= s2_valid & s2_is_long;
                if (s2_valid & s2_is_long) begin
                    s2d_header <= s2_header;
                    s2d_pre_hit <= s2_pre_hit;
                    s2d_pre_route <= s2_pre_route;
                    s2d_short_hit <= s2_short_hit;
                    s2d_short_addr <= s2_short_addr;
                    s2d_long0_hit <= s2_long0_hit;
                    s2d_long0_addr <= s2_long0_addr;
                end
            end

            if (s2_ready) begin
                s2_valid <= s1d_valid;
                if (s1d_valid) begin
                    s2_header <= s1d_header;
                    s2_pre_hit <= s1d_pre_hit;
                    s2_pre_route <= s1d_pre_route;
                    s2_short_hit <= short_hit_comb;
                    s2_short_addr <= short_addr_comb;
                    s2_long0_hit <= long0_hit_comb;
                    s2_long0_addr <= long0_addr_comb;
                    s2_long1_key <= s1d_long1_key;
                end
            end

            if (s1d_ready) begin
                s1d_valid <= s1_valid;
                if (s1_valid) begin
                    s1d_header <= s1_header;
                    s1d_pre_hit <= s1_pre_hit;
                    s1d_pre_route <= s1_pre_route;
                    s1d_long1_key <= s1_long1_key;
                end
            end

            if (s1_ready) begin
                s1_valid <= s0d_valid;
                if (s0d_valid) begin
                    s1_header <= s0d_header;
                    s1_short_key <= s0d_short_key;
                    s1_long0_key <= s0d_long0_key;
                    s1_long1_key <= s0d_long1_key;
                    s1_pre_hit <= pre_hit_comb;
                    s1_pre_route <= pre_route_comb;
                end
            end

            if (s0d_ready) begin
                s0d_valid <= s0_valid;
                if (s0_valid) begin
                    s0d_header <= s0_header;
                    s0d_short_key <= s0_short_key;
                    s0d_long0_key <= s0_long0_key;
                    s0d_long1_key <= s0_long1_key;
                end
            end

            if (s0_ready) begin
                s0_valid <= in_valid;
                if (in_valid) begin
                    s0_header <= in_header;
                    s0_pre_key <= pre_key_from_input;
                    s0_short_key <= short_key_from_input;
                    s0_long0_key <= long0_key_from_input;
                    s0_long1_key <= long1_key_from_input;
                end
            end
        end
    end
endmodule
