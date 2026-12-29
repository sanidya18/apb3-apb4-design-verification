////////////////////////////////////////////////////////////////////


//=============================================//
//      Sequence item - Transaction            //
//=============================================//

class seq_item_apb extends uvm_sequence_item;

    `uvm_object_utils(seq_item_apb)              //  factory registration


    //------------------------------------------//
    //       Constructor function - object      //
    //------------------------------------------//

    function new( string n = "seq_item_apb");
        super.new(n);
    endfunction

    //-----------------------------------------//


    //------------------------------//
    //        OUTPUTS               //
    //------------------------------//

    bit [`DATA_WIDTH-1:0]   PRDATA;
    bit                     PREADY;
    bit                     PSLVERR;

    //------------------------------//


    //--------------------------------//
    //           INPUTS               //
    //--------------------------------//

    rand bit                      PRESETn;
    rand bit                      PSELx;
    rand bit                      PENABLE;
    rand  bit [`ADDR_WIDTH-1:0]   PADDR;
    rand  bit [`DATA_WIDTH-1:0]   PWDATA;
    rand  bit                     PWRITE;
    rand  bit [2:0]               PPROT;
    rand  bit [`DATA_WIDTH/8-1:0] PSTRB;

    //---------------------------------//


    //-----------------------------------//
    //        Constraints List           //
    //-----------------------------------//

    extern constraint ORDER_CON;
    extern constraint ENUM_RANGES_CON;
    extern constraint PADDR_CON;
    extern constraint PSTRB_CON;
    extern constraint ERROR_DIST;
    extern constraint RESET_CON;

    //----------------------------------//


    rand PPROT_CONFIG_e   e_pprot_confg;
    rand PADDR_REGIONS_e  e_paddr_reg;
    rand SLAVE_SELECT_e   e_pselx;
    rand MODE_e           e_mode;
    rand STRB_e           e_strb;
    rand ALIGN_e          e_align;
    rand STATE_e          e_state;

    //--------------------------------------//


endclass

//======    END OF seq_item_apb CLASS    ===========//



////////////////////////////////////////////////////////////////
//                EXTERNAL CONSTRAINTS
////////////////////////////////////////////////////////////////


//=======================================================//
//             SOLVE ORDER CONSTRAINT                    //
//=======================================================//

constraint seq_item_apb::ORDER_CON {

    solve e_state                 before PSELx,PENABLE;
    solve e_pselx, e_pprot_confg  before e_paddr_reg;
    solve e_paddr_reg, e_align    before PADDR;
    solve e_mode                  before e_strb;
    solve e_strb                  before PSTRB;

}

//============= END OF SOLVE ORDER CONSTRAINT ============//

//================================//
//     PRESETn  Constraint        //
//================================//

constraint seq_item_apb::RESET_CON {

    soft PRESETn == 1'b1;                         // normal tests- no reset; reset tests override with PRESETn == 0
    (PRESETn == 1'b0) -> (e_state == IDLE);       // requester in reset drives IDLE

}

//===== END OF PRESET CON ========//

//======================================================//
//          ENUMS CONFIG RANGES CONSTRAINT              //
//======================================================//

constraint seq_item_apb::ENUM_RANGES_CON {
    if(PRESETn) {
    //---------------- PADDR -------------------------------------------//
        (e_paddr_reg == PADDR_400_4095) -> (PADDR inside {[400:4095]});
        (e_paddr_reg == PADDR_200_399 ) -> (PADDR inside {[200:399]});
        (e_paddr_reg == PADDR_100_199 ) -> (PADDR inside {[100:199]});
        (e_paddr_reg == PADDR_0_99    ) -> (PADDR inside {[0:99]});
        (e_paddr_reg == PADDR_INVALID ) -> (PADDR >= 4096);
    //----------------------------------------------------------------//

    //-----------------PPROT ------------------------------//
        (e_pprot_confg == D_S_NP )  -> (PPROT == 3'b000);
        (e_pprot_confg == D_S_P  )  -> (PPROT == 3'b001);
        (e_pprot_confg == D_NS_NP)  -> (PPROT == 3'b010);
        (e_pprot_confg == D_NS_P )  -> (PPROT == 3'b011);
        (e_pprot_confg == I_S_NP )  -> (PPROT == 3'b100);
        (e_pprot_confg == I_S_P  )  -> (PPROT == 3'b101);
        (e_pprot_confg == I_NS_NP)  -> (PPROT == 3'b110);
        (e_pprot_confg == I_NS_P)   -> (PPROT == 3'b111);
    //---------------------------------------------------//

    //-------------- PWRITE ------------------------//
        (e_mode == READ)  -> (PWRITE == 1'b0);
        (e_mode == WRITE)  -> (PWRITE == 1'b1);
    //---------------------------------------------//


    //-------------------- ALIGNMENT ---------------------//
        (e_align == ALIGNED && (`DATA_WIDTH/8 == 4 )) -> (PADDR[1:0] == 2'b00);
        (e_align == ALIGNED && (`DATA_WIDTH/8 == 2 )) -> (PADDR[0]   == 1'b0);
    // (e_align == ALIGNED && (`DATA_WIDTH/8 == 1 )) -> (PADDR[0]   != 1'b0);
        (e_align == UNALIGNED)                        -> (PADDR[1:0] != 2'b00);
    //-----------------------------------------------------//


    //------------------- STATE / PHASE --------------------------//

        if(e_state == IDLE)
        {
            PSELx == 1'b0;
            PENABLE == 1'b0;
        }
        else if(e_state == SETUP)
        {
            PSELx == 1'b1;
            PENABLE == 1'b0;
        }
        else
        {
            PSELx == 1'b1;
            PENABLE == 1'b1;
        }
    //-----------------------------------------------------------//

    //-------------------------------PSTRB---------------------------------------------//

        if(`DATA_WIDTH/8 == 4)
        {
            if(e_strb == STRB_FULL)
                PSTRB == '1;
            else if (e_strb == STRB_NONE)
                PSTRB == '0;
            else if(e_strb == STRB_SINGLE_LANE)
                $countones(PSTRB) == 1;                   // no of ones should be 1.   ex: 4'b0010
            else $countones(PSTRB) inside {2,3};  // no of ones should be 2,3. ex: 4'b0101
        }


        else if(`DATA_WIDTH/8 == 2)
        {
            if(e_strb == STRB_FULL)
                PSTRB == '1;
            else if (e_strb == STRB_NONE)
                PSTRB == '0;
            else if(e_strb == STRB_SINGLE_LANE)
                $countones(PSTRB) == 1;                   // no of ones should be 1.   ex: 2'b01
            else $countones(PSTRB) inside {1,2};  // no of ones should be 1,2.
        }


        else if(`DATA_WIDTH/8 == 1)
        {

            if(e_strb == STRB_FULL)
                PSTRB == '1;
            else if (e_strb == STRB_NONE)
                PSTRB == '0;
            else if(e_strb == STRB_SINGLE_LANE)
                $countones(PSTRB) == 1;                   // no of ones should be 1.
            else $countones(PSTRB) inside {0,1};  // no of ones should be 0,1.

        }
    //--------------------------------------------------------------------------------------//

    }
}
//=================== END OF ENUM RANGES CONSTRAINT  ==========================//



//=============================================================//
//       (SLAVE + PPROT) PADDR REGION CONSTRAINTS              //
//=============================================================//

constraint seq_item_apb::PADDR_CON {


    (e_pselx == APB3_SLAVE) -> (e_paddr_reg == PADDR_400_4095);

    (e_pselx == APB4_SLAVE && e_pprot_confg inside {D_NS_NP, D_NS_P, D_S_NP, I_NS_P, I_S_NP}) -> (e_paddr_reg == PADDR_200_399);
    (e_pselx == APB4_SLAVE && e_pprot_confg == I_S_P)             -> (e_paddr_reg inside {PADDR_100_199, PADDR_200_399});
    (e_pselx == APB4_SLAVE && e_pprot_confg == D_S_P)             -> (e_paddr_reg inside {PADDR_0_99, PADDR_200_399});
    (e_pselx == APB4_SLAVE && e_pprot_confg == I_NS_NP)           -> (e_paddr_reg == PADDR_INVALID);

}

//========== END OF PADDR REGION CONSTRAINTS ================//




//================================================================//
//         PWRITE - PSTRB CONSTRAINTS                             //
//================================================================//

constraint seq_item_apb::PSTRB_CON {


    (e_pselx == APB4_SLAVE && e_mode == READ) -> (e_strb inside {STRB_NONE,STRB_READ_INVALID} );
    (e_pselx == APB4_SLAVE && e_mode == WRITE)-> (e_strb inside {STRB_FULL,STRB_NONE,STRB_SINGLE_LANE,STRB_RAND});


    (e_pselx == APB3_SLAVE && e_mode == WRITE) -> (e_strb == STRB_FULL);
    (e_pselx == APB3_SLAVE && e_mode == READ)  -> (e_strb == STRB_NONE);

}

//============  END OF PSTRB CONSTRAINT  =====================//




//============================================//                  // ERROR CASES - UNALIGNED ADDR, READ PSTRB, I_NS_NP PROT REGION has no access to any region.
//        ERROR DISTRIBUTION                  //
//============================================//

constraint seq_item_apb::ERROR_DIST {

    e_pselx       dist { APB4_SLAVE := 60, APB3_SLAVE := 40 };
    e_pprot_confg dist { D_S_P := 20, I_S_P := 20, D_S_NP := 10, D_NS_NP := 10, D_NS_P := 10,
                         I_S_NP := 10, I_NS_P := 10, I_NS_NP := 10 };

    e_align       dist { ALIGNED := 90, UNALIGNED := 10 };


    if (e_mode == READ) e_strb dist { STRB_NONE := 85, STRB_READ_INVALID := 15 };
    else                e_strb dist { STRB_FULL := 35, STRB_NONE := 15, STRB_SINGLE_LANE := 30, STRB_RAND := 20 };


    $countones({ e_align == UNALIGNED, e_paddr_reg == PADDR_INVALID, e_strb == STRB_READ_INVALID }) <= 1;  // at a time only 1 or less than 1 of these cases should occur.

}

//==========  END OF ERROR DIST ====================//
