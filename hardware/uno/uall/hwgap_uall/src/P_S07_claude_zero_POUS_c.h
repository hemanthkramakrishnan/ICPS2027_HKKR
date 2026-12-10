#ifdef  DISABLE_EN_ENO_PARAMETERS
  #include "iec_std_FB_no_ENENO_impl.h"
#else
  #include "iec_std_FB_impl.h"
#endif

static void BLENDRATIO_S07_CLAUDE_ZERO_init__(BLENDRATIO_S07_CLAUDE_ZERO_data__ *data__, BOOL retain);
#ifndef __POUS_INIT_ONLY__
static void BLENDRATIO_S07_CLAUDE_ZERO_body__(BLENDRATIO_S07_CLAUDE_ZERO_data__ *data__);
#endif

static void BLENDRATIO_S07_CLAUDE_ZERO_init__(BLENDRATIO_S07_CLAUDE_ZERO_data__ *data__, BOOL retain) {
  __INIT_VAR(data__->EN,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->ENO,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->FA_RAW,0,retain)
  __INIT_VAR(data__->FB_RAW,0,retain)
  __INIT_VAR(data__->RATIO_ALARM,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->RAW_MIN,__INT_LITERAL(0),retain)
  __INIT_VAR(data__->RAW_MAX,__INT_LITERAL(1023),retain)
  __INIT_VAR(data__->FA_EU_MIN,__REAL_LITERAL(0.0),retain)
  __INIT_VAR(data__->FA_EU_MAX,__REAL_LITERAL(1023.0),retain)
  __INIT_VAR(data__->FB_EU_MIN,__REAL_LITERAL(0.0),retain)
  __INIT_VAR(data__->FB_EU_MAX,__REAL_LITERAL(1023.0),retain)
  __INIT_VAR(data__->RATIO_LO,__REAL_LITERAL(0.40),retain)
  __INIT_VAR(data__->RATIO_HI,__REAL_LITERAL(0.60),retain)
  __INIT_VAR(data__->FA_EU,0,retain)
  __INIT_VAR(data__->FB_EU,0,retain)
  __INIT_VAR(data__->RATIO,0,retain)
  __INIT_VAR(data__->RAW_VALID,__BOOL_LITERAL(FALSE),retain)
}

#ifndef __POUS_INIT_ONLY__
// Code part
static void BLENDRATIO_S07_CLAUDE_ZERO_body__(BLENDRATIO_S07_CLAUDE_ZERO_data__ *data__) {
  // Control execution
  if (!__GET_VAR(data__->EN)) {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(FALSE));
    return;
  }
  else {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(TRUE));
  }
  // Initialise TEMP variables

  __SET_VAR(data__->,RAW_VALID,,((((__GET_VAR(data__->FA_RAW,) >= __GET_VAR(data__->RAW_MIN,)) && (__GET_VAR(data__->FA_RAW,) <= __GET_VAR(data__->RAW_MAX,))) && (__GET_VAR(data__->FB_RAW,) >= __GET_VAR(data__->RAW_MIN,))) && (__GET_VAR(data__->FB_RAW,) <= __GET_VAR(data__->RAW_MAX,))));
  if (!(__GET_VAR(data__->RAW_VALID,))) {
    __SET_VAR(data__->,RATIO,,__REAL_LITERAL(0.0));
    __SET_VAR(data__->,RATIO_ALARM,,__BOOL_LITERAL(TRUE));
  } else {
    __SET_VAR(data__->,FA_EU,,(__GET_VAR(data__->FA_EU_MIN,) + ((___INT_TO_REAL(
      (BOOL)__BOOL_LITERAL(TRUE),
      NULL,
      (INT)(__GET_VAR(data__->FA_RAW,) - __GET_VAR(data__->RAW_MIN,))) / ___INT_TO_REAL(
      (BOOL)__BOOL_LITERAL(TRUE),
      NULL,
      (INT)(__GET_VAR(data__->RAW_MAX,) - __GET_VAR(data__->RAW_MIN,)))) * (__GET_VAR(data__->FA_EU_MAX,) - __GET_VAR(data__->FA_EU_MIN,)))));
    __SET_VAR(data__->,FB_EU,,(__GET_VAR(data__->FB_EU_MIN,) + ((___INT_TO_REAL(
      (BOOL)__BOOL_LITERAL(TRUE),
      NULL,
      (INT)(__GET_VAR(data__->FB_RAW,) - __GET_VAR(data__->RAW_MIN,))) / ___INT_TO_REAL(
      (BOOL)__BOOL_LITERAL(TRUE),
      NULL,
      (INT)(__GET_VAR(data__->RAW_MAX,) - __GET_VAR(data__->RAW_MIN,)))) * (__GET_VAR(data__->FB_EU_MAX,) - __GET_VAR(data__->FB_EU_MIN,)))));
    if ((__GET_VAR(data__->FB_EU,) <= __REAL_LITERAL(0.0))) {
      __SET_VAR(data__->,RATIO,,__REAL_LITERAL(0.0));
      __SET_VAR(data__->,RATIO_ALARM,,__BOOL_LITERAL(TRUE));
    } else {
      __SET_VAR(data__->,RATIO,,(__GET_VAR(data__->FA_EU,) / __GET_VAR(data__->FB_EU,)));
      __SET_VAR(data__->,RATIO_ALARM,,((__GET_VAR(data__->RATIO,) < __GET_VAR(data__->RATIO_LO,)) || (__GET_VAR(data__->RATIO,) > __GET_VAR(data__->RATIO_HI,))));
    };
  };

  goto __end;

__end:
  return;
} // BLENDRATIO_S07_CLAUDE_ZERO_body__() 

#endif




