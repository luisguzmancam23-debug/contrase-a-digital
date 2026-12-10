`default_nettype none

module tt_um_example (
    input  wire [7:0] ui_in,    // ui_in[3:0]=Usuario, ui_in[7:4]=Referencia
    output wire [7:0] uo_out,   // uo_out[0]=Autorizado, uo_out[1]=Denegado, uo_out[2]=Configurada
    input  wire [7:0] uio_in,   // uio_in[0]=BTN0(guardar), uio_in[1]=BTN1(validar), uio_in[2]=BTN2(reiniciar)
    output wire [7:0] uio_out,
    output wire [7:0] uio_oe,
    input  wire       ena,
    input  wire       clk,
    input  wire       rst_n
);

    wire [3:0] pass_user = ui_in[3:0];
    wire [3:0] pass_ref  = ui_in[7:4];

    wire btn0 = uio_in[0];
    wire btn1 = uio_in[1];
    wire btn2 = uio_in[2];

    reg [2:0] b0_prev, b1_prev, b2_prev;
    reg [3:0] stored_pass;
    reg       has_pass;
    reg       auth_led;
    reg       denied_led;

    wire b0_rise = btn0 & ~b0_prev[0];
    wire b1_rise = btn1 & ~b1_prev[0];
    wire b2_rise = btn2 & ~b2_prev[0];

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            b0_prev     <= 3'b000;
            b1_prev     <= 3'b000;
            b2_prev     <= 3'b000;
            stored_pass <= 4'b0000;
            has_pass    <= 1'b0;
            auth_led    <= 1'b0;
            denied_led  <= 1'b0;
        end else if (ena) begin
            b0_prev <= {b0_prev[1:0], btn0};
            b1_prev <= {b1_prev[1:0], btn1};
            b2_prev <= {b2_prev[1:0], btn2};

            if (b2_rise) begin
                has_pass    <= 1'b0;
                stored_pass <= 4'b0000;
                auth_led    <= 1'b0;
                denied_led  <= 1'b0;
            end else if (b0_rise) begin
                stored_pass <= pass_ref;
                has_pass    <= 1'b1;
                auth_led    <= 1'b0;
                denied_led  <= 1'b0;
            end else if (b1_rise) begin
                if (has_pass) begin
                    if (pass_user == stored_pass) begin
                        auth_led   <= 1'b1;
                        denied_led <= 1'b0;
                    end else begin
                        auth_led   <= 1'b0;
                        denied_led <= 1'b1;
                    end
                end else begin
                    auth_led   <= 1'b0;
                    denied_led <= 1'b0;
                end
            end
        end
    end

    assign uo_out[0]   = auth_led;
    assign uo_out[1]   = denied_led;
    assign uo_out[2]   = has_pass;
    assign uo_out[7:3] = 5'b00000;

    assign uio_out = 8'b00000000;
    assign uio_oe  = 8'b00000000;

    wire _unused = &{b0_prev[2:1], b1_prev[2:1], b2_prev[2:1], uio_in[7:3], 1'b0};

endmodule
