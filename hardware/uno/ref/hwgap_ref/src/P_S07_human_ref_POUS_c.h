#ifdef  DISABLE_EN_ENO_PARAMETERS
  #include "iec_std_FB_no_ENENO_impl.h"
#else
  #include "iec_std_FB_impl.h"
#endif

static void BLENDRATIO_S07_HUMAN_REF_init__(BLENDRATIO_S07_HUMAN_REF_data__ *data__, BOOL retain);
#ifndef __POUS_INIT_ONLY__
static void BLENDRATIO_S07_HUMAN_REF_body__(BLENDRATIO_S07_HUMAN_REF_data__ *data__);
#endif

static void BLENDRATIO_S07_HUMAN_REF_init__(BLENDRATIO_S07_HUMAN_REF_data__ *data__, BOOL retain) {
  __INIT_VAR(data__->EN,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->ENO,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->FA_RAW,0,retain)
  __INIT_VAR(data__->FB_RAW,0,retain)
  __INIT_VAR(data__->RATIO_ALARM,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->RAW_MIN,__INT_LITERAL(0),retain)
  __INIT_VAR(data__->RAW_MAX,__INT_LITERAL(1023),retain)
  __INIT_VAR(data__->RATIO_MIN,__REAL_LITERAL(0.4),retain)
  __INIT_VAR(data__->RATIO_MAX,__REAL_LITERAL(0.6),retain)
  __INIT_VAR(data__->RATIO_AB,0,retain)
}

#ifndef __POUS_INIT_ONLY__
// Code part
static void BLENDRATIO_S07_HUMAN_REF_body__(BLENDRATIO_S07_HUMAN_REF_data__ *data__) {
  // Control execution
  if (!__GET_VAR(data__->EN)) {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(FALSE));
    return;
  }
  else {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(TRUE));
  }
  // Initialise TEMP variables

  if ((__GET_VAR(data__->FB_RAW,) <= __INT_LITERAL(0))) {
    __SET_VAR(data__->,RATIO_ALARM,,__BOOL_LITERAL(TRUE));
    __SET_VAR(data__->,RATIO_AB,,__REAL_LITERAL(0.0));
  } else {
    __SET_VAR(data__->,RATIO_AB,,(___INT_TO_REAL(
      (BOOL)__BOOL_LITERAL(TRUE),
      NULL,
      (INT)__GET_VAR(data__->FA_RAW,)) / ___INT_TO_REAL(
      (BOOL)__BOOL_LITERAL(TRUE),
      NULL,
      (INT)__GET_VAR(data__->FB_RAW,))));
    __SET_VAR(data__->,RATIO_ALARM,,((__GET_VAR(data__->RATIO_AB,) < __GET_VAR(data__->RATIO_MIN,)) || (__GET_VAR(data__->RATIO_AB,) > __GET_VAR(data__->RATIO_MAX,))));
  };

  goto __end;

__end:
  return;
} // BLENDRATIO_S07_HUMAN_REF_body__() 

#endif




