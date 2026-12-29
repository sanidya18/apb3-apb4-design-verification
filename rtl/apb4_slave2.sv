module apb4_slave2 #(
    parameter ADDR_WIDTH = 32,
    parameter DATA_WIDTH = 32,
    parameter WAIT_CYCLES = 3
) (
//-------- Slave 2 inputs------------------//
    input  logic                    S2_PCLK,
    input  logic                    S2_PRESETn,
    input  logic                    S2_PSELx,
    input  logic                    S2_PENABLE,
    input  logic [ADDR_WIDTH-1:0]   S2_PADDR,
    input  logic [DATA_WIDTH-1:0]   S2_PWDATA,
    input  logic                    S2_PWRITE,
    input  logic [2:0]              S2_PPROT,
    input  logic [DATA_WIDTH/8-1:0] S2_PSTRB,
//-------------------------------------------//

//--------- Slave 2 outputs -----------------//
    output logic [DATA_WIDTH-1:0]   S2_PRDATA,
    output logic                    S2_PREADY,
    output logic                    S2_PSLVERR
//------------------------------------------//
);

localparam WAIT_COUNT = (WAIT_CYCLES <= 1)? 1:$clog2(WAIT_CYCLES + 1); // width

//------------ Temporary Registers ------------------//
    logic [ADDR_WIDTH-1:0]   temp_PADDR;
    logic [DATA_WIDTH-1:0]   temp_PWDATA;
    logic                    temp_PWRITE;
    logic [2:0]              temp_PPROT;
    logic [DATA_WIDTH/8-1:0] temp_PSTRB;
//---------------------------------------------------//

//----------- BUS - STATE INDICATOR( in waveform)--------//
    typedef enum logic [1:0] {
        IDLE   = 2'd0,
        SETUP  = 2'd1,
        ACCESS = 2'd2
    } bus_state_e;

    bus_state_e bus_state;
//---------------------------------------------------//

//-------------- INTERNAL SIGNALS-------------------//

    logic [WAIT_COUNT-1:0] wait_count_reg;

// byte addresses 0 to 399 -> word index = PADDR[ADDR_WIDTH-1:2] = 0 to 99
    logic [DATA_WIDTH-1:0] mem [0:99];

    logic setup;
    logic access;
    logic addr_valid;
    logic align_valid;
    logic pprot_valid;
    logic pstrb_valid;
    logic temp_addr_valid;
    logic temp_align_valid;
    logic temp_pprot_valid;
    logic wait_done;
    logic trans_done;
    logic signal_mismatch;

//-----------------------------------------------//


    assign setup = S2_PSELx && !S2_PENABLE;
    assign access = S2_PSELx && S2_PENABLE;

    assign addr_valid  = (S2_PADDR <= 399);

// word access must be 4-byte aligned
    assign align_valid = (S2_PADDR[1:0] == 2'b00);

    assign pstrb_valid = S2_PWRITE || (S2_PSTRB == '0);

// same checks on the address saved in the setup cycle (used for the write)
    assign temp_addr_valid  = (temp_PADDR <= 399);
    assign temp_align_valid = (temp_PADDR[1:0] == 2'b00);

    // flag to indicate wait count is reached
    assign wait_done  = (wait_count_reg == WAIT_CYCLES);

    // PREADY Comb logic
    assign S2_PREADY = access && wait_done;

    assign trans_done = access && wait_done;

    assign signal_mismatch = (temp_PADDR != S2_PADDR) || (temp_PWRITE != S2_PWRITE) || (temp_PPROT != S2_PPROT) || (S2_PWRITE && ((temp_PWDATA != S2_PWDATA) || (temp_PSTRB != S2_PSTRB)));


    //---- state indicator
    always@(*)
    begin
        if(access)
            bus_state = ACCESS;
        else if(setup)
            bus_state = SETUP;
        else
            bus_state = IDLE;
    end
    //--------------------

    //----- pprot valid flag-----------//
    always@(*)
    begin
        pprot_valid = 1'b0;
        if(S2_PADDR <=99)
            pprot_valid = (S2_PPROT == 3'b001);
        else if(S2_PADDR <= 199)
            pprot_valid = (S2_PPROT == 3'b101);
        else if(S2_PADDR <= 399)
            pprot_valid = (S2_PPROT != 3'b110);     // all except I_NS_NP
    end
    //---------------------------------//

    //----- pprot valid flag on the saved address and pprot -----------//
    always@(*)
    begin
        temp_pprot_valid = 1'b0;
        if(temp_PADDR <=99)
            temp_pprot_valid = (temp_PPROT == 3'b001);
        else if(temp_PADDR <= 199)
            temp_pprot_valid = (temp_PPROT == 3'b101);
        else if(temp_PADDR <= 399)
            temp_pprot_valid = (temp_PPROT != 3'b110);     // all except I_NS_NP
    end
    //---------------------------------//


    //======== SETUP CYCLE ============//

    always@(posedge S2_PCLK or negedge S2_PRESETn)
    begin
        if(!S2_PRESETn)
            begin
            temp_PADDR  <= '0;
            temp_PWDATA <= '0;
            temp_PWRITE <= '0;
            temp_PPROT  <= '0;
            temp_PSTRB  <= '0;
            end
        else if(setup)
        begin
            temp_PADDR  <= S2_PADDR;
            temp_PWDATA <= S2_PWDATA;
            temp_PWRITE <= S2_PWRITE;
            temp_PPROT  <= S2_PPROT;
            temp_PSTRB  <= S2_PSTRB;
        end
    end
//=======================================//

//========= ACCESS CYCLE ==============//

    always@(posedge S2_PCLK or negedge S2_PRESETn)
    begin
        if(!S2_PRESETn)
            wait_count_reg <= '0;
        else if(!access || wait_done)
            wait_count_reg <= '0;
        else
            wait_count_reg <= wait_count_reg + 1'b1;
    end

//=====================================//

//======== PSLVERR - Comb Logic ===========//

    always@(*)
    begin
        S2_PSLVERR = 1'b0;
        if(trans_done && (!addr_valid || !align_valid || !pprot_valid || !pstrb_valid || signal_mismatch))
            S2_PSLVERR = 1'b1;
    end

//=========================================//

//======= READING - Comb Logic ============//

    always@(*)
    begin
        S2_PRDATA = '0;
        if(trans_done && !S2_PWRITE && addr_valid && align_valid && pprot_valid && pstrb_valid)
            S2_PRDATA = mem[S2_PADDR[ADDR_WIDTH-1:2]];
    end

//=========================================//


//======= WRITING - Seq Logic (uses the values saved in setup) =============//

    always@(posedge S2_PCLK)
    begin
        if (trans_done && temp_PWRITE && temp_addr_valid && temp_align_valid && temp_pprot_valid && !signal_mismatch)
        begin
            for(int i=0; i<DATA_WIDTH/8; i++)
            begin
                if(temp_PSTRB[i])
                    mem[temp_PADDR[ADDR_WIDTH-1:2]][8*i +: 8] <= temp_PWDATA[8*i +: 8];
            end
        end
    end
//=======================================//

endmodule
