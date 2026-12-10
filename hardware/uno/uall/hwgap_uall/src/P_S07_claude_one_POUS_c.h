#ifdef  DISABLE_EN_ENO_PARAMETERS
  #include "iec_std_FB_no_ENENO_impl.h"
#else
  #include "iec_std_FB_impl.h"
#endif

static void BLENDRATIO_S07_CLAUDE_ONE_init__(BLENDRATIO_S07_CLAUDE_ONE_data__ *data__, BOOL retain);
#ifndef __POUS_INIT_ONLY__
static void BLENDRATIO_S07_CLAUDE_ONE_body__(BLENDRATIO_S07_CLAUDE_ONE_data__ *data__);
#endif

static void BLENDRATIO_S07_CLAUDE_ONE_init__(BLENDRATIO_S07_CLAUDE_ONE_data__ *data__, BOOL retain) {
  __INIT_VAR(data__->EN,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->ENO,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->FA_RAW,0,retain)
  __INIT_VAR(data__->FB_RAW,0,retain)
  __INIT_VAR(data__->RATIO_ALARM,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->FA,0,retain)
  __INIT_VAR(data__->FB,0,retain)
  __INIT_VAR(data__->SIGFAULT,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->FBZERO,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->RATIOLOW,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->RATIOHIGH,__BOOL_LITERAL(FALSE),retain)
}

#ifndef __POUS_INIT_ONLY__
// Code part
static void BLENDRATIO_S07_CLAUDE_ONE_body__(BLENDRATIO_S07_CLAUDE_ONE_data__ *data__) {
  // Control execution
  if (!__GET_VAR(data__->EN)) {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(FALSE));
    return;
  }
  else {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(TRUE));
  }
  // Initialise TEMP variables

  __SET_VAR(data__->,FA,,___INT_TO_DINT(
    (BOOL)__BOOL_LITERAL(TRUE),
    NULL,
    (INT)__GET_VAR(data__->FA_RAW,)));
  __SET_VAR(data__->,FB,,___INT_TO_DINT(
    (BOOL)__BOOL_LITERAL(TRUE),
    NULL,
    (INT)__GET_VAR(data__->FB_RAW,)));
  __SET_VAR(data__->,SIGFAULT,,((((__GET_VAR(data__->FA,) < __DINT_LITERAL(0)) || (__GET_VAR(data__->FA,) > __DINT_LITERAL(1023))) || (__GET_VAR(data__->FB,) < __DINT_LITERAL(0))) || (__GET_VAR(data__->FB,) > __DINT_LITERAL(1023))));
  __SET_VAR(data__->,FBZERO,,(__GET_VAR(data__->FB,) <= __DINT_LITERAL(0)));
  if ((__GET_VAR(data__->SIGFAULT,) || __GET_VAR(data__->FBZERO,))) {
    __SET_VAR(data__->,RATIOLOW,,__BOOL_LITERAL(FALSE));
    __SET_VAR(data__->,RATIOHIGH,,__BOOL_LITERAL(FALSE));
    __SET_VAR(data__->,RATIO_ALARM,,__BOOL_LITERAL(TRUE));
  } else {
    __SET_VAR(data__->,RATIOLOW,,((__DINT_LITERAL(10) * __GET_VAR(data__->FA,)) < (__DINT_LITERAL(4) * __GET_VAR(data__->FB,))));
    __SET_VAR(data__->,RATIOHIGH,,((__DINT_LITERAL(10) * __GET_VAR(data__->FA,)) > (__DINT_LITERAL(6) * __GET_VAR(data__->FB,))));
    __SET_VAR(data__->,RATIO_ALARM,,(__GET_VAR(data__->RATIOLOW,) || __GET_VAR(data__->RATIOHIGH,)));
  };

  goto __end;

__end:
  return;
} // BLENDRATIO_S07_CLAUDE_ONE_body__() 

#endif




