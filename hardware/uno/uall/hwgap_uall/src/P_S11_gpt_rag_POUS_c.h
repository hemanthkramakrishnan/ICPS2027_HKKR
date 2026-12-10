#ifdef  DISABLE_EN_ENO_PARAMETERS
  #include "iec_std_FB_no_ENENO_impl.h"
#else
  #include "iec_std_FB_impl.h"
#endif

static void FILLRESUME_S11_GPT_RAG_init__(FILLRESUME_S11_GPT_RAG_data__ *data__, BOOL retain);
#ifndef __POUS_INIT_ONLY__
static void FILLRESUME_S11_GPT_RAG_body__(FILLRESUME_S11_GPT_RAG_data__ *data__);
#endif

static void FILLRESUME_S11_GPT_RAG_init__(FILLRESUME_S11_GPT_RAG_data__ *data__, BOOL retain) {
  __INIT_VAR(data__->EN,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->ENO,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->FILL_REQ,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->SENSOR_FAULT,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->RESUME_PB,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->FILL_VALVE,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->RESUME_PENDING,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->RESUME_PREV,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->RESUME_RISE,__BOOL_LITERAL(FALSE),retain)
}

#ifndef __POUS_INIT_ONLY__
// Code part
static void FILLRESUME_S11_GPT_RAG_body__(FILLRESUME_S11_GPT_RAG_data__ *data__) {
  // Control execution
  if (!__GET_VAR(data__->EN)) {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(FALSE));
    return;
  }
  else {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(TRUE));
  }
  // Initialise TEMP variables

  __SET_VAR(data__->,RESUME_RISE,,(__GET_VAR(data__->RESUME_PB,) && !(__GET_VAR(data__->RESUME_PREV,))));
  __SET_VAR(data__->,RESUME_PREV,,__GET_VAR(data__->RESUME_PB,));
  if (!(__GET_VAR(data__->FILL_REQ,))) {
    __SET_VAR(data__->,RESUME_PENDING,,__BOOL_LITERAL(FALSE));
  } else if (__GET_VAR(data__->SENSOR_FAULT,)) {
    __SET_VAR(data__->,RESUME_PENDING,,__BOOL_LITERAL(TRUE));
  } else if ((__GET_VAR(data__->RESUME_PENDING,) && __GET_VAR(data__->RESUME_RISE,))) {
    __SET_VAR(data__->,RESUME_PENDING,,__BOOL_LITERAL(FALSE));
  };
  __SET_VAR(data__->,FILL_VALVE,,((__GET_VAR(data__->FILL_REQ,) && !(__GET_VAR(data__->SENSOR_FAULT,))) && !(__GET_VAR(data__->RESUME_PENDING,))));

  goto __end;

__end:
  return;
} // FILLRESUME_S11_GPT_RAG_body__() 

#endif




