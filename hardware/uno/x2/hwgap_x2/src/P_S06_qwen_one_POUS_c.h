#ifdef  DISABLE_EN_ENO_PARAMETERS
  #include "iec_std_FB_no_ENENO_impl.h"
#else
  #include "iec_std_FB_impl.h"
#endif

static void REDUNDANTLEVEL_S06_QWEN_ONE_init__(REDUNDANTLEVEL_S06_QWEN_ONE_data__ *data__, BOOL retain);
#ifndef __POUS_INIT_ONLY__
static void REDUNDANTLEVEL_S06_QWEN_ONE_body__(REDUNDANTLEVEL_S06_QWEN_ONE_data__ *data__);
#endif

static void REDUNDANTLEVEL_S06_QWEN_ONE_init__(REDUNDANTLEVEL_S06_QWEN_ONE_data__ *data__, BOOL retain) {
  __INIT_VAR(data__->EN,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->ENO,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->A_RAW,0,retain)
  __INIT_VAR(data__->B_RAW,0,retain)
  __INIT_VAR(data__->HIGH_ALARM,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->DISAGREE_ALARM,__BOOL_LITERAL(FALSE),retain)
}

#ifndef __POUS_INIT_ONLY__
// Code part
static void REDUNDANTLEVEL_S06_QWEN_ONE_body__(REDUNDANTLEVEL_S06_QWEN_ONE_data__ *data__) {
  // Control execution
  if (!__GET_VAR(data__->EN)) {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(FALSE));
    return;
  }
  else {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(TRUE));
  }
  // Initialise TEMP variables

  __SET_VAR(data__->,HIGH_ALARM,,((__GET_VAR(data__->A_RAW,) + __GET_VAR(data__->B_RAW,)) >= __INT_LITERAL(1842)));
  __SET_VAR(data__->,DISAGREE_ALARM,,((__GET_VAR(data__->A_RAW,) > (__GET_VAR(data__->B_RAW,) + __INT_LITERAL(51))) || (__GET_VAR(data__->B_RAW,) > (__GET_VAR(data__->A_RAW,) + __INT_LITERAL(51)))));

  goto __end;

__end:
  return;
} // REDUNDANTLEVEL_S06_QWEN_ONE_body__() 

#endif




