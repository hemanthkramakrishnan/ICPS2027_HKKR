#ifdef  DISABLE_EN_ENO_PARAMETERS
  #include "iec_std_FB_no_ENENO_impl.h"
#else
  #include "iec_std_FB_impl.h"
#endif

static void AVERAGEDALARM_S15_QWEN_ONE_init__(AVERAGEDALARM_S15_QWEN_ONE_data__ *data__, BOOL retain);
#ifndef __POUS_INIT_ONLY__
static void AVERAGEDALARM_S15_QWEN_ONE_body__(AVERAGEDALARM_S15_QWEN_ONE_data__ *data__);
#endif

static void AVERAGEDALARM_S15_QWEN_ONE_init__(AVERAGEDALARM_S15_QWEN_ONE_data__ *data__, BOOL retain) {
  __INIT_VAR(data__->EN,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->ENO,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->LEVEL_RAW,0,retain)
  __INIT_VAR(data__->HIGH_ALARM,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->S0,__DINT_LITERAL(0),retain)
  __INIT_VAR(data__->S1,__DINT_LITERAL(0),retain)
  __INIT_VAR(data__->S2,__DINT_LITERAL(0),retain)
  __INIT_VAR(data__->S3,__DINT_LITERAL(0),retain)
  __INIT_VAR(data__->TOTAL,__DINT_LITERAL(0),retain)
}

#ifndef __POUS_INIT_ONLY__
// Code part
static void AVERAGEDALARM_S15_QWEN_ONE_body__(AVERAGEDALARM_S15_QWEN_ONE_data__ *data__) {
  // Control execution
  if (!__GET_VAR(data__->EN)) {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(FALSE));
    return;
  }
  else {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(TRUE));
  }
  // Initialise TEMP variables

  __SET_VAR(data__->,S3,,__GET_VAR(data__->S2,));
  __SET_VAR(data__->,S2,,__GET_VAR(data__->S1,));
  __SET_VAR(data__->,S1,,__GET_VAR(data__->S0,));
  __SET_VAR(data__->,S0,,___INT_TO_DINT(
    (BOOL)__BOOL_LITERAL(TRUE),
    NULL,
    (INT)__GET_VAR(data__->LEVEL_RAW,)));
  __SET_VAR(data__->,TOTAL,,(((__GET_VAR(data__->S0,) + __GET_VAR(data__->S1,)) + __GET_VAR(data__->S2,)) + __GET_VAR(data__->S3,)));
  __SET_VAR(data__->,HIGH_ALARM,,(__GET_VAR(data__->TOTAL,) >= __DINT_LITERAL(3069)));

  goto __end;

__end:
  return;
} // AVERAGEDALARM_S15_QWEN_ONE_body__() 

#endif




