#ifdef  DISABLE_EN_ENO_PARAMETERS
  #include "iec_std_FB_no_ENENO_impl.h"
#else
  #include "iec_std_FB_impl.h"
#endif

static void TWOHANDCONTROL_S13_HUMAN_REF_init__(TWOHANDCONTROL_S13_HUMAN_REF_data__ *data__, BOOL retain);
#ifndef __POUS_INIT_ONLY__
static void TWOHANDCONTROL_S13_HUMAN_REF_body__(TWOHANDCONTROL_S13_HUMAN_REF_data__ *data__);
#endif

static void TWOHANDCONTROL_S13_HUMAN_REF_init__(TWOHANDCONTROL_S13_HUMAN_REF_data__ *data__, BOOL retain) {
  __INIT_VAR(data__->EN,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->ENO,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->LEFT_PB,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->RIGHT_PB,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->PRESS_RUN,__BOOL_LITERAL(FALSE),retain)
  R_TRIG_init__(&data__->R_TRIG_LEFT,retain);
  R_TRIG_init__(&data__->R_TRIG_RIGHT,retain);
  TON_init__(&data__->TMR_SYNC,retain);
  __INIT_VAR(data__->SYNC_ACTIVE,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->READY_TO_ARM,__BOOL_LITERAL(TRUE),retain)
}

#ifndef __POUS_INIT_ONLY__
// Code part
static void TWOHANDCONTROL_S13_HUMAN_REF_body__(TWOHANDCONTROL_S13_HUMAN_REF_data__ *data__) {
  // Control execution
  if (!__GET_VAR(data__->EN)) {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(FALSE));
    return;
  }
  else {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(TRUE));
  }
  // Initialise TEMP variables

  __SET_VAR(data__->R_TRIG_LEFT.,CLK,,__GET_VAR(data__->LEFT_PB,));
  R_TRIG_body__(&data__->R_TRIG_LEFT);
  __SET_VAR(data__->R_TRIG_RIGHT.,CLK,,__GET_VAR(data__->RIGHT_PB,));
  R_TRIG_body__(&data__->R_TRIG_RIGHT);
  if ((!(__GET_VAR(data__->LEFT_PB,)) && !(__GET_VAR(data__->RIGHT_PB,)))) {
    __SET_VAR(data__->,READY_TO_ARM,,__BOOL_LITERAL(TRUE));
  };
  if ((__GET_VAR(data__->READY_TO_ARM,) && (__GET_VAR(data__->R_TRIG_LEFT.Q,) || __GET_VAR(data__->R_TRIG_RIGHT.Q,)))) {
    __SET_VAR(data__->,SYNC_ACTIVE,,__BOOL_LITERAL(TRUE));
    __SET_VAR(data__->,READY_TO_ARM,,__BOOL_LITERAL(FALSE));
  };
  __SET_VAR(data__->TMR_SYNC.,IN,,__GET_VAR(data__->SYNC_ACTIVE,));
  __SET_VAR(data__->TMR_SYNC.,PT,,__time_to_timespec(1, 500, 0, 0, 0, 0));
  TON_body__(&data__->TMR_SYNC);
  if (__GET_VAR(data__->TMR_SYNC.Q,)) {
    __SET_VAR(data__->,SYNC_ACTIVE,,__BOOL_LITERAL(FALSE));
  };
  if (((__GET_VAR(data__->SYNC_ACTIVE,) && __GET_VAR(data__->LEFT_PB,)) && __GET_VAR(data__->RIGHT_PB,))) {
    __SET_VAR(data__->,PRESS_RUN,,__BOOL_LITERAL(TRUE));
    __SET_VAR(data__->,SYNC_ACTIVE,,__BOOL_LITERAL(FALSE));
  };
  if ((!(__GET_VAR(data__->LEFT_PB,)) || !(__GET_VAR(data__->RIGHT_PB,)))) {
    __SET_VAR(data__->,PRESS_RUN,,__BOOL_LITERAL(FALSE));
  };

  goto __end;

__end:
  return;
} // TWOHANDCONTROL_S13_HUMAN_REF_body__() 

#endif




