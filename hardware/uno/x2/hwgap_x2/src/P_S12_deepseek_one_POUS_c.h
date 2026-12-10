#ifdef  DISABLE_EN_ENO_PARAMETERS
  #include "iec_std_FB_no_ENENO_impl.h"
#else
  #include "iec_std_FB_impl.h"
#endif

static void CONVEYORINTERLOCK_S12_DEEPSEEK_ONE_init__(CONVEYORINTERLOCK_S12_DEEPSEEK_ONE_data__ *data__, BOOL retain);
#ifndef __POUS_INIT_ONLY__
static void CONVEYORINTERLOCK_S12_DEEPSEEK_ONE_body__(CONVEYORINTERLOCK_S12_DEEPSEEK_ONE_data__ *data__);
#endif

static void CONVEYORINTERLOCK_S12_DEEPSEEK_ONE_init__(CONVEYORINTERLOCK_S12_DEEPSEEK_ONE_data__ *data__, BOOL retain) {
  __INIT_VAR(data__->EN,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->ENO,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->RUN_CMD,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->GUARD_CLOSED,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->ESTOP_ACTIVE,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->DOWNSTREAM_FULL,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->CONV_RUN,__BOOL_LITERAL(FALSE),retain)
}

#ifndef __POUS_INIT_ONLY__
// Code part
static void CONVEYORINTERLOCK_S12_DEEPSEEK_ONE_body__(CONVEYORINTERLOCK_S12_DEEPSEEK_ONE_data__ *data__) {
  // Control execution
  if (!__GET_VAR(data__->EN)) {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(FALSE));
    return;
  }
  else {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(TRUE));
  }
  // Initialise TEMP variables

  __SET_VAR(data__->,CONV_RUN,,(((__GET_VAR(data__->RUN_CMD,) && __GET_VAR(data__->GUARD_CLOSED,)) && !(__GET_VAR(data__->ESTOP_ACTIVE,))) && !(__GET_VAR(data__->DOWNSTREAM_FULL,))));

  goto __end;

__end:
  return;
} // CONVEYORINTERLOCK_S12_DEEPSEEK_ONE_body__() 

#endif




