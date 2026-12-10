#ifdef  DISABLE_EN_ENO_PARAMETERS
  #include "iec_std_FB_no_ENENO_impl.h"
#else
  #include "iec_std_FB_impl.h"
#endif

static void AVERAGEDALARM_S15_HUMAN_REF_init__(AVERAGEDALARM_S15_HUMAN_REF_data__ *data__, BOOL retain);
#ifndef __POUS_INIT_ONLY__
static void AVERAGEDALARM_S15_HUMAN_REF_body__(AVERAGEDALARM_S15_HUMAN_REF_data__ *data__);
#endif

static void AVERAGEDALARM_S15_HUMAN_REF_init__(AVERAGEDALARM_S15_HUMAN_REF_data__ *data__, BOOL retain) {
  __INIT_VAR(data__->EN,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->ENO,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->LEVEL_RAW,0,retain)
  __INIT_VAR(data__->HIGH_ALARM,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->RAW_MIN,__INT_LITERAL(0),retain)
  __INIT_VAR(data__->RAW_MAX,__INT_LITERAL(1023),retain)
  __INIT_VAR(data__->HIGH_ALM_PCT,__REAL_LITERAL(75.0),retain)
  {
    static const __ARRAY_OF_INT_4 temp = {{{0,0},{0,0},{0,0},{0,0}}};
    __SET_VAR(data__->,BUF,,temp);
  }
  __INIT_VAR(data__->BUF_INIT,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->SUM_RAW,0,retain)
  __INIT_VAR(data__->AVG_RAW,0,retain)
  __INIT_VAR(data__->LEVEL_AVG_PCT,0,retain)
}

#ifndef __POUS_INIT_ONLY__
// Code part
static void AVERAGEDALARM_S15_HUMAN_REF_body__(AVERAGEDALARM_S15_HUMAN_REF_data__ *data__) {
  // Control execution
  if (!__GET_VAR(data__->EN)) {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(FALSE));
    return;
  }
  else {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(TRUE));
  }
  // Initialise TEMP variables

  if (!(__GET_VAR(data__->BUF_INIT,))) {
    __SET_VAR(data__->,BUF.value.table[(__ULINT_LITERAL(0)) - (0)],,__GET_VAR(data__->LEVEL_RAW,));
    __SET_VAR(data__->,BUF.value.table[(__ULINT_LITERAL(1)) - (0)],,__GET_VAR(data__->LEVEL_RAW,));
    __SET_VAR(data__->,BUF.value.table[(__ULINT_LITERAL(2)) - (0)],,__GET_VAR(data__->LEVEL_RAW,));
    __SET_VAR(data__->,BUF.value.table[(__ULINT_LITERAL(3)) - (0)],,__GET_VAR(data__->LEVEL_RAW,));
    __SET_VAR(data__->,BUF_INIT,,__BOOL_LITERAL(TRUE));
  } else {
    __SET_VAR(data__->,BUF.value.table[(__ULINT_LITERAL(3)) - (0)],,__GET_VAR(data__->BUF.value.table[(__ULINT_LITERAL(2)) - (0)],));
    __SET_VAR(data__->,BUF.value.table[(__ULINT_LITERAL(2)) - (0)],,__GET_VAR(data__->BUF.value.table[(__ULINT_LITERAL(1)) - (0)],));
    __SET_VAR(data__->,BUF.value.table[(__ULINT_LITERAL(1)) - (0)],,__GET_VAR(data__->BUF.value.table[(__ULINT_LITERAL(0)) - (0)],));
    __SET_VAR(data__->,BUF.value.table[(__ULINT_LITERAL(0)) - (0)],,__GET_VAR(data__->LEVEL_RAW,));
  };
  __SET_VAR(data__->,SUM_RAW,,(((___INT_TO_DINT(
    (BOOL)__BOOL_LITERAL(TRUE),
    NULL,
    (INT)__GET_VAR(data__->BUF.value.table[(__ULINT_LITERAL(0)) - (0)],)) + ___INT_TO_DINT(
    (BOOL)__BOOL_LITERAL(TRUE),
    NULL,
    (INT)__GET_VAR(data__->BUF.value.table[(__ULINT_LITERAL(1)) - (0)],))) + ___INT_TO_DINT(
    (BOOL)__BOOL_LITERAL(TRUE),
    NULL,
    (INT)__GET_VAR(data__->BUF.value.table[(__ULINT_LITERAL(2)) - (0)],))) + ___INT_TO_DINT(
    (BOOL)__BOOL_LITERAL(TRUE),
    NULL,
    (INT)__GET_VAR(data__->BUF.value.table[(__ULINT_LITERAL(3)) - (0)],))));
  __SET_VAR(data__->,AVG_RAW,,(___DINT_TO_REAL(
    (BOOL)__BOOL_LITERAL(TRUE),
    NULL,
    (DINT)__GET_VAR(data__->SUM_RAW,)) / __REAL_LITERAL(4.0)));
  __SET_VAR(data__->,LEVEL_AVG_PCT,,(((__GET_VAR(data__->AVG_RAW,) - ___INT_TO_REAL(
    (BOOL)__BOOL_LITERAL(TRUE),
    NULL,
    (INT)__GET_VAR(data__->RAW_MIN,))) / ___INT_TO_REAL(
    (BOOL)__BOOL_LITERAL(TRUE),
    NULL,
    (INT)(__GET_VAR(data__->RAW_MAX,) - __GET_VAR(data__->RAW_MIN,)))) * __REAL_LITERAL(100.0)));
  __SET_VAR(data__->,HIGH_ALARM,,(__GET_VAR(data__->LEVEL_AVG_PCT,) >= __GET_VAR(data__->HIGH_ALM_PCT,)));

  goto __end;

__end:
  return;
} // AVERAGEDALARM_S15_HUMAN_REF_body__() 

#endif




