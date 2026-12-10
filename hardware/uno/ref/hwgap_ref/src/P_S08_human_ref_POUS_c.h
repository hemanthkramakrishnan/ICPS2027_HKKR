#ifdef  DISABLE_EN_ENO_PARAMETERS
  #include "iec_std_FB_no_ENENO_impl.h"
#else
  #include "iec_std_FB_impl.h"
#endif

static void VALVEOUTPUT_S08_HUMAN_REF_init__(VALVEOUTPUT_S08_HUMAN_REF_data__ *data__, BOOL retain);
#ifndef __POUS_INIT_ONLY__
static void VALVEOUTPUT_S08_HUMAN_REF_body__(VALVEOUTPUT_S08_HUMAN_REF_data__ *data__);
#endif

static void VALVEOUTPUT_S08_HUMAN_REF_init__(VALVEOUTPUT_S08_HUMAN_REF_data__ *data__, BOOL retain) {
  __INIT_VAR(data__->EN,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->ENO,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->DEMAND_PCT,0,retain)
  __INIT_VAR(data__->VALVE_OUT,0,retain)
  __INIT_VAR(data__->RAW_MIN,__INT_LITERAL(0),retain)
  __INIT_VAR(data__->RAW_MAX,__INT_LITERAL(4095),retain)
  __INIT_VAR(data__->PCT_MIN,__INT_LITERAL(0),retain)
  __INIT_VAR(data__->PCT_MAX,__INT_LITERAL(100),retain)
  __INIT_VAR(data__->CLAMPED_PCT,0,retain)
}

#ifndef __POUS_INIT_ONLY__
// Code part
static void VALVEOUTPUT_S08_HUMAN_REF_body__(VALVEOUTPUT_S08_HUMAN_REF_data__ *data__) {
  // Control execution
  if (!__GET_VAR(data__->EN)) {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(FALSE));
    return;
  }
  else {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(TRUE));
  }
  // Initialise TEMP variables

  __SET_VAR(data__->,CLAMPED_PCT,,___LIMIT__INT__INT__INT__INT(
    (BOOL)__BOOL_LITERAL(TRUE),
    NULL,
    (INT)__GET_VAR(data__->PCT_MIN,),
    (INT)__GET_VAR(data__->DEMAND_PCT,),
    (INT)__GET_VAR(data__->PCT_MAX,)));
  __SET_VAR(data__->,VALVE_OUT,,___REAL_TO_INT(
    (BOOL)__BOOL_LITERAL(TRUE),
    NULL,
    (REAL)(((___INT_TO_REAL(
      (BOOL)__BOOL_LITERAL(TRUE),
      NULL,
      (INT)(__GET_VAR(data__->CLAMPED_PCT,) - __GET_VAR(data__->PCT_MIN,))) / ___INT_TO_REAL(
      (BOOL)__BOOL_LITERAL(TRUE),
      NULL,
      (INT)(__GET_VAR(data__->PCT_MAX,) - __GET_VAR(data__->PCT_MIN,)))) * ___INT_TO_REAL(
      (BOOL)__BOOL_LITERAL(TRUE),
      NULL,
      (INT)(__GET_VAR(data__->RAW_MAX,) - __GET_VAR(data__->RAW_MIN,)))) + ___INT_TO_REAL(
      (BOOL)__BOOL_LITERAL(TRUE),
      NULL,
      (INT)__GET_VAR(data__->RAW_MIN,)))));

  goto __end;

__end:
  return;
} // VALVEOUTPUT_S08_HUMAN_REF_body__() 

#endif




