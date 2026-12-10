#ifdef  DISABLE_EN_ENO_PARAMETERS
  #include "iec_std_FB_no_ENENO_impl.h"
#else
  #include "iec_std_FB_impl.h"
#endif

static void AVERAGEDALARM_S15_GPT_RAG_init__(AVERAGEDALARM_S15_GPT_RAG_data__ *data__, BOOL retain);
#ifndef __POUS_INIT_ONLY__
static void AVERAGEDALARM_S15_GPT_RAG_body__(AVERAGEDALARM_S15_GPT_RAG_data__ *data__);
#endif

static void AVERAGEDALARM_S15_GPT_RAG_init__(AVERAGEDALARM_S15_GPT_RAG_data__ *data__, BOOL retain) {
  __INIT_VAR(data__->EN,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->ENO,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->LEVEL_RAW,0,retain)
  __INIT_VAR(data__->HIGH_ALARM,__BOOL_LITERAL(FALSE),retain)
  {
    static const __ARRAY_OF_INT_4 temp = {{{0,0},{0,0},{0,0},{0,0}}};
    __SET_VAR(data__->,SAMPLES,,temp);
  }
  __INIT_VAR(data__->NEXT_INDEX,__INT_LITERAL(0),retain)
  __INIT_VAR(data__->SAMPLE_COUNT,__INT_LITERAL(0),retain)
  __INIT_VAR(data__->SAMPLE_SUM,__DINT_LITERAL(0),retain)
}

#ifndef __POUS_INIT_ONLY__
// Code part
static void AVERAGEDALARM_S15_GPT_RAG_body__(AVERAGEDALARM_S15_GPT_RAG_data__ *data__) {
  // Control execution
  if (!__GET_VAR(data__->EN)) {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(FALSE));
    return;
  }
  else {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(TRUE));
  }
  // Initialise TEMP variables

  if ((__GET_VAR(data__->SAMPLE_COUNT,) == __INT_LITERAL(4))) {
    __SET_VAR(data__->,SAMPLE_SUM,,(__GET_VAR(data__->SAMPLE_SUM,) - ___INT_TO_DINT(
      (BOOL)__BOOL_LITERAL(TRUE),
      NULL,
      (INT)__GET_VAR(data__->SAMPLES.value.table[(__GET_VAR(data__->NEXT_INDEX,)) - (0)],))));
  } else {
    __SET_VAR(data__->,SAMPLE_COUNT,,(__GET_VAR(data__->SAMPLE_COUNT,) + __INT_LITERAL(1)));
  };
  __SET_VAR(data__->,SAMPLES.value.table[(__GET_VAR(data__->NEXT_INDEX,)) - (0)],,__GET_VAR(data__->LEVEL_RAW,));
  __SET_VAR(data__->,SAMPLE_SUM,,(__GET_VAR(data__->SAMPLE_SUM,) + ___INT_TO_DINT(
    (BOOL)__BOOL_LITERAL(TRUE),
    NULL,
    (INT)__GET_VAR(data__->LEVEL_RAW,))));
  __SET_VAR(data__->,NEXT_INDEX,,(__GET_VAR(data__->NEXT_INDEX,) + __INT_LITERAL(1)));
  if ((__GET_VAR(data__->NEXT_INDEX,) == __INT_LITERAL(4))) {
    __SET_VAR(data__->,NEXT_INDEX,,__INT_LITERAL(0));
  };
  __SET_VAR(data__->,HIGH_ALARM,,((__GET_VAR(data__->SAMPLE_SUM,) * __DINT_LITERAL(100)) >= (___INT_TO_DINT(
    (BOOL)__BOOL_LITERAL(TRUE),
    NULL,
    (INT)__GET_VAR(data__->SAMPLE_COUNT,)) * __DINT_LITERAL(76725))));

  goto __end;

__end:
  return;
} // AVERAGEDALARM_S15_GPT_RAG_body__() 

#endif




