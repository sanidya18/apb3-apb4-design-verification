//============================//
//        ENVIRONMENT         //
//============================//

class env_apb extends uvm_env;

  `uvm_component_utils(env_apb)

  active_agent_apb   h_agent;
  passive_agent_apb  h_pagent;
  scoreboard_apb     h_sb;

  function new(string Name = "env_apb", uvm_component parent);
    super.new(Name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    h_agent  = active_agent_apb ::type_id::create("h_agent",  this);
    h_pagent = passive_agent_apb::type_id::create("h_pagent", this);
    h_sb     = scoreboard_apb   ::type_id::create("h_sb",     this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    h_agent.aa_export.connect (h_sb.sb_imp_imon);
    h_pagent.pa_export.connect(h_sb.sb_imp_omon);
  endfunction
endclass
