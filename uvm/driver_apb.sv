//=================================//
//           DRIVER                //
//=================================//


class driver_apb extends uvm_driver #(seq_item_apb);

    `uvm_component_utils(driver_apb)           //  Factory Registration

    virtual intf_apb h_intf;


    //---------------------------------//
    //   constructor   function        //
    //---------------------------------//

    function new(string n = "driver_apb", uvm_component parent);
        super.new(n,parent);
    endfunction

    //---------------------------------//


    //----------------------------------//
    //        BUILD  PHASE              //
    //----------------------------------//

    function void build_phase( uvm_phase phase);
        super.build_phase(phase);
        if(!uvm_config_db #(virtual intf_apb)::get(this,"","virtual_interface",h_intf))
            `uvm_fatal("[** DRIVER INSTANCE FAILED **]", $sformatf("=====> DRIVER INTERFACE CONNECTION FAILED"));

    endfunction

    //----------------------------------//


    //-----------------------------------//
    //           RUN PHASE               //
    //-----------------------------------//

    task run_phase(uvm_phase phase);
        super.run_phase(phase);

        @(h_intf.drv_cb);                                   //  align to clock ONCE

        forever begin

            seq_item_port.get_next_item(req);

            `uvm_info("[** DRIVER RUN PHASE **]", "[DRIVER] - got item", UVM_MEDIUM)
            $display($time, ":\t ---------------------- [DRIVER] - %s PHASE ---------------------", req.e_state.name());
            $display($time, ":\t  |PRESETn = %0d | |PSELx: %0d | |PENABLE: %0d|", req.PRESETn, req.PSELx, req.PENABLE);
            $display($time, ":\t  |PADDR = %0d | |PWDATA: %0h | |PWRITE: %0d|", req.PADDR, req.PWDATA, req.PWRITE);
            $display($time, ":\t  |PPROT: %0d | |PSTRB: %0d|\n", req.PPROT, req.PSTRB);

            //---------- drive ----------//
            h_intf.drv_cb.PRESETn <= req.PRESETn;
            h_intf.drv_cb.PSELx   <= req.PSELx;
            h_intf.drv_cb.PENABLE <= req.PENABLE;
            h_intf.drv_cb.PADDR   <= req.PADDR;
            h_intf.drv_cb.PWRITE  <= req.PWRITE;
            h_intf.drv_cb.PWDATA  <= req.PWDATA;
            h_intf.drv_cb.PSTRB   <= req.PSTRB;
            h_intf.drv_cb.PPROT   <= req.PPROT;

            @(h_intf.drv_cb);                                 // (3) one clock: DUT samples this cycle

            if (req.e_state == ACCESS)                        // (4) hold ACCESS until PREADY
                while (!h_intf.drv_cb.PREADY) @(h_intf.drv_cb);

            seq_item_port.item_done();                        // (5) next item driven immediately
        end

    endtask //----------------------------------------------------------------------------//

endclass
