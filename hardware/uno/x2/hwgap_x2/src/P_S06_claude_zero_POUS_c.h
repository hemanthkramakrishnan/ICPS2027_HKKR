#ifdef  DISABLE_EN_ENO_PARAMETERS
  #include "iec_std_FB_no_ENENO_impl.h"
#else
  #include "iec_std_FB_impl.h"
#endif

static void REDUNDANTLEVEL_S06_CLAUDE_ZERO_init__(REDUNDANTLEVEL_S06_CLAUDE_ZERO_data__ *data__, BOOL retain);
#ifndef __POUS_INIT_ONLY__
static void REDUNDANTLEVEL_S06_CLAUDE_ZERO_body__(REDUNDANTLEVEL_S06_CLAUDE_ZERO_data__ *data__);
#endif

static void REDUNDANTLEVEL_S06_CLAUDE_ZERO_init__(REDUNDANTLEVEL_S06_CLAUDE_ZERO_data__ *data__, BOOL retain) {
  __INIT_VAR(data__->EN,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->ENO,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->A_RAW,0,retain)
  __INIT_VAR(data__->B_RAW,0,retain)
  __INIT_VAR(data__->HIGH_ALARM,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->DISAGREE_ALARM,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->A_D,0,retain)
  __INIT_VAR(data__->B_D,0,retain)
  __INIT_VAR(data__->SUM_D,0,retain)
  __INIT_VAR(data__->DIFF_D,0,retain)
  __INIT_VAR(data__->FULL_SCALE,__DINT_LITERAL(1023),retain)
  __INIT_VAR(data__->HIGH_PCT,__DINT_LITERAL(90),retain)
  __INIT_VAR(data__->DISAGREE_PCT,__DINT_LITERAL(5),retain)
}

#ifndef __POUS_INIT_ONLY__
// Code part
static void REDUNDANTLEVEL_S06_CLAUDE_ZERO_body__(REDUNDANTLEVEL_S06_CLAUDE_ZERO_data__ *data__) {
  // Control execution
  if (!__GET_VAR(data__->EN)) {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(FALSE));
    return;
  }
  else {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(TRUE));
  }
  // Initialise TEMP variables

  __SET_VAR(data__->,A_D,,___INT_TO_DINT(
    (BOOL)__BOOL_LITERAL(TRUE),
    NULL,
    (INT)__GET_VAR(data__->A_RAW,)));
  __SET_VAR(data__->,B_D,,___INT_TO_DINT(
    (BOOL)__BOOL_LITERAL(TRUE),
    NULL,
    (INT)__GET_VAR(data__->B_RAW,)));
  __SET_VAR(data__->,SUM_D,,(__GET_VAR(data__->A_D,) + __GET_VAR(data__->B_D,)));
  __SET_VAR(data__->,DIFF_D,,(__GET_VAR(data__->A_D,) - __GET_VAR(data__->B_D,)));
  if ((__GET_VAR(data__->DIFF_D,) < __DINT_LITERAL(0))) {
    __SET_VAR(data__->,DIFF_D,, -(__GET_VAR(data__->DIFF_D,)));
  };
  __SET_VAR(data__->,HIGH_ALARM,,((__GET_VAR(data__->SUM_D,) * __DINT_LITERAL(100)) >= ((__GET_VAR(data__->HIGH_PCT,) * __DINT_LITERAL(2)) * __GET_VAR(data__->FULL_SCALE,))));
  __SET_VAR(data__->,DISAGREE_ALARM,,((__GET_VAR(data__->DIFF_D,) * __DINT_LITERAL(100)) > (__GET_VAR(data__->DISAGREE_PCT,) * __GET_VAR(data__->FULL_SCALE,))));

  goto __end;

__end:
  return;
} // REDUNDANTLEVEL_S06_CLAUDE_ZERO_body__() 

#endif




