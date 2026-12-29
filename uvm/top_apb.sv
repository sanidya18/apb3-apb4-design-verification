`include "apb3_slave1.sv"
`include "apb4_slave2.sv"
`include "apb_bus_top.sv"
`include "defines_apb.sv"


module top_apb;
    import Package_apb::*;
    import uvm_pkg::*;

    bit clk;
    always #5 clk = ~clk;

    intf_apb h_intf(clk);


    apb_bus_top #(.ADDR_WIDTH(`ADDR_WIDTH),
                  .DATA_WIDTH(`DATA_WIDTH),
                  .WAIT_CYCLES_S1(`WAIT_CYCLES),
                  .WAIT_CYCLES_S2(`WAIT_CYCLES)
                 ) BUS ( .PCLK(h_intf.PCLK),
                         .PRESETn(h_intf.PRESETn),
                         .PSELx(h_intf.PSELx),
                         .PENABLE(h_intf.PENABLE),
                         .PADDR(h_intf.PADDR),
                         .PWDATA(h_intf.PWDATA),
                         .PWRITE(h_intf.PWRITE),
                         .PPROT(h_intf.PPROT),
                         .PSTRB(h_intf.PSTRB),
                         .PREADY(h_intf.PREADY),
                         .PRDATA(h_intf.PRDATA),
                         .PSLVERR(h_intf.PSLVERR)
                 );


    initial begin

        uvm_config_db #(virtual intf_apb)::set(null,"*","virtual_interface",h_intf);

        uvm_top.run_test("test_apb");
    end

endmodule
