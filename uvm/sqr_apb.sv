//==========================================================//
//                 SEQUENCER                                //
//==========================================================//


class sqr_apb extends uvm_sequencer#(seq_item_apb);

    `uvm_component_utils(sqr_apb)

    //---------------------------------------------------//
    //          constructor function                     //
    //---------------------------------------------------//

    function new(string Name="sqr_apb",uvm_component parent);
        super.new(Name,parent);
    endfunction

    //---------------------------------------------------//


endclass
