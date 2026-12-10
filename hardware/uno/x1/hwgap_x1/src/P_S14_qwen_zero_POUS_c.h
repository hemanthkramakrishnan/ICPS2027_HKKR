#ifdef  DISABLE_EN_ENO_PARAMETERS
  #include "iec_std_FB_no_ENENO_impl.h"
#else
  #include "iec_std_FB_impl.h"
#endif

static void LEVELHYSTERESIS_S14_QWEN_ZERO_init__(LEVELHYSTERESIS_S14_QWEN_ZERO_data__ *data__, BOOL retain);
#ifndef __POUS_INIT_ONLY__
static void LEVELHYSTERESIS_S14_QWEN_ZERO_body__(LEVELHYSTERESIS_S14_QWEN_ZERO_data__ *data__);
#endif

static void LEVELHYSTERESIS_S14_QWEN_ZERO_init__(LEVELHYSTERESIS_S14_QWEN_ZERO_data__ *data__, BOOL retain) {
  __INIT_VAR(data__->EN,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->ENO,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->LEVEL_RAW,0,retain)
  __INIT_VAR(data__->FILL_VALVE,__BOOL_LITERAL(FALSE),retain)
}

#ifndef __POUS_INIT_ONLY__
// Code part
static void LEVELHYSTERESIS_S14_QWEN_ZERO_body__(LEVELHYSTERESIS_S14_QWEN_ZERO_data__ *data__) {
  // Control execution
  if (!__GET_VAR(data__->EN)) {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(FALSE));
    return;
  }
  else {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(TRUE));
  }
  // Initialise TEMP variables

  if ((__GET_VAR(data__->LEVEL_RAW,) <= __INT_LITERAL(409))) {
    __SET_VAR(data__->,FILL_VALVE,,__BOOL_LITERAL(TRUE));
  } else if ((__GET_VAR(data__->LEVEL_RAW,) >= __INT_LITERAL(614))) {
    __SET_VAR(data__->,FILL_VALVE,,__BOOL_LITERAL(FALSE));
  } else {
    __SET_VAR(data__->,FILL_VALVE,,__GET_VAR(data__->FILL_VALVE,));
  };

  goto __end;

__end:
  return;
} // LEVELHYSTERESIS_S14_QWEN_ZERO_body__() 

#endif




