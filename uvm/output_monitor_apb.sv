//==================================//
//       OUTPUT MONITOR             //
//==================================//

class output_monitor_apb extends uvm_monitor ;

    `uvm_component_utils(output_monitor_apb)

    //---- instances----------//
    virtual intf_apb h_intf;
    seq_item_apb     h_seq;

    uvm_analysis_port #(seq_item_apb) m_oport;


    //-----------------------//
    // constructor function  //
    //-----------------------//

    function new(string n = "output_monitor_apb", uvm_component parent);
        super.new(n,parent);
    endfunction

    //-----------------------//


    //-----------------------//
    //      Build Phase      //
    //-----------------------//

    function void build_phase (uvm_phase phase);
        super.build_phase(phase);

        h_seq = seq_item_apb::type_id::create("h_seq");
        m_oport = new("m_oport",this);

        if(!uvm_config_db #(virtual intf_apb)::get(this,"","virtual_interface",h_intf))
            `uvm_fatal("[** OP MON INSTANCE FAILED **]", $sformatf("=====> OP MON - INTERFACE CONNECTION FAILED"));

    endfunction

    //-----------------------//


    //------------------------//
    //      Run Phase         //
    //------------------------//

    task run_phase (uvm_phase phase);

        forever @(h_intf.mon_cb)
        begin

            h_seq.PSELx    =  h_intf.mon_cb.PSELx;
            h_seq.PENABLE  =  h_intf.mon_cb.PENABLE;
            h_seq.PRESETn  =  h_intf.mon_cb.PRESETn;

            if(h_seq.PRESETn && h_seq.PSELx && h_seq.PENABLE)
            begin

                h_seq.PADDR   = h_intf.mon_cb.PADDR;
                h_seq.PWRITE  = h_intf.mon_cb.PWRITE;
                h_seq.PREADY  = h_intf.mon_cb.PREADY;
                h_seq.PSLVERR = h_intf.mon_cb.PSLVERR;
                h_seq.PRDATA  = h_intf.mon_cb.PRDATA;

                $display($time,":\t-------[OP MON] : RUNNING ------");
                $display($time,":\t (1) samples DUT signals from intf. ");
                $display($time,":\t  | PADDR: %0D | | PWRITE: %0D | ", h_seq.PADDR, h_seq.PWRITE);
                $display($time,":\t  | PREADY: %0D| | PSLVERR: %0D | | PRDATA: %0H|", h_seq.PREADY, h_seq.PSLVERR, h_seq.PRDATA);
                $display($time,":\t--------------------------------\n");

                m_oport.write(h_seq);
            end
        end

    endtask
    //-------------------------------//

endclass
