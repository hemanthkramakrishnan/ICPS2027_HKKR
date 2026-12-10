#ifdef  DISABLE_EN_ENO_PARAMETERS
  #include "iec_std_FB_no_ENENO_impl.h"
#else
  #include "iec_std_FB_impl.h"
#endif

static void OVERTEMPTRIP_S04_CLAUDE_ONE_init__(OVERTEMPTRIP_S04_CLAUDE_ONE_data__ *data__, BOOL retain);
#ifndef __POUS_INIT_ONLY__
static void OVERTEMPTRIP_S04_CLAUDE_ONE_body__(OVERTEMPTRIP_S04_CLAUDE_ONE_data__ *data__);
#endif

static void OVERTEMPTRIP_S04_CLAUDE_ONE_init__(OVERTEMPTRIP_S04_CLAUDE_ONE_data__ *data__, BOOL retain) {
  __INIT_VAR(data__->EN,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->ENO,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->TEMP_RAW,0,retain)
  __INIT_VAR(data__->HEATER_TRIP,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->TEMP_DEGC,0,retain)
  __INIT_VAR(data__->SIGNAL_BAD,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->RAW_MIN,__INT_LITERAL(0),retain)
  __INIT_VAR(data__->RAW_MAX,__INT_LITERAL(1023),retain)
  __INIT_VAR(data__->SPAN_DEGC,__REAL_LITERAL(200.0),retain)
  __INIT_VAR(data__->TRIP_DEGC,__REAL_LITERAL(150.0),retain)
}

#ifndef __POUS_INIT_ONLY__
// Code part
static void OVERTEMPTRIP_S04_CLAUDE_ONE_body__(OVERTEMPTRIP_S04_CLAUDE_ONE_data__ *data__) {
  // Control execution
  if (!__GET_VAR(data__->EN)) {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(FALSE));
    return;
  }
  else {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(TRUE));
  }
  // Initialise TEMP variables

  __SET_VAR(data__->,SIGNAL_BAD,,((__GET_VAR(data__->TEMP_RAW,) < __GET_VAR(data__->RAW_MIN,)) || (__GET_VAR(data__->TEMP_RAW,) > __GET_VAR(data__->RAW_MAX,))));
  __SET_VAR(data__->,TEMP_DEGC,,((___INT_TO_REAL(
    (BOOL)__BOOL_LITERAL(TRUE),
    NULL,
    (INT)__GET_VAR(data__->TEMP_RAW,)) * __GET_VAR(data__->SPAN_DEGC,)) / ___INT_TO_REAL(
    (BOOL)__BOOL_LITERAL(TRUE),
    NULL,
    (INT)__GET_VAR(data__->RAW_MAX,))));
  __SET_VAR(data__->,HEATER_TRIP,,(__GET_VAR(data__->SIGNAL_BAD,) || (__GET_VAR(data__->TEMP_DEGC,) > __GET_VAR(data__->TRIP_DEGC,))));

  goto __end;

__end:
  return;
} // OVERTEMPTRIP_S04_CLAUDE_ONE_body__() 

#endif




