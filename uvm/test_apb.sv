//============================//
//        TEST                //
//============================//


class test_apb extends uvm_test;

    //----------------------------//
    //  Factory registration      //
    //----------------------------//

    `uvm_component_utils(test_apb)

    //----------------------------//

    env_apb              h_env;
    seq_apb_base         h_seq_base;

    seq_TC_1_APB4_WR_RD      h_seq_TC_1_APB4_WR_RD;
    seq_TC_2_APB3_WR_RD      h_seq_TC_2_APB3_WR_RD;

    //-------------------------------------------------------------//
    //                 constructor   function                      //
    //-------------------------------------------------------------//
    function new(string name = "test_apb", uvm_component parent);
        super.new(name,parent);

    endfunction
    //-------------------------------------------------------------//


    //---------------------------------------------//
    //                build phase                  //
    //---------------------------------------------//
    function void build_phase( uvm_phase phase);
        super.build_phase(phase);

        h_env  = env_apb::type_id::create("h_env",this);

        h_seq_base = seq_apb_base::type_id::create("h_seq_base");

        h_seq_TC_1_APB4_WR_RD = seq_TC_1_APB4_WR_RD::type_id::create("h_seq_TC_1_APB4_WR_RD");
        h_seq_TC_2_APB3_WR_RD = seq_TC_2_APB3_WR_RD::type_id::create("h_seq_TC_2_APB3_WR_RD");

    endfunction
    //----------------------------------------------//



    //---------------------------------------------//
    //              connect phase                  //
    //---------------------------------------------//
    function void connect_phase( uvm_phase phase);
        super.connect_phase(phase);
    endfunction
    //---------------------------------------------//


    //-------------------------------------------//
    //                 run phase                 //
    //-------------------------------------------//

    task run_phase(uvm_phase phase);
        super.run_phase(phase);


        phase.raise_objection(this,"raised test objection");

        $display($time,":\t //**********==================================================*********//");
        $display($time,":\t //              TESTCASE1: APB4 write + read back                      //");
        $display($time,":\t //**********==================================================*********//\n");

        h_seq_TC_1_APB4_WR_RD.start(h_env.h_agent.h_sqr);

        $display($time,":\t //**********========== END OF TESTCASE 1 =====================*********//\n");


        $display($time,":\t //**********==================================================*********//");
        $display($time,":\t //              TESTCASE2: APB3 write + read back                      //");
        $display($time,":\t //**********==================================================*********//\n");

        h_seq_TC_2_APB3_WR_RD.start(h_env.h_agent.h_sqr);

        $display($time,":\t //**********========== END OF TESTCASE 2 =====================*********//\n");


        phase.drop_objection(this,"dropped test objection");


    endtask

    //----------------------------------------------//



endclass
