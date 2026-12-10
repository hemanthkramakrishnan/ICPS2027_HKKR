#ifdef  DISABLE_EN_ENO_PARAMETERS
  #include "iec_std_FB_no_ENENO_impl.h"
#else
  #include "iec_std_FB_impl.h"
#endif

static void TWOHANDCONTROL_S13_CLAUDE_ONE_init__(TWOHANDCONTROL_S13_CLAUDE_ONE_data__ *data__, BOOL retain);
#ifndef __POUS_INIT_ONLY__
static void TWOHANDCONTROL_S13_CLAUDE_ONE_body__(TWOHANDCONTROL_S13_CLAUDE_ONE_data__ *data__);
#endif

static void TWOHANDCONTROL_S13_CLAUDE_ONE_init__(TWOHANDCONTROL_S13_CLAUDE_ONE_data__ *data__, BOOL retain) {
  __INIT_VAR(data__->EN,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->ENO,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->LEFT_PB,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->RIGHT_PB,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->PRESS_RUN,__BOOL_LITERAL(FALSE),retain)
  TON_init__(&data__->WINDOW,retain);
  __INIT_VAR(data__->ARMED,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->ANYPRESSED,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->BOTHPRESSED,__BOOL_LITERAL(FALSE),retain)
}

#ifndef __POUS_INIT_ONLY__
// Code part
static void TWOHANDCONTROL_S13_CLAUDE_ONE_body__(TWOHANDCONTROL_S13_CLAUDE_ONE_data__ *data__) {
  // Control execution
  if (!__GET_VAR(data__->EN)) {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(FALSE));
    return;
  }
  else {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(TRUE));
  }
  // Initialise TEMP variables

  __SET_VAR(data__->,ANYPRESSED,,(__GET_VAR(data__->LEFT_PB,) || __GET_VAR(data__->RIGHT_PB,)));
  __SET_VAR(data__->,BOTHPRESSED,,(__GET_VAR(data__->LEFT_PB,) && __GET_VAR(data__->RIGHT_PB,)));
  __SET_VAR(data__->WINDOW.,IN,,__GET_VAR(data__->ANYPRESSED,));
  __SET_VAR(data__->WINDOW.,PT,,__time_to_timespec(1, 500, 0, 0, 0, 0));
  TON_body__(&data__->WINDOW);
  if (!(__GET_VAR(data__->ANYPRESSED,))) {
    __SET_VAR(data__->,ARMED,,__BOOL_LITERAL(TRUE));
  };
  if (((__GET_VAR(data__->BOTHPRESSED,) && __GET_VAR(data__->ARMED,)) && !(__GET_VAR(data__->WINDOW.Q,)))) {
    __SET_VAR(data__->,PRESS_RUN,,__BOOL_LITERAL(TRUE));
    __SET_VAR(data__->,ARMED,,__BOOL_LITERAL(FALSE));
  };
  if ((__GET_VAR(data__->WINDOW.Q,) && !(__GET_VAR(data__->PRESS_RUN,)))) {
    __SET_VAR(data__->,ARMED,,__BOOL_LITERAL(FALSE));
  };
  if (!(__GET_VAR(data__->BOTHPRESSED,))) {
    __SET_VAR(data__->,PRESS_RUN,,__BOOL_LITERAL(FALSE));
  };

  goto __end;

__end:
  return;
} // TWOHANDCONTROL_S13_CLAUDE_ONE_body__() 

#endif




