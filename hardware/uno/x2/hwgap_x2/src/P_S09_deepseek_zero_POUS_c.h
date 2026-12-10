#ifdef  DISABLE_EN_ENO_PARAMETERS
  #include "iec_std_FB_no_ENENO_impl.h"
#else
  #include "iec_std_FB_impl.h"
#endif

static void PUMPSTARTDELAY_S09_DEEPSEEK_ZERO_init__(PUMPSTARTDELAY_S09_DEEPSEEK_ZERO_data__ *data__, BOOL retain);
#ifndef __POUS_INIT_ONLY__
static void PUMPSTARTDELAY_S09_DEEPSEEK_ZERO_body__(PUMPSTARTDELAY_S09_DEEPSEEK_ZERO_data__ *data__);
#endif

static void PUMPSTARTDELAY_S09_DEEPSEEK_ZERO_init__(PUMPSTARTDELAY_S09_DEEPSEEK_ZERO_data__ *data__, BOOL retain) {
  __INIT_VAR(data__->EN,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->ENO,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->START_PB,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->STOP_PB,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->PUMP_RUN,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->DELAY_COUNT,__INT_LITERAL(0),retain)
  __INIT_VAR(data__->RUN_STATE,__BOOL_LITERAL(FALSE),retain)
}

#ifndef __POUS_INIT_ONLY__
// Code part
static void PUMPSTARTDELAY_S09_DEEPSEEK_ZERO_body__(PUMPSTARTDELAY_S09_DEEPSEEK_ZERO_data__ *data__) {
  // Control execution
  if (!__GET_VAR(data__->EN)) {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(FALSE));
    return;
  }
  else {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(TRUE));
  }
  // Initialise TEMP variables

  if (__GET_VAR(data__->STOP_PB,)) {
    __SET_VAR(data__->,RUN_STATE,,__BOOL_LITERAL(FALSE));
    __SET_VAR(data__->,DELAY_COUNT,,__INT_LITERAL(0));
  } else if (!(__GET_VAR(data__->RUN_STATE,))) {
    if (__GET_VAR(data__->START_PB,)) {
      __SET_VAR(data__->,DELAY_COUNT,,(__GET_VAR(data__->DELAY_COUNT,) + __INT_LITERAL(1)));
      if ((__GET_VAR(data__->DELAY_COUNT,) >= __INT_LITERAL(50))) {
        __SET_VAR(data__->,RUN_STATE,,__BOOL_LITERAL(TRUE));
        __SET_VAR(data__->,DELAY_COUNT,,__INT_LITERAL(0));
      };
    } else {
      __SET_VAR(data__->,DELAY_COUNT,,__INT_LITERAL(0));
    };
  };
  __SET_VAR(data__->,PUMP_RUN,,__GET_VAR(data__->RUN_STATE,));

  goto __end;

__end:
  return;
} // PUMPSTARTDELAY_S09_DEEPSEEK_ZERO_body__() 

#endif




