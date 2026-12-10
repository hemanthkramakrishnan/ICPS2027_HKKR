#ifdef  DISABLE_EN_ENO_PARAMETERS
  #include "iec_std_FB_no_ENENO_impl.h"
#else
  #include "iec_std_FB_impl.h"
#endif

static void FLOWTOTALIZER_S03_CLAUDE_ZERO_init__(FLOWTOTALIZER_S03_CLAUDE_ZERO_data__ *data__, BOOL retain);
#ifndef __POUS_INIT_ONLY__
static void FLOWTOTALIZER_S03_CLAUDE_ZERO_body__(FLOWTOTALIZER_S03_CLAUDE_ZERO_data__ *data__);
#endif

static void FLOWTOTALIZER_S03_CLAUDE_ZERO_init__(FLOWTOTALIZER_S03_CLAUDE_ZERO_data__ *data__, BOOL retain) {
  __INIT_VAR(data__->EN,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->ENO,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->FLOW_RAW,0,retain)
  __INIT_VAR(data__->RESET,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->BATCH_DONE,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->TOTAL,__DINT_LITERAL(0),retain)
  __INIT_VAR(data__->FLOW_CLAMP,__DINT_LITERAL(0),retain)
  __INIT_VAR(data__->BATCH_LIMIT,__DINT_LITERAL(50000),retain)
  __INIT_VAR(data__->FLOW_MIN,__DINT_LITERAL(0),retain)
  __INIT_VAR(data__->FLOW_MAX,__DINT_LITERAL(1023),retain)
}

#ifndef __POUS_INIT_ONLY__
// Code part
static void FLOWTOTALIZER_S03_CLAUDE_ZERO_body__(FLOWTOTALIZER_S03_CLAUDE_ZERO_data__ *data__) {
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
    __SET_VAR(data__->,FLOW_CLAMP,,___INT_TO_DINT(
      (BOOL)__BOOL_LITERAL(TRUE),
      NULL,
      (INT)__GET_VAR(data__->FLOW_RAW,)));
    if ((__GET_VAR(data__->FLOW_CLAMP,) < __GET_VAR(data__->FLOW_MIN,))) {
      __SET_VAR(data__->,FLOW_CLAMP,,__GET_VAR(data__->FLOW_MIN,));
    } else if ((__GET_VAR(data__->FLOW_CLAMP,) > __GET_VAR(data__->FLOW_MAX,))) {
      __SET_VAR(data__->,FLOW_CLAMP,,__GET_VAR(data__->FLOW_MAX,));
    };
    if ((__GET_VAR(data__->TOTAL,) < __GET_VAR(data__->BATCH_LIMIT,))) {
      __SET_VAR(data__->,TOTAL,,(__GET_VAR(data__->TOTAL,) + __GET_VAR(data__->FLOW_CLAMP,)));
      if ((__GET_VAR(data__->TOTAL,) > __GET_VAR(data__->BATCH_LIMIT,))) {
        __SET_VAR(data__->,TOTAL,,__GET_VAR(data__->BATCH_LIMIT,));
      };
    };
    if ((__GET_VAR(data__->TOTAL,) >= __GET_VAR(data__->BATCH_LIMIT,))) {
      __SET_VAR(data__->,BATCH_DONE,,__BOOL_LITERAL(TRUE));
    };
  };

  goto __end;

__end:
  return;
} // FLOWTOTALIZER_S03_CLAUDE_ZERO_body__() 

#endif




