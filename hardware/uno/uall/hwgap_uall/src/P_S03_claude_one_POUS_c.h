#ifdef  DISABLE_EN_ENO_PARAMETERS
  #include "iec_std_FB_no_ENENO_impl.h"
#else
  #include "iec_std_FB_impl.h"
#endif

static void FLOWTOTALIZER_S03_CLAUDE_ONE_init__(FLOWTOTALIZER_S03_CLAUDE_ONE_data__ *data__, BOOL retain);
#ifndef __POUS_INIT_ONLY__
static void FLOWTOTALIZER_S03_CLAUDE_ONE_body__(FLOWTOTALIZER_S03_CLAUDE_ONE_data__ *data__);
#endif

static void FLOWTOTALIZER_S03_CLAUDE_ONE_init__(FLOWTOTALIZER_S03_CLAUDE_ONE_data__ *data__, BOOL retain) {
  __INIT_VAR(data__->EN,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->ENO,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->FLOW_RAW,0,retain)
  __INIT_VAR(data__->RESET,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->BATCH_DONE,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->BATCH_TARGET,__DINT_LITERAL(50000),retain)
  __INIT_VAR(data__->RAW_MIN,__INT_LITERAL(0),retain)
  __INIT_VAR(data__->RAW_MAX,__INT_LITERAL(1023),retain)
  __INIT_VAR(data__->TOTAL,__DINT_LITERAL(0),retain)
  __INIT_VAR(data__->FLOW_INC,0,retain)
}

#ifndef __POUS_INIT_ONLY__
// Code part
static void FLOWTOTALIZER_S03_CLAUDE_ONE_body__(FLOWTOTALIZER_S03_CLAUDE_ONE_data__ *data__) {
  // Control execution
  if (!__GET_VAR(data__->EN)) {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(FALSE));
    return;
  }
  else {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(TRUE));
  }
  // Initialise TEMP variables

  if (__GET_VAR(data__->RESET,)) {
    __SET_VAR(data__->,TOTAL,,__DINT_LITERAL(0));
    __SET_VAR(data__->,BATCH_DONE,,__BOOL_LITERAL(FALSE));
  } else {
    if ((__GET_VAR(data__->FLOW_RAW,) < __GET_VAR(data__->RAW_MIN,))) {
      __SET_VAR(data__->,FLOW_INC,,___INT_TO_DINT(
        (BOOL)__BOOL_LITERAL(TRUE),
        NULL,
        (INT)__GET_VAR(data__->RAW_MIN,)));
    } else if ((__GET_VAR(data__->FLOW_RAW,) > __GET_VAR(data__->RAW_MAX,))) {
      __SET_VAR(data__->,FLOW_INC,,___INT_TO_DINT(
        (BOOL)__BOOL_LITERAL(TRUE),
        NULL,
        (INT)__GET_VAR(data__->RAW_MAX,)));
    } else {
      __SET_VAR(data__->,FLOW_INC,,___INT_TO_DINT(
        (BOOL)__BOOL_LITERAL(TRUE),
        NULL,
        (INT)__GET_VAR(data__->FLOW_RAW,)));
    };
    if (!(__GET_VAR(data__->BATCH_DONE,))) {
      __SET_VAR(data__->,TOTAL,,(__GET_VAR(data__->TOTAL,) + __GET_VAR(data__->FLOW_INC,)));
      if ((__GET_VAR(data__->TOTAL,) >= __GET_VAR(data__->BATCH_TARGET,))) {
        __SET_VAR(data__->,BATCH_DONE,,__BOOL_LITERAL(TRUE));
      };
    };
  };

  goto __end;

__end:
  return;
} // FLOWTOTALIZER_S03_CLAUDE_ONE_body__() 

#endif




