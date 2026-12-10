#ifdef  DISABLE_EN_ENO_PARAMETERS
  #include "iec_std_FB_no_ENENO_impl.h"
#else
  #include "iec_std_FB_impl.h"
#endif

static void AVERAGEDALARM_S15_DEEPSEEK_RAG_init__(AVERAGEDALARM_S15_DEEPSEEK_RAG_data__ *data__, BOOL retain);
#ifndef __POUS_INIT_ONLY__
static void AVERAGEDALARM_S15_DEEPSEEK_RAG_body__(AVERAGEDALARM_S15_DEEPSEEK_RAG_data__ *data__);
#endif

static void AVERAGEDALARM_S15_DEEPSEEK_RAG_init__(AVERAGEDALARM_S15_DEEPSEEK_RAG_data__ *data__, BOOL retain) {
  __INIT_VAR(data__->EN,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->ENO,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->LEVEL_RAW,0,retain)
  __INIT_VAR(data__->HIGH_ALARM,__BOOL_LITERAL(FALSE),retain)
  {
    static const __ARRAY_OF_INT_4 temp = {{{0,0},{0,0},{0,0},{0,0}}};
    __SET_VAR(data__->,SAMPLES,,temp);
  }
  __INIT_VAR(data__->SUM,0,retain)
  __INIT_VAR(data__->AVG,0,retain)
}

#ifndef __POUS_INIT_ONLY__
// Code part
static void AVERAGEDALARM_S15_DEEPSEEK_RAG_body__(AVERAGEDALARM_S15_DEEPSEEK_RAG_data__ *data__) {
  // Control execution
  if (!__GET_VAR(data__->EN)) {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(FALSE));
    return;
  }
  else {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(TRUE));
  }
  // Initialise TEMP variables

  __SET_VAR(data__->,SAMPLES.value.table[(__ULINT_LITERAL(3)) - (0)],,__GET_VAR(data__->SAMPLES.value.table[(__ULINT_LITERAL(2)) - (0)],));
  __SET_VAR(data__->,SAMPLES.value.table[(__ULINT_LITERAL(2)) - (0)],,__GET_VAR(data__->SAMPLES.value.table[(__ULINT_LITERAL(1)) - (0)],));
  __SET_VAR(data__->,SAMPLES.value.table[(__ULINT_LITERAL(1)) - (0)],,__GET_VAR(data__->SAMPLES.value.table[(__ULINT_LITERAL(0)) - (0)],));
  __SET_VAR(data__->,SAMPLES.value.table[(__ULINT_LITERAL(0)) - (0)],,__GET_VAR(data__->LEVEL_RAW,));
  __SET_VAR(data__->,SUM,,(((___INT_TO_DINT(
    (BOOL)__BOOL_LITERAL(TRUE),
    NULL,
    (INT)__GET_VAR(data__->SAMPLES.value.table[(__ULINT_LITERAL(0)) - (0)],)) + ___INT_TO_DINT(
    (BOOL)__BOOL_LITERAL(TRUE),
    NULL,
    (INT)__GET_VAR(data__->SAMPLES.value.table[(__ULINT_LITERAL(1)) - (0)],))) + ___INT_TO_DINT(
    (BOOL)__BOOL_LITERAL(TRUE),
    NULL,
    (INT)__GET_VAR(data__->SAMPLES.value.table[(__ULINT_LITERAL(2)) - (0)],))) + ___INT_TO_DINT(
    (BOOL)__BOOL_LITERAL(TRUE),
    NULL,
    (INT)__GET_VAR(data__->SAMPLES.value.table[(__ULINT_LITERAL(3)) - (0)],))));
  __SET_VAR(data__->,AVG,,(___DINT_TO_REAL(
    (BOOL)__BOOL_LITERAL(TRUE),
    NULL,
    (DINT)__GET_VAR(data__->SUM,)) / __REAL_LITERAL(4.0)));
  __SET_VAR(data__->,HIGH_ALARM,,(__GET_VAR(data__->AVG,) >= __REAL_LITERAL(767.25)));

  goto __end;

__end:
  return;
} // AVERAGEDALARM_S15_DEEPSEEK_RAG_body__() 

#endif




