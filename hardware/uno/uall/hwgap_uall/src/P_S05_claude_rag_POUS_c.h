#ifdef  DISABLE_EN_ENO_PARAMETERS
  #include "iec_std_FB_no_ENENO_impl.h"
#else
  #include "iec_std_FB_impl.h"
#endif

static void PRESSUREDEVIATION_S05_CLAUDE_RAG_init__(PRESSUREDEVIATION_S05_CLAUDE_RAG_data__ *data__, BOOL retain);
#ifndef __POUS_INIT_ONLY__
static void PRESSUREDEVIATION_S05_CLAUDE_RAG_body__(PRESSUREDEVIATION_S05_CLAUDE_RAG_data__ *data__);
#endif

static void PRESSUREDEVIATION_S05_CLAUDE_RAG_init__(PRESSUREDEVIATION_S05_CLAUDE_RAG_data__ *data__, BOOL retain) {
  __INIT_VAR(data__->EN,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->ENO,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->PV_RAW,0,retain)
  __INIT_VAR(data__->SP_RAW,0,retain)
  __INIT_VAR(data__->DEV_ALARM,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->DEV_LIMIT,__DINT_LITERAL(50),retain)
  __INIT_VAR(data__->PV_C,0,retain)
  __INIT_VAR(data__->SP_C,0,retain)
  __INIT_VAR(data__->DIFF,0,retain)
}

#ifndef __POUS_INIT_ONLY__
// Code part
static void PRESSUREDEVIATION_S05_CLAUDE_RAG_body__(PRESSUREDEVIATION_S05_CLAUDE_RAG_data__ *data__) {
  // Control execution
  if (!__GET_VAR(data__->EN)) {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(FALSE));
    return;
  }
  else {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(TRUE));
  }
  // Initialise TEMP variables

  __SET_VAR(data__->,PV_C,,___INT_TO_DINT(
    (BOOL)__BOOL_LITERAL(TRUE),
    NULL,
    (INT)__GET_VAR(data__->PV_RAW,)));
  __SET_VAR(data__->,SP_C,,___INT_TO_DINT(
    (BOOL)__BOOL_LITERAL(TRUE),
    NULL,
    (INT)__GET_VAR(data__->SP_RAW,)));
  __SET_VAR(data__->,PV_C,,___LIMIT__DINT__DINT__DINT__DINT(
    (BOOL)__BOOL_LITERAL(TRUE),
    NULL,
    (DINT)__DINT_LITERAL(0),
    (DINT)__GET_VAR(data__->PV_C,),
    (DINT)__DINT_LITERAL(1023)));
  __SET_VAR(data__->,SP_C,,___LIMIT__DINT__DINT__DINT__DINT(
    (BOOL)__BOOL_LITERAL(TRUE),
    NULL,
    (DINT)__DINT_LITERAL(0),
    (DINT)__GET_VAR(data__->SP_C,),
    (DINT)__DINT_LITERAL(1023)));
  __SET_VAR(data__->,DIFF,,(__GET_VAR(data__->PV_C,) - __GET_VAR(data__->SP_C,)));
  __SET_VAR(data__->,DEV_ALARM,,(___ABS__DINT__DINT(
    (BOOL)__BOOL_LITERAL(TRUE),
    NULL,
    (DINT)__GET_VAR(data__->DIFF,)) > __GET_VAR(data__->DEV_LIMIT,)));

  goto __end;

__end:
  return;
} // PRESSUREDEVIATION_S05_CLAUDE_RAG_body__() 

#endif




