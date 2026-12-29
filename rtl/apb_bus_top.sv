module apb_bus_top #(
    parameter ADDR_WIDTH     = 32,
    parameter DATA_WIDTH     = 32,
    parameter WAIT_CYCLES_S1 = 3,
    parameter WAIT_CYCLES_S2 = 3
) (
//-------- Requester (master) side inputs ------------//
    input  logic                    PCLK,
    input  logic                    PRESETn,
    input  logic                    PSELx,
    input  logic                    PENABLE,
    input  logic [ADDR_WIDTH-1:0]   PADDR,
    input  logic [DATA_WIDTH-1:0]   PWDATA,
    input  logic                    PWRITE,
    input  logic [2:0]              PPROT,
    input  logic [DATA_WIDTH/8-1:0] PSTRB,
//----------------------------------------------------//

//-------- Requester (master) side outputs -----------//
    output logic [DATA_WIDTH-1:0]   PRDATA,
    output logic                    PREADY,
    output logic                    PSLVERR
//----------------------------------------------------//
);

//-------------- INTERNAL SIGNALS-------------------//

    logic                  S1_PSELx;
    logic [DATA_WIDTH-1:0] S1_PRDATA;
    logic                  S1_PREADY;
    logic                  S1_PSLVERR;

    logic                  S2_PSELx;
    logic [DATA_WIDTH-1:0] S2_PRDATA;
    logic                  S2_PREADY;
    logic                  S2_PSLVERR;

//-----------------------------------------------//


//===== SLAVE SELECT - Comb Logic ============//

    assign S2_PSELx = PSELx && (PADDR <= 399);
    assign S1_PSELx = PSELx && (PADDR >= 400);

//============================================//


//===== SLAVE 1 - APB3 =======================//

    apb3_slave1 #(
        .ADDR_WIDTH (ADDR_WIDTH),
        .DATA_WIDTH (DATA_WIDTH),
        .WAIT_CYCLES(WAIT_CYCLES_S1)
    ) SLAVE1 (
        .S1_PCLK    (PCLK),
        .S1_PRESETn (PRESETn),
        .S1_PSELx   (S1_PSELx),
        .S1_PENABLE (PENABLE),
        .S1_PADDR   (PADDR),
        .S1_PWDATA  (PWDATA),
        .S1_PWRITE  (PWRITE),
        .S1_PRDATA  (S1_PRDATA),
        .S1_PREADY  (S1_PREADY),
        .S1_PSLVERR (S1_PSLVERR)
    );

//============================================//


//===== SLAVE 2 - APB4 =======================//

    apb4_slave2 #(
        .ADDR_WIDTH (ADDR_WIDTH),
        .DATA_WIDTH (DATA_WIDTH),
        .WAIT_CYCLES(WAIT_CYCLES_S2)
    ) SLAVE2 (
        .S2_PCLK    (PCLK),
        .S2_PRESETn (PRESETn),
        .S2_PSELx   (S2_PSELx),
        .S2_PENABLE (PENABLE),
        .S2_PADDR   (PADDR),
        .S2_PWDATA  (PWDATA),
        .S2_PWRITE  (PWRITE),
        .S2_PPROT   (PPROT),
        .S2_PSTRB   (PSTRB),
        .S2_PRDATA  (S2_PRDATA),
        .S2_PREADY  (S2_PREADY),
        .S2_PSLVERR (S2_PSLVERR)
    );

//============================================//


//===== RETURN PATH - Comb Logic =============//

    always@(*)
    begin
        PRDATA  = '0;
        PREADY  = 1'b0;
        PSLVERR = 1'b0;

        if(S1_PSELx)
        begin
            PRDATA  = S1_PRDATA;
            PREADY  = S1_PREADY;
            PSLVERR = S1_PSLVERR;
        end
        else if(S2_PSELx)
        begin
            PRDATA  = S2_PRDATA;
            PREADY  = S2_PREADY;
            PSLVERR = S2_PSLVERR;
        end
    end

//============================================//

endmodule
