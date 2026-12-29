//==================================================//
//                SEQUENCE -  ( TESTCASES )         //
//==================================================//

class seq_apb_base extends uvm_sequence #(seq_item_apb);

  `uvm_object_utils(seq_apb_base)                  // Factory registration

  function new(string n = "seq_apb_base");
    super.new(n);
  endfunction

  ////////////////////////////////////////
  //          HELPER  TASKS             //
  ////////////////////////////////////////

//===================================================================//
  // HELPER 1: phase of the CURRENT transfer
  // same req -> only e_state/PSELx/PENABLE change, addr/data stay
//===================================================================//

  task send_phase(STATE_e e_phase);
    if (req == null)
      `uvm_fatal("SEQ_APB", "send_phase called before any reset/transfer item was created")

    start_item(req);

    if (!req.randomize(e_state, PSELx, PENABLE) with { e_state == local::e_phase; })
      `uvm_error("SEQ_APB", "SEND PHASE FAILED")

    finish_item(req);

  endtask

  task idle(int n = 1);
    repeat (n) send_phase(IDLE);
  endtask

  task access();
    send_phase(ACCESS);
  endtask

//===============================================================//


//======================================================//
  // HELPER 2: reset cycle (new item, bus idle)
//======================================================//

  task set_reset(bit rst_n);

    req = seq_item_apb::type_id::create("req");

    start_item(req);

    if (!req.randomize() with { PRESETn == local::rst_n;
                                e_state == IDLE;
                                PSELx   == 1'b0;
                                PENABLE == 1'b0; })
      `uvm_error("SEQ_APB", "RESET TASK FAILED")

    finish_item(req);

  endtask

  //===================================================//



//===================================================//
  // reset assert + release + one idle cycle
//======================================================//
  task init();
    set_reset(1'b0);
    set_reset(1'b1);
    idle();
  endtask
//=====================================================//



//====================================================================//
  // HELPER 3: legal write -> SETUP cycle of a NEW transfer
//===================================================================//

  task wr_legal(SLAVE_SELECT_e slv);
    req = seq_item_apb::type_id::create("req");
    start_item(req);
    if (!req.randomize() with { PRESETn       == 1'b1;
                                e_state       == SETUP;
                                e_mode        == WRITE;
                                e_pselx       == local::slv;
                                e_align       == ALIGNED;
                                e_pprot_confg != I_NS_NP; })
      `uvm_error("SEQ_APB", "WRITE TASK FAILED")
    finish_item(req);
  endtask

//==================================================================//


//============================================================================//
  // HELPER 4: write to known address -> SETUP cycle of a NEW transfer
//=============================================================================//

  task wr_known(logic [`ADDR_WIDTH-1:0] addr,
                logic [2:0]             pprot,
                STRB_e                  strb_kind = STRB_FULL);
    req = seq_item_apb::type_id::create("req");
    start_item(req);
    if (!req.randomize() with { PRESETn == 1'b1;
                                e_state == SETUP;
                                e_mode  == WRITE;
                                PADDR   == local::addr;
                                PPROT   == local::pprot;
                                e_strb  == local::strb_kind; })
      `uvm_error("SEQ_APB", "WRITE KNOWN TASK FAILED")
    finish_item(req);
  endtask

//==========================================================================//

//==============================================================//
  // HELPER 5: read back -> SETUP cycle of a NEW transfer
//==============================================================//

  task read_back(logic [`ADDR_WIDTH-1:0] addr,
                 logic [2:0]             pprot);
    req = seq_item_apb::type_id::create("req");
    start_item(req);
    if (!req.randomize() with { PRESETn == 1'b1;
                                e_state == SETUP;
                                e_mode  == READ;
                                PADDR   == local::addr;
                                PPROT   == local::pprot;
                                e_strb  == STRB_NONE; })
      `uvm_error("SEQ_APB", "READBACK TASK FAILED")
    finish_item(req);
  endtask

//=============================================================//

////////////////////////////////////////////////////////////////
//           END OF HELPER TASKS
///////////////////////////////////////////////////////////////

endclass



////////////////////////////////////////////////////////////////////
//             ALL TESTCASES - as individual classes
////////////////////////////////////////////////////////////////////



//==================================================//
//   TESTCASE 1: APB4 write + read back              //
//==================================================//

class seq_TC_1_APB4_WR_RD extends seq_apb_base;

  `uvm_object_utils(seq_TC_1_APB4_WR_RD)

  function new(string n = "seq_TC_1_APB4_WR_RD");
    super.new(n);
  endfunction

  task body();
    init();
    repeat (1) begin
      wr_legal(APB4_SLAVE);
      access();
     // idle();

      read_back(req.PADDR, req.PPROT);
      access();
      //idle();
    end
  endtask

endclass

//============= END OF TESTCASE [1] =======================//

//==================================================//
//   TESTCASE 2: APB3 write + read bacK              //
//==================================================//

class seq_TC_2_APB3_WR_RD extends seq_apb_base;

  `uvm_object_utils(seq_TC_2_APB3_WR_RD)

  function new(string n = "seq_TC_2_APB3_WR_RD");
    super.new(n);
  endfunction

  task body();
    init();
    repeat (1) begin
      wr_legal(APB3_SLAVE);
      access();
      idle();

      read_back(req.PADDR, req.PPROT);
      access();
     // idle();
    end
  endtask

endclass

//============= END OF TESTCASE [2] =======================//


////////////////////////////////////////////////////////////////
//             END OF ALL TESTCASES
///////////////////////////////////////////////////////////////
