#ifdef  DISABLE_EN_ENO_PARAMETERS
  #include "iec_std_FB_no_ENENO_impl.h"
#else
  #include "iec_std_FB_impl.h"
#endif

static void PUMPDRYRUN_S02_CLAUDE_ONE_init__(PUMPDRYRUN_S02_CLAUDE_ONE_data__ *data__, BOOL retain);
#ifndef __POUS_INIT_ONLY__
static void PUMPDRYRUN_S02_CLAUDE_ONE_body__(PUMPDRYRUN_S02_CLAUDE_ONE_data__ *data__);
#endif

static void PUMPDRYRUN_S02_CLAUDE_ONE_init__(PUMPDRYRUN_S02_CLAUDE_ONE_data__ *data__, BOOL retain) {
  __INIT_VAR(data__->EN,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->ENO,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->RUN_CMD,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->LEVEL_RAW,0,retain)
  __INIT_VAR(data__->PUMP_RUN,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->LEVEL_PCT,0,retain)
  __INIT_VAR(data__->SENSOR_OK,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->LEVEL_OK,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->RAW_MIN,__INT_LITERAL(0),retain)
  __INIT_VAR(data__->RAW_MAX,__INT_LITERAL(1023),retain)
  __INIT_VAR(data__->PCT_SPAN,__REAL_LITERAL(100.0),retain)
  __INIT_VAR(data__->LOW_LIMIT,__REAL_LITERAL(10.0),retain)
}

#ifndef __POUS_INIT_ONLY__
// Code part
static void PUMPDRYRUN_S02_CLAUDE_ONE_body__(PUMPDRYRUN_S02_CLAUDE_ONE_data__ *data__) {
  // Control execution
  if (!__GET_VAR(data__->EN)) {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(FALSE));
    return;
  }
  else {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(TRUE));
  }
  // Initialise TEMP variables

  __SET_VAR(data__->,SENSOR_OK,,((__GET_VAR(data__->LEVEL_RAW,) >= __GET_VAR(data__->RAW_MIN,)) && (__GET_VAR(data__->LEVEL_RAW,) <= __GET_VAR(data__->RAW_MAX,))));
  if (__GET_VAR(data__->SENSOR_OK,)) {
    __SET_VAR(data__->,LEVEL_PCT,,((___INT_TO_REAL(
      (BOOL)__BOOL_LITERAL(TRUE),
      NULL,
      (INT)(__GET_VAR(data__->LEVEL_RAW,) - __GET_VAR(data__->RAW_MIN,))) * __GET_VAR(data__->PCT_SPAN,)) / ___INT_TO_REAL(
      (BOOL)__BOOL_LITERAL(TRUE),
      NULL,
      (INT)(__GET_VAR(data__->RAW_MAX,) - __GET_VAR(data__->RAW_MIN,)))));
  } else {
    __SET_VAR(data__->,LEVEL_PCT,,__REAL_LITERAL(0.0));
  };
  __SET_VAR(data__->,LEVEL_OK,,(__GET_VAR(data__->SENSOR_OK,) && (__GET_VAR(data__->LEVEL_PCT,) > __GET_VAR(data__->LOW_LIMIT,))));
  __SET_VAR(data__->,PUMP_RUN,,(__GET_VAR(data__->RUN_CMD,) && __GET_VAR(data__->LEVEL_OK,)));

  goto __end;

__end:
  return;
} // PUMPDRYRUN_S02_CLAUDE_ONE_body__() 

#endif




