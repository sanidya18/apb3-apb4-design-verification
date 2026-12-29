//============================//
//        INPUT MONITOR (APB)      //
//============================//



class input_monitor_apb extends uvm_monitor;

    `uvm_component_utils(input_monitor_apb)    // factory registration

    //---- instances-------//
    virtual intf_apb   h_intf;
    seq_item_apb       h_seq;

    uvm_analysis_port #(seq_item_apb) m_port;

    //---  Input mon internal registers ----------//

    logic [`DATA_WIDTH-1:0]         model_mem [int];
    int                             loc;
    int                             wait_cnt;

    //------- values latched in the SETUP cycle -------//
    logic [`ADDR_WIDTH-1:0]         s_PADDR;
    logic                           s_PWRITE;
    logic [`DATA_WIDTH-1:0]         s_PWDATA;
    logic [`DATA_WIDTH/8-1:0]       s_PSTRB;
    logic [2:0]                     s_PPROT;
    //------------------------------------------------//


    //-------------------------//
    //  constructor function   //
    //-------------------------//
    function new(string n = "input_monitor_apb", uvm_component parent);
        super.new(n,parent);
    endfunction
    //-------------------------//


    //------------------------//
    //    Build phase         //
    //------------------------//
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        m_port = new("m_port", this);

        if(!uvm_config_db #(virtual intf_apb)::get(this,"","virtual_interface",h_intf))
            `uvm_fatal("[** INP MON INSTANCE FAILED **]", $sformatf("=====> INP MON - INTERFACE CONNECTION FAILED"));

    endfunction
    //-------------------------//


    /////////////////////////////////////////////
    //           Helper Tasks                  //
    /////////////////////////////////////////////

    //===================================================//
    //  Helper Task 1:   ERROR CONDITION FUNCTION        //
    //===================================================//
    function bit error_cond();

        logic [`ADDR_WIDTH-1:0] addr = h_intf.mon_cb.PADDR;
        bit apb4 = (addr < 400);

        //--- request signal changed after SETUP ---//
        if (addr != s_PADDR || h_intf.mon_cb.PWRITE != s_PWRITE)                 return 1;
        if (h_intf.mon_cb.PWRITE && h_intf.mon_cb.PWDATA != s_PWDATA)             return 1;

        if (apb4 && h_intf.mon_cb.PPROT != s_PPROT)                              return 1;
        if (apb4 && h_intf.mon_cb.PWRITE && h_intf.mon_cb.PSTRB != s_PSTRB)       return 1;
        //---------------------------------------------------------//

        //--- ADDR ERR ---//
        if (addr % (`DATA_WIDTH/8) != 0)                                      return 1;   // unaligned
        if (addr >= 4096)                                                     return 1;   // out of range
        //------------------//

        //--- APB4 only: PSTRB on read, PPROT per region ---//
        if (apb4)
        begin
            if (!h_intf.mon_cb.PWRITE && h_intf.mon_cb.PSTRB != 0)                return 1;
            if (addr inside {[0:99]}    && h_intf.mon_cb.PPROT != 3'b001)        return 1;   // D_S_P only
            if (addr inside {[100:199]} && h_intf.mon_cb.PPROT != 3'b101)        return 1;   // I_S_P only
            if (addr inside {[200:399]} && h_intf.mon_cb.PPROT == 3'b110)        return 1;   // I_NS_NP no access
        end
        //------------------------------------------------------//

        return 0;

    endfunction
    //===================================================//


    //==================================================//
    // Helper Task 2:  at RESET - wait_cnt = 0
    //==================================================//

    task RST_WT_CNT();
        begin
            wait_cnt = 0;
        end
    endtask

    //================================================//


    //==================================================//
    //  Helper Task 3: store values in SETUP            //
    //==================================================//

    task STORE_SETUP();

        begin
            s_PADDR  = h_intf.mon_cb.PADDR;
            s_PWRITE = h_intf.mon_cb.PWRITE;
            s_PWDATA = h_intf.mon_cb.PWDATA;
            s_PSTRB  = h_intf.mon_cb.PSTRB;
            s_PPROT  = h_intf.mon_cb.PPROT;
            wait_cnt = 0;
        end

    endtask

    //===============================================//

    //====================================================//
    //   Helper Task 5: DISPLAY                           //
    //====================================================//

    task DISPLAY();
        begin
            $display($time,":\t------ [INP MON] : RUNNING -------");
            $display($time,":\t (1) inputs sampled from interface ");
            $display($time,":\t (2) outputs computed and sent to SB ");
            $display($time,":\t |PRDATA: %0H| |PSLVERR: %0D| |PREADY: %0D| ",h_seq.PRDATA, h_seq.PSLVERR, h_seq.PREADY );
            $display($time,":\t model_mem[%0d] = %0h ", loc, model_mem[loc]);
            $display($time,":\t ---------------------------------\n");
        end
    endtask

    //=====================================================//


    //===============================================//
    //  Helper Task 4: ACCESS phase write/read       //
    //===============================================//

    task ACCESS();

        begin
            h_seq.PADDR   = h_intf.mon_cb.PADDR;
            h_seq.PWRITE  = h_intf.mon_cb.PWRITE;
            h_seq.PREADY  = 0;
            h_seq.PSLVERR = 0;
            h_seq.PRDATA  = 0;

            //--- wait cycles: PREADY low ---//
            if (wait_cnt < `WAIT_CYCLES) wait_cnt++;

            //--- last cycle: PREADY high ---//
            else
            begin
                h_seq.PREADY  = 1;
                h_seq.PSLVERR = error_cond();
                loc = s_PADDR / (`DATA_WIDTH/8);

                if (!h_seq.PSLVERR)
                begin
                    //--- write: update model memory ---//
                    if (s_PWRITE)
                    begin
                        if (s_PADDR < 400)                               // APB4: byte lanes by PSTRB
                            for (int i = 0; i < `DATA_WIDTH/8; i++)
                            begin
                                if (s_PSTRB[i])
                                    model_mem[loc][8*i +: 8] = s_PWDATA[8*i +: 8];
                            end
                        else                                             // APB3: full word
                            model_mem[loc] = s_PWDATA;
                    end

                    //--- read: expected data from model memory ---//
                    else

                        h_seq.PRDATA = model_mem[loc];

                end

                wait_cnt = 0;
            end
            // DISPLAY();
        end
    endtask
    //=================================================================================//

    /////////////////////////////////////////////////////
    //          END OF HELPER TASKS                    //
    /////////////////////////////////////////////////////


    //--------------------------//
    //     Run  Phase           //
    //--------------------------//

    task run_phase(uvm_phase phase);
        super.run_phase(phase);

        forever@(h_intf.mon_cb)
        begin

            h_seq = seq_item_apb::type_id::create("h_seq");

            h_seq.PSELx    =  h_intf.mon_cb.PSELx;
            h_seq.PENABLE  =  h_intf.mon_cb.PENABLE;
            h_seq.PRESETn  =  h_intf.mon_cb.PRESETn;


            if (!h_seq.PRESETn)
                RST_WT_CNT();

            if (h_seq.PSELx && !h_seq.PENABLE)
                STORE_SETUP();

            else if (h_seq.PSELx && h_seq.PENABLE)
            begin
                ACCESS();
                m_port.write(h_seq);
                DISPLAY();
            end

        end
    endtask
    //---------------------------//

endclass
