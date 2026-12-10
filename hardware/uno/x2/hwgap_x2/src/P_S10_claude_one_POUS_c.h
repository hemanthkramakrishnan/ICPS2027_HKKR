#ifdef  DISABLE_EN_ENO_PARAMETERS
  #include "iec_std_FB_no_ENENO_impl.h"
#else
  #include "iec_std_FB_impl.h"
#endif

static void ALARMLATCHACK_S10_CLAUDE_ONE_init__(ALARMLATCHACK_S10_CLAUDE_ONE_data__ *data__, BOOL retain);
#ifndef __POUS_INIT_ONLY__
static void ALARMLATCHACK_S10_CLAUDE_ONE_body__(ALARMLATCHACK_S10_CLAUDE_ONE_data__ *data__);
#endif

static void ALARMLATCHACK_S10_CLAUDE_ONE_init__(ALARMLATCHACK_S10_CLAUDE_ONE_data__ *data__, BOOL retain) {
  __INIT_VAR(data__->EN,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->ENO,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->HP_SWITCH,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->ACK_PB,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->HP_ALARM,__BOOL_LITERAL(FALSE),retain)
  R_TRIG_init__(&data__->ACKEDGE,retain);
}

#ifndef __POUS_INIT_ONLY__
// Code part
static void ALARMLATCHACK_S10_CLAUDE_ONE_body__(ALARMLATCHACK_S10_CLAUDE_ONE_data__ *data__) {
  // Control execution
  if (!__GET_VAR(data__->EN)) {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(FALSE));
    return;
  }
  else {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(TRUE));
  }
  // Initialise TEMP variables

  __SET_VAR(data__->ACKEDGE.,CLK,,__GET_VAR(data__->ACK_PB,));
  R_TRIG_body__(&data__->ACKEDGE);
  if (__GET_VAR(data__->HP_SWITCH,)) {
    __SET_VAR(data__->,HP_ALARM,,__BOOL_LITERAL(TRUE));
  } else if (__GET_VAR(data__->ACKEDGE.Q,)) {
    __SET_VAR(data__->,HP_ALARM,,__BOOL_LITERAL(FALSE));
  };

  goto __end;

__end:
  return;
} // ALARMLATCHACK_S10_CLAUDE_ONE_body__() 

#endif




