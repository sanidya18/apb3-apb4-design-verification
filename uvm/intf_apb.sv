//=========================================//
//               INTERFACE                 //
//=========================================//

`include "defines_apb.sv"

interface intf_apb( input PCLK);

    logic                       PRESETn;
    logic                       PSELx;
    logic                       PENABLE;
    logic [(`ADDR_WIDTH-1):0]   PADDR;
    logic [(`DATA_WIDTH-1):0]   PWDATA;
    logic                       PWRITE;
    logic [2:0]                 PPROT;
    logic [(`DATA_WIDTH/8-1):0] PSTRB;

    logic [(`DATA_WIDTH-1):0]   PRDATA;
    logic                       PREADY;
    logic                       PSLVERR;


    clocking drv_cb@(posedge PCLK);
        default input #1 output #0;

        output PRESETn;

        output PSELx;
        output PENABLE;
        output PADDR;
        output PWDATA;
        output PWRITE;
        output PPROT;
        output PSTRB;

        input PRDATA;
        input PREADY;
        input PSLVERR;

    endclocking

    clocking mon_cb@(posedge PCLK);
        default input #1 output #0;

        input PRESETn;

        input PSELx;
        input PENABLE;
        input PADDR;
        input PWDATA;
        input PWRITE;
        input PPROT;
        input PSTRB;

        input PRDATA;
        input PREADY;
        input PSLVERR;

    endclocking

    always@(posedge PCLK) begin

        $display($time,"\t////////////////////////////////////////////////        [INTERFACE]         //////////////////////////////////////////////////");
        $display($time,"\t ===> [Driver onto interface] \t  |PRESETn: %0d|, |PSELx: %d|, |PENABLE: %0d|, |PADDR: %0d|, |PWRITE: %0d|, |PPROT: %0d|, |PSTRB: %0d|",PRESETn,PSELx,PENABLE,PADDR,PWRITE,PPROT,PSTRB);
        $display($time,"\t ===> [DUT onto Interface]    \t  |PRDATA: %0H|, |PREADY: %0d|, |PSLVERR: %0d|",PRDATA,PREADY,PSLVERR );
        $display($time,"\t/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////\n");
    end

endinterface
