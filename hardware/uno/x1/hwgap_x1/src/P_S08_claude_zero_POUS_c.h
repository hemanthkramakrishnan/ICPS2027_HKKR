#ifdef  DISABLE_EN_ENO_PARAMETERS
  #include "iec_std_FB_no_ENENO_impl.h"
#else
  #include "iec_std_FB_impl.h"
#endif

static void VALVEOUTPUT_S08_CLAUDE_ZERO_init__(VALVEOUTPUT_S08_CLAUDE_ZERO_data__ *data__, BOOL retain);
#ifndef __POUS_INIT_ONLY__
static void VALVEOUTPUT_S08_CLAUDE_ZERO_body__(VALVEOUTPUT_S08_CLAUDE_ZERO_data__ *data__);
#endif

static void VALVEOUTPUT_S08_CLAUDE_ZERO_init__(VALVEOUTPUT_S08_CLAUDE_ZERO_data__ *data__, BOOL retain) {
  __INIT_VAR(data__->EN,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->ENO,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->DEMAND_PCT,0,retain)
  __INIT_VAR(data__->VALVE_OUT,0,retain)
  __INIT_VAR(data__->CLAMPED_PCT,0,retain)
  __INIT_VAR(data__->RAW_DINT,0,retain)
  __INIT_VAR(data__->PCT_MIN,__INT_LITERAL(0),retain)
  __INIT_VAR(data__->PCT_MAX,__INT_LITERAL(100),retain)
  __INIT_VAR(data__->RAW_MIN,__DINT_LITERAL(0),retain)
  __INIT_VAR(data__->RAW_MAX,__DINT_LITERAL(4095),retain)
}

#ifndef __POUS_INIT_ONLY__
// Code part
static void VALVEOUTPUT_S08_CLAUDE_ZERO_body__(VALVEOUTPUT_S08_CLAUDE_ZERO_data__ *data__) {
  // Control execution
  if (!__GET_VAR(data__->EN)) {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(FALSE));
    return;
  }
  else {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(TRUE));
  }
  // Initialise TEMP variables

  if ((__GET_VAR(data__->DEMAND_PCT,) < __GET_VAR(data__->PCT_MIN,))) {
    __SET_VAR(data__->,CLAMPED_PCT,,__GET_VAR(data__->PCT_MIN,));
  } else if ((__GET_VAR(data__->DEMAND_PCT,) > __GET_VAR(data__->PCT_MAX,))) {
    __SET_VAR(data__->,CLAMPED_PCT,,__GET_VAR(data__->PCT_MAX,));
  } else {
    __SET_VAR(data__->,CLAMPED_PCT,,__GET_VAR(data__->DEMAND_PCT,));
  };
  __SET_VAR(data__->,RAW_DINT,,((((___INT_TO_DINT(
    (BOOL)__BOOL_LITERAL(TRUE),
    NULL,
    (INT)__GET_VAR(data__->CLAMPED_PCT,)) * (__GET_VAR(data__->RAW_MAX,) - __GET_VAR(data__->RAW_MIN,))) + __DINT_LITERAL(50)) / __DINT_LITERAL(100)) + __GET_VAR(data__->RAW_MIN,)));
  if ((__GET_VAR(data__->RAW_DINT,) < __GET_VAR(data__->RAW_MIN,))) {
    __SET_VAR(data__->,RAW_DINT,,__GET_VAR(data__->RAW_MIN,));
  } else if ((__GET_VAR(data__->RAW_DINT,) > __GET_VAR(data__->RAW_MAX,))) {
    __SET_VAR(data__->,RAW_DINT,,__GET_VAR(data__->RAW_MAX,));
  };
  __SET_VAR(data__->,VALVE_OUT,,___DINT_TO_INT(
    (BOOL)__BOOL_LITERAL(TRUE),
    NULL,
    (DINT)__GET_VAR(data__->RAW_DINT,)));

  goto __end;

__end:
  return;
} // VALVEOUTPUT_S08_CLAUDE_ZERO_body__() 

#endif




