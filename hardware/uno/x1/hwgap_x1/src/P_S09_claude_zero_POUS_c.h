#ifdef  DISABLE_EN_ENO_PARAMETERS
  #include "iec_std_FB_no_ENENO_impl.h"
#else
  #include "iec_std_FB_impl.h"
#endif

static void PUMPSTARTDELAY_S09_CLAUDE_ZERO_init__(PUMPSTARTDELAY_S09_CLAUDE_ZERO_data__ *data__, BOOL retain);
#ifndef __POUS_INIT_ONLY__
static void PUMPSTARTDELAY_S09_CLAUDE_ZERO_body__(PUMPSTARTDELAY_S09_CLAUDE_ZERO_data__ *data__);
#endif

static void PUMPSTARTDELAY_S09_CLAUDE_ZERO_init__(PUMPSTARTDELAY_S09_CLAUDE_ZERO_data__ *data__, BOOL retain) {
  __INIT_VAR(data__->EN,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->ENO,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->START_PB,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->STOP_PB,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->PUMP_RUN,__BOOL_LITERAL(FALSE),retain)
  TON_init__(&data__->TONSTARTDELAY,retain);
  __INIT_VAR(data__->RUNLATCH,__BOOL_LITERAL(FALSE),retain)
}

#ifndef __POUS_INIT_ONLY__
// Code part
static void PUMPSTARTDELAY_S09_CLAUDE_ZERO_body__(PUMPSTARTDELAY_S09_CLAUDE_ZERO_data__ *data__) {
  // Control execution
  if (!__GET_VAR(data__->EN)) {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(FALSE));
    return;
  }
  else {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(TRUE));
  }
  // Initialise TEMP variables

  __SET_VAR(data__->TONSTARTDELAY.,IN,,((__GET_VAR(data__->START_PB,) && !(__GET_VAR(data__->STOP_PB,))) && !(__GET_VAR(data__->RUNLATCH,))));
  __SET_VAR(data__->TONSTARTDELAY.,PT,,__time_to_timespec(1, 0, 5, 0, 0, 0));
  TON_body__(&data__->TONSTARTDELAY);
  if (__GET_VAR(data__->STOP_PB,)) {
    __SET_VAR(data__->,RUNLATCH,,__BOOL_LITERAL(FALSE));
  } else if (__GET_VAR(data__->TONSTARTDELAY.Q,)) {
    __SET_VAR(data__->,RUNLATCH,,__BOOL_LITERAL(TRUE));
  };
  __SET_VAR(data__->,PUMP_RUN,,(__GET_VAR(data__->RUNLATCH,) && !(__GET_VAR(data__->STOP_PB,))));

  goto __end;

__end:
  return;
} // PUMPSTARTDELAY_S09_CLAUDE_ZERO_body__() 

#endif




