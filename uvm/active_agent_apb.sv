//======================================//
//          ACTIVE  AGENT               //
//======================================//

class active_agent_apb extends uvm_agent;

    `uvm_component_utils(active_agent_apb)   // factory registration

    //---- instances ----//

    seq_item_apb      h_seq;
    input_monitor_apb h_ipmon;
    sqr_apb           h_sqr;
    driver_apb        h_drv;

    uvm_analysis_export #(seq_item_apb) aa_export;

    //------------------------------------//
    //     CONSTRUCTOR FUNCTION           //
    //------------------------------------//

    function new(string Name="active_agent_apb", uvm_component parent);
        super.new(Name,parent);
    endfunction

    //-------------------------------------//


    //----------------------------------------//
    //          BUILD   PHASE                 //
    //----------------------------------------//

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        aa_export = new("aa_export",this);

        h_ipmon = input_monitor_apb::type_id::create("h_ipmon",this);
        h_sqr = sqr_apb::type_id::create("h_sqr",this);
        h_drv = driver_apb::type_id::create("h_drv",this);

    endfunction

    //----------------------------------------//


    //-------------------------------------------//
    //          CONNECT  PHASE                   //
    //-------------------------------------------//

    function void connect_phase( uvm_phase phase);
        super.connect_phase(phase);

        h_ipmon.m_port.connect(this.aa_export);
        h_drv.seq_item_port.connect(h_sqr.seq_item_export);

    endfunction

    //--------------------------------------------//


endclass
