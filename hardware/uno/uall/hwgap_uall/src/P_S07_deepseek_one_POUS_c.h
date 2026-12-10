#ifdef  DISABLE_EN_ENO_PARAMETERS
  #include "iec_std_FB_no_ENENO_impl.h"
#else
  #include "iec_std_FB_impl.h"
#endif

static void BLENDRATIO_S07_DEEPSEEK_ONE_init__(BLENDRATIO_S07_DEEPSEEK_ONE_data__ *data__, BOOL retain);
#ifndef __POUS_INIT_ONLY__
static void BLENDRATIO_S07_DEEPSEEK_ONE_body__(BLENDRATIO_S07_DEEPSEEK_ONE_data__ *data__);
#endif

static void BLENDRATIO_S07_DEEPSEEK_ONE_init__(BLENDRATIO_S07_DEEPSEEK_ONE_data__ *data__, BOOL retain) {
  __INIT_VAR(data__->EN,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->ENO,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->FA_RAW,0,retain)
  __INIT_VAR(data__->FB_RAW,0,retain)
  __INIT_VAR(data__->RATIO_ALARM,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->FA_SCALED,0,retain)
  __INIT_VAR(data__->FB_LOW,0,retain)
  __INIT_VAR(data__->FB_HIGH,0,retain)
}

#ifndef __POUS_INIT_ONLY__
// Code part
static void BLENDRATIO_S07_DEEPSEEK_ONE_body__(BLENDRATIO_S07_DEEPSEEK_ONE_data__ *data__) {
  // Control execution
  if (!__GET_VAR(data__->EN)) {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(FALSE));
    return;
  }
  else {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(TRUE));
  }
  // Initialise TEMP variables

  if ((__GET_VAR(data__->FB_RAW,) == __INT_LITERAL(0))) {
    __SET_VAR(data__->,RATIO_ALARM,,__BOOL_LITERAL(TRUE));
  } else {
    __SET_VAR(data__->,FA_SCALED,,(__GET_VAR(data__->FA_RAW,) * __INT_LITERAL(10)));
    __SET_VAR(data__->,FB_LOW,,(__GET_VAR(data__->FB_RAW,) * __INT_LITERAL(4)));
    __SET_VAR(data__->,FB_HIGH,,(__GET_VAR(data__->FB_RAW,) * __INT_LITERAL(6)));
    if (((__GET_VAR(data__->FA_SCALED,) < __GET_VAR(data__->FB_LOW,)) || (__GET_VAR(data__->FA_SCALED,) > __GET_VAR(data__->FB_HIGH,)))) {
      __SET_VAR(data__->,RATIO_ALARM,,__BOOL_LITERAL(TRUE));
    } else {
      __SET_VAR(data__->,RATIO_ALARM,,__BOOL_LITERAL(FALSE));
    };
  };

  goto __end;

__end:
  return;
} // BLENDRATIO_S07_DEEPSEEK_ONE_body__() 

#endif




