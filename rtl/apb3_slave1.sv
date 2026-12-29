module apb3_slave1 #(
    parameter ADDR_WIDTH = 32,
    parameter DATA_WIDTH = 32,
    parameter WAIT_CYCLES = 3
) (
//-------- Slave 1 inputs------------------//
    input  logic                  S1_PCLK,
    input  logic                  S1_PRESETn,
    input  logic                  S1_PSELx,
    input  logic                  S1_PENABLE,
    input  logic [ADDR_WIDTH-1:0] S1_PADDR,
    input  logic [DATA_WIDTH-1:0] S1_PWDATA,
    input  logic                  S1_PWRITE,
//-------------------------------------------//

//--------- Slave 1 outputs -----------------//
    output logic [DATA_WIDTH-1:0] S1_PRDATA,
    output logic                  S1_PREADY,
    output logic                  S1_PSLVERR
//------------------------------------------//
);

localparam WAIT_COUNT = (WAIT_CYCLES <= 1)? 1:$clog2(WAIT_CYCLES + 1);

//------------ Temporary Registers ------------------//
    logic [ADDR_WIDTH-1:0] temp_PADDR;
    logic [DATA_WIDTH-1:0] temp_PWDATA;
    logic                  temp_PWRITE;
//---------------------------------------------------//

//----------- BUS - STATE INDICATOR( in waveform)--------//
    typedef enum logic [1:0] {
        IDLE   = 2'd0,
        SETUP  = 2'd1,
        ACCESS = 2'd2
    } bus_state_e;

    bus_state_e bus_state;
//---------------------------------------------------//

//---------- INTERNAL SIGNALS------------------------//

    logic [WAIT_COUNT-1:0]  wait_count_reg;

// byte addresses 400 to 4095 -> word index = PADDR[ADDR_WIDTH-1:2] = 100 to 1023
    logic [DATA_WIDTH-1:0] mem [100:1023];

    logic setup;
    logic access;
    logic addr_valid;
    logic align_valid;
    logic temp_addr_valid;
    logic temp_align_valid;
    logic trans_done;
    logic signal_mismatch;


    assign setup = S1_PSELx && !S1_PENABLE;
    assign access = S1_PSELx && S1_PENABLE;

    assign addr_valid  = (S1_PADDR >= 400) && (S1_PADDR <= 4095);

// word access must be 4-byte aligned
    assign align_valid = (S1_PADDR[1:0] == 2'b00);

// same checks on the address saved in the setup cycle (used for the write)
    assign temp_addr_valid  = (temp_PADDR >= 400) && (temp_PADDR <= 4095);
    assign temp_align_valid = (temp_PADDR[1:0] == 2'b00);

// PREADY is 1 at the last cycle of access phase after wait cycles reached
// Output PREADY - comb logic
    assign S1_PREADY = access && (wait_count_reg == WAIT_CYCLES);

// read/write trans is completed when PREADY is 1 in access phase
    assign trans_done = access && S1_PREADY;

// checking if signals have changed from setup to access and in access
    assign signal_mismatch = (temp_PADDR != S1_PADDR) || (temp_PWRITE != S1_PWRITE) || (S1_PWRITE && ( temp_PWDATA != S1_PWDATA));

// state indicator - waveform
    always@(*) begin
        if(access)
            bus_state = ACCESS;
        else if(setup)
            bus_state = SETUP;
        else
            bus_state = IDLE;
    end

//========  SETUP CYCLE ==========//

    always@(posedge S1_PCLK or negedge S1_PRESETn)
    begin
        if(!S1_PRESETn)
        begin
            temp_PADDR <= '0;
            temp_PWDATA <= '0;
            temp_PWRITE <= '0;
        end

        else if(setup)
        begin
            temp_PADDR <= S1_PADDR;
            temp_PWDATA <= S1_PWDATA;
            temp_PWRITE <= S1_PWRITE;
        end
    end
//===================================//


//===== ACCESS CYCLE - Wait counting -------//

    always@(posedge S1_PCLK or negedge S1_PRESETn)
    begin
        if(!S1_PRESETn)
            wait_count_reg <= '0;
        else if(!access || S1_PREADY)
            wait_count_reg <= '0;
        else
             wait_count_reg <= wait_count_reg + 1'b1;
    end

//=========================================//

//===== PSLVERR - Comb logic ===================//

    always@(*)
    begin
        S1_PSLVERR = 1'b0;
        if(trans_done && (!addr_valid || !align_valid || signal_mismatch))
            S1_PSLVERR = 1'b1;
    end

//=============================================//

//===== READING - Comb logic ==================//

    always@(*)
    begin
        S1_PRDATA = '0;
        if(trans_done && !S1_PWRITE && addr_valid && align_valid)
            S1_PRDATA = mem[S1_PADDR[ADDR_WIDTH-1:2]];
    end

//===========================================//

//======= WRITING - seq logic (uses the values saved in setup) ===============//

    always@(posedge S1_PCLK)
    begin
        if(trans_done && temp_PWRITE && temp_addr_valid && temp_align_valid && !signal_mismatch)
            mem[temp_PADDR[ADDR_WIDTH-1:2]] <= temp_PWDATA;
    end
//==========================================//

endmodule
