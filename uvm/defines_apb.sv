`define ADDR_WIDTH   32
`define DATA_WIDTH   32
`define WAIT_CYCLES  2
//--------------------------------------------------------//

//---------------- enums ---------------------------------//
typedef enum { PADDR_400_4095, PADDR_200_399, PADDR_100_199, PADDR_0_99, PADDR_INVALID } PADDR_REGIONS_e;

typedef enum { D_S_NP,
               D_S_P,
               D_NS_NP,
               D_NS_P,
               I_S_NP,
               I_S_P,
               I_NS_NP,
               I_NS_P
             } PPROT_CONFIG_e;

typedef enum { APB3_SLAVE, APB4_SLAVE } SLAVE_SELECT_e;

typedef enum { WRITE, READ } MODE_e;

typedef enum { STRB_FULL, STRB_NONE, STRB_SINGLE_LANE, STRB_RAND, STRB_READ_INVALID } STRB_e;

typedef enum { ALIGNED, UNALIGNED } ALIGN_e;

typedef enum { IDLE, SETUP, ACCESS } STATE_e;
//--------------------------------------------------------//
