#ifdef  DISABLE_EN_ENO_PARAMETERS
  #include "iec_std_FB_no_ENENO_impl.h"
#else
  #include "iec_std_FB_impl.h"
#endif

static void PRESSUREDEVIATION_S05_DEEPSEEK_ZERO_init__(PRESSUREDEVIATION_S05_DEEPSEEK_ZERO_data__ *data__, BOOL retain);
#ifndef __POUS_INIT_ONLY__
static void PRESSUREDEVIATION_S05_DEEPSEEK_ZERO_body__(PRESSUREDEVIATION_S05_DEEPSEEK_ZERO_data__ *data__);
#endif

static void PRESSUREDEVIATION_S05_DEEPSEEK_ZERO_init__(PRESSUREDEVIATION_S05_DEEPSEEK_ZERO_data__ *data__, BOOL retain) {
  __INIT_VAR(data__->EN,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->ENO,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->PV_RAW,0,retain)
  __INIT_VAR(data__->SP_RAW,0,retain)
  __INIT_VAR(data__->DEV_ALARM,__BOOL_LITERAL(FALSE),retain)
}

#ifndef __POUS_INIT_ONLY__
// Code part
static void PRESSUREDEVIATION_S05_DEEPSEEK_ZERO_body__(PRESSUREDEVIATION_S05_DEEPSEEK_ZERO_data__ *data__) {
  // Control execution
  if (!__GET_VAR(data__->EN)) {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(FALSE));
    return;
  }
  else {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(TRUE));
  }
  // Initialise TEMP variables

  __SET_VAR(data__->,DEV_ALARM,,(___ABS__INT__INT(
    (BOOL)__BOOL_LITERAL(TRUE),
    NULL,
    (INT)(__GET_VAR(data__->PV_RAW,) - __GET_VAR(data__->SP_RAW,))) > __INT_LITERAL(50)));

  goto __end;

__end:
  return;
} // PRESSUREDEVIATION_S05_DEEPSEEK_ZERO_body__() 

#endif




