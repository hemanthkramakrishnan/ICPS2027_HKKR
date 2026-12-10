#ifdef  DISABLE_EN_ENO_PARAMETERS
  #include "iec_std_FB_no_ENENO_impl.h"
#else
  #include "iec_std_FB_impl.h"
#endif

static void ALARMLATCHACK_S10_QWEN_RAG_init__(ALARMLATCHACK_S10_QWEN_RAG_data__ *data__, BOOL retain);
#ifndef __POUS_INIT_ONLY__
static void ALARMLATCHACK_S10_QWEN_RAG_body__(ALARMLATCHACK_S10_QWEN_RAG_data__ *data__);
#endif

static void ALARMLATCHACK_S10_QWEN_RAG_init__(ALARMLATCHACK_S10_QWEN_RAG_data__ *data__, BOOL retain) {
  __INIT_VAR(data__->EN,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->ENO,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->HP_SWITCH,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->ACK_PB,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->HP_ALARM,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->INIT,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->ACK_LAST,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->ACK_RISE,__BOOL_LITERAL(FALSE),retain)
}

#ifndef __POUS_INIT_ONLY__
// Code part
static void ALARMLATCHACK_S10_QWEN_RAG_body__(ALARMLATCHACK_S10_QWEN_RAG_data__ *data__) {
  // Control execution
  if (!__GET_VAR(data__->EN)) {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(FALSE));
    return;
  }
  else {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(TRUE));
  }
  // Initialise TEMP variables

  if (!(__GET_VAR(data__->INIT,))) {
    __SET_VAR(data__->,INIT,,__BOOL_LITERAL(TRUE));
    __SET_VAR(data__->,ACK_LAST,,__GET_VAR(data__->ACK_PB,));
  };
  __SET_VAR(data__->,ACK_RISE,,(__GET_VAR(data__->ACK_PB,) && !(__GET_VAR(data__->ACK_LAST,))));
  if (__GET_VAR(data__->HP_SWITCH,)) {
    __SET_VAR(data__->,HP_ALARM,,__BOOL_LITERAL(TRUE));
  } else if (__GET_VAR(data__->ACK_RISE,)) {
    __SET_VAR(data__->,HP_ALARM,,__BOOL_LITERAL(FALSE));
  };
  __SET_VAR(data__->,ACK_LAST,,__GET_VAR(data__->ACK_PB,));

  goto __end;

__end:
  return;
} // ALARMLATCHACK_S10_QWEN_RAG_body__() 

#endif




