`uvm_analysis_imp_decl(_imon)

class scoreboard_apb extends uvm_scoreboard;
  `uvm_component_utils(scoreboard_apb)

  uvm_analysis_imp_imon #(seq_item_apb, scoreboard_apb) sb_imp_imon;  // expected
  uvm_analysis_imp      #(seq_item_apb, scoreboard_apb) sb_imp_omon;  // actual

  seq_item_apb exp, act;
  int pass, fail;

  function new(string n = "scoreboard_apb", uvm_component parent);
    super.new(n, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    sb_imp_imon = new("sb_imp_imon", this);
    sb_imp_omon = new("sb_imp_omon", this);
  endfunction

  function void write_imon(seq_item_apb t); exp = t; check(); endfunction
  function void write     (seq_item_apb t); act = t; check(); endfunction

  // runs when BOTH have arrived for this cycle
  function void check();
    if (exp == null || act == null) return;      // other one not here yet

    if (act.PREADY) begin                        // only completed transfers
      if (exp.PREADY  === act.PREADY  &&
          exp.PSLVERR === act.PSLVERR &&
          (exp.PWRITE || exp.PRDATA === act.PRDATA)) begin
        pass++;
        $display("[SB] PASS : PADDR=%0d PRDATA=%h", act.PADDR, act.PRDATA);
      end
      else begin
        fail++;
        $display("[SB] FAIL : PADDR=%0d exp PRDATA=%h act PRDATA=%h exp PSLVERR=%0b act PSLVERR=%0b",
                 act.PADDR, exp.PRDATA, act.PRDATA, exp.PSLVERR, act.PSLVERR);
      end
    end

    exp = null; act = null;                      // clear for next cycle
  endfunction

  function void report_phase(uvm_phase phase);
    $display("PASS: %0d  FAIL: %0d", pass, fail);
  endfunction
endclass
