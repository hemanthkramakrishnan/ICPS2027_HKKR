#ifdef  DISABLE_EN_ENO_PARAMETERS
  #include "iec_std_FB_no_ENENO_impl.h"
#else
  #include "iec_std_FB_impl.h"
#endif

static void PUMPDRYRUN_S02_DEEPSEEK_RAG_init__(PUMPDRYRUN_S02_DEEPSEEK_RAG_data__ *data__, BOOL retain);
#ifndef __POUS_INIT_ONLY__
static void PUMPDRYRUN_S02_DEEPSEEK_RAG_body__(PUMPDRYRUN_S02_DEEPSEEK_RAG_data__ *data__);
#endif

static void PUMPDRYRUN_S02_DEEPSEEK_RAG_init__(PUMPDRYRUN_S02_DEEPSEEK_RAG_data__ *data__, BOOL retain) {
  __INIT_VAR(data__->EN,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->ENO,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->RUN_CMD,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->LEVEL_RAW,0,retain)
  __INIT_VAR(data__->PUMP_RUN,__BOOL_LITERAL(FALSE),retain)
}

#ifndef __POUS_INIT_ONLY__
// Code part
static void PUMPDRYRUN_S02_DEEPSEEK_RAG_body__(PUMPDRYRUN_S02_DEEPSEEK_RAG_data__ *data__) {
  // Control execution
  if (!__GET_VAR(data__->EN)) {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(FALSE));
    return;
  }
  else {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(TRUE));
  }
  // Initialise TEMP variables

  __SET_VAR(data__->,PUMP_RUN,,(__GET_VAR(data__->RUN_CMD,) && (__GET_VAR(data__->LEVEL_RAW,) > __INT_LITERAL(102))));

  goto __end;

__end:
  return;
} // PUMPDRYRUN_S02_DEEPSEEK_RAG_body__() 

#endif




