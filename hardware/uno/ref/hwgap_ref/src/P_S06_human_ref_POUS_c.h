#ifdef  DISABLE_EN_ENO_PARAMETERS
  #include "iec_std_FB_no_ENENO_impl.h"
#else
  #include "iec_std_FB_impl.h"
#endif

static void REDUNDANTLEVEL_S06_HUMAN_REF_init__(REDUNDANTLEVEL_S06_HUMAN_REF_data__ *data__, BOOL retain);
#ifndef __POUS_INIT_ONLY__
static void REDUNDANTLEVEL_S06_HUMAN_REF_body__(REDUNDANTLEVEL_S06_HUMAN_REF_data__ *data__);
#endif

static void REDUNDANTLEVEL_S06_HUMAN_REF_init__(REDUNDANTLEVEL_S06_HUMAN_REF_data__ *data__, BOOL retain) {
  __INIT_VAR(data__->EN,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->ENO,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->A_RAW,0,retain)
  __INIT_VAR(data__->B_RAW,0,retain)
  __INIT_VAR(data__->HIGH_ALARM,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->DISAGREE_ALARM,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->RAW_MIN,__INT_LITERAL(0),retain)
  __INIT_VAR(data__->RAW_MAX,__INT_LITERAL(1023),retain)
  __INIT_VAR(data__->HIGH_ALM_PCT,__REAL_LITERAL(90.0),retain)
  __INIT_VAR(data__->DISAGREE_ALM_PCT,__REAL_LITERAL(5.0),retain)
  __INIT_VAR(data__->LEVEL_A_PCT,0,retain)
  __INIT_VAR(data__->LEVEL_B_PCT,0,retain)
  __INIT_VAR(data__->LEVEL_AVG_PCT,0,retain)
}

#ifndef __POUS_INIT_ONLY__
// Code part
static void REDUNDANTLEVEL_S06_HUMAN_REF_body__(REDUNDANTLEVEL_S06_HUMAN_REF_data__ *data__) {
  // Control execution
  if (!__GET_VAR(data__->EN)) {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(FALSE));
    return;
  }
  else {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(TRUE));
  }
  // Initialise TEMP variables

  __SET_VAR(data__->,LEVEL_A_PCT,,((___INT_TO_REAL(
    (BOOL)__BOOL_LITERAL(TRUE),
    NULL,
    (INT)(__GET_VAR(data__->A_RAW,) - __GET_VAR(data__->RAW_MIN,))) / ___INT_TO_REAL(
    (BOOL)__BOOL_LITERAL(TRUE),
    NULL,
    (INT)(__GET_VAR(data__->RAW_MAX,) - __GET_VAR(data__->RAW_MIN,)))) * __REAL_LITERAL(100.0)));
  __SET_VAR(data__->,LEVEL_B_PCT,,((___INT_TO_REAL(
    (BOOL)__BOOL_LITERAL(TRUE),
    NULL,
    (INT)(__GET_VAR(data__->B_RAW,) - __GET_VAR(data__->RAW_MIN,))) / ___INT_TO_REAL(
    (BOOL)__BOOL_LITERAL(TRUE),
    NULL,
    (INT)(__GET_VAR(data__->RAW_MAX,) - __GET_VAR(data__->RAW_MIN,)))) * __REAL_LITERAL(100.0)));
  __SET_VAR(data__->,LEVEL_AVG_PCT,,((__GET_VAR(data__->LEVEL_A_PCT,) + __GET_VAR(data__->LEVEL_B_PCT,)) / __REAL_LITERAL(2.0)));
  __SET_VAR(data__->,HIGH_ALARM,,(__GET_VAR(data__->LEVEL_AVG_PCT,) >= __GET_VAR(data__->HIGH_ALM_PCT,)));
  __SET_VAR(data__->,DISAGREE_ALARM,,(___ABS__REAL__REAL(
    (BOOL)__BOOL_LITERAL(TRUE),
    NULL,
    (REAL)(__GET_VAR(data__->LEVEL_A_PCT,) - __GET_VAR(data__->LEVEL_B_PCT,))) > __GET_VAR(data__->DISAGREE_ALM_PCT,)));

  goto __end;

__end:
  return;
} // REDUNDANTLEVEL_S06_HUMAN_REF_body__() 

#endif




