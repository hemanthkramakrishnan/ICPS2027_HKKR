#ifdef  DISABLE_EN_ENO_PARAMETERS
  #include "iec_std_FB_no_ENENO_impl.h"
#else
  #include "iec_std_FB_impl.h"
#endif

static void AVERAGEDALARM_S15_CLAUDE_ZERO_init__(AVERAGEDALARM_S15_CLAUDE_ZERO_data__ *data__, BOOL retain);
#ifndef __POUS_INIT_ONLY__
static void AVERAGEDALARM_S15_CLAUDE_ZERO_body__(AVERAGEDALARM_S15_CLAUDE_ZERO_data__ *data__);
#endif

static void AVERAGEDALARM_S15_CLAUDE_ZERO_init__(AVERAGEDALARM_S15_CLAUDE_ZERO_data__ *data__, BOOL retain) {
  __INIT_VAR(data__->EN,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->ENO,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->LEVEL_RAW,0,retain)
  __INIT_VAR(data__->HIGH_ALARM,__BOOL_LITERAL(FALSE),retain)
  {
    static const __ARRAY_OF_INT_4 temp = {{{0,0},{0,0},{0,0},{0,0}}};
    __SET_VAR(data__->,BUF,,temp);
  }
  __INIT_VAR(data__->IDX,__INT_LITERAL(0),retain)
  __INIT_VAR(data__->INITIALIZED,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->SAMPLE,0,retain)
  __INIT_VAR(data__->SUM,0,retain)
  __INIT_VAR(data__->AVG_RAW,0,retain)
  __INIT_VAR(data__->AVG_PCT,0,retain)
  __INIT_VAR(data__->I,0,retain)
  __INIT_VAR(data__->RAW_MIN,__INT_LITERAL(0),retain)
  __INIT_VAR(data__->RAW_MAX,__INT_LITERAL(1023),retain)
  __INIT_VAR(data__->ALARM_PCT,__REAL_LITERAL(75.0),retain)
}

#ifndef __POUS_INIT_ONLY__
// Code part
static void AVERAGEDALARM_S15_CLAUDE_ZERO_body__(AVERAGEDALARM_S15_CLAUDE_ZERO_data__ *data__) {
  // Control execution
  if (!__GET_VAR(data__->EN)) {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(FALSE));
    return;
  }
  else {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(TRUE));
  }
  // Initialise TEMP variables

  __SET_VAR(data__->,SAMPLE,,__GET_VAR(data__->LEVEL_RAW,));
  if ((__GET_VAR(data__->SAMPLE,) < __GET_VAR(data__->RAW_MIN,))) {
    __SET_VAR(data__->,SAMPLE,,__GET_VAR(data__->RAW_MIN,));
  } else if ((__GET_VAR(data__->SAMPLE,) > __GET_VAR(data__->RAW_MAX,))) {
    __SET_VAR(data__->,SAMPLE,,__GET_VAR(data__->RAW_MAX,));
  };
  if (!(__GET_VAR(data__->INITIALIZED,))) {
    /* FOR ... */
    __SET_VAR(data__->,I,,__INT_LITERAL(0));
    {
      int __do_increment = 0;
      while(1) {
        if(__do_increment){
          /* BY ... (of FOR loop) */
          __SET_VAR(data__->,I,,(__GET_VAR(data__->I,) + __INT_LITERAL(1)));
        } else __do_increment = 1;
        if(__GET_VAR(data__->I,) <= __INT_LITERAL(3)        ){
          __SET_VAR(data__->,BUF.value.table[(__GET_VAR(data__->I,)) - (0)],,__GET_VAR(data__->SAMPLE,));
        }else break;
      }
    } /* END_FOR */;
    __SET_VAR(data__->,IDX,,__INT_LITERAL(0));
    __SET_VAR(data__->,INITIALIZED,,__BOOL_LITERAL(TRUE));
  };
  __SET_VAR(data__->,BUF.value.table[(__GET_VAR(data__->IDX,)) - (0)],,__GET_VAR(data__->SAMPLE,));
  __SET_VAR(data__->,IDX,,(__GET_VAR(data__->IDX,) + __INT_LITERAL(1)));
  if ((__GET_VAR(data__->IDX,) > __INT_LITERAL(3))) {
    __SET_VAR(data__->,IDX,,__INT_LITERAL(0));
  };
  __SET_VAR(data__->,SUM,,__DINT_LITERAL(0));
  /* FOR ... */
  __SET_VAR(data__->,I,,__INT_LITERAL(0));
  {
    int __do_increment = 0;
    while(1) {
      if(__do_increment){
        /* BY ... (of FOR loop) */
        __SET_VAR(data__->,I,,(__GET_VAR(data__->I,) + __INT_LITERAL(1)));
      } else __do_increment = 1;
      if(__GET_VAR(data__->I,) <= __INT_LITERAL(3)      ){
        __SET_VAR(data__->,SUM,,(__GET_VAR(data__->SUM,) + ___INT_TO_DINT(
          (BOOL)__BOOL_LITERAL(TRUE),
          NULL,
          (INT)__GET_VAR(data__->BUF.value.table[(__GET_VAR(data__->I,)) - (0)],))));
      }else break;
    }
  } /* END_FOR */;
  __SET_VAR(data__->,AVG_RAW,,(___DINT_TO_REAL(
    (BOOL)__BOOL_LITERAL(TRUE),
    NULL,
    (DINT)__GET_VAR(data__->SUM,)) / __REAL_LITERAL(4.0)));
  __SET_VAR(data__->,AVG_PCT,,(((__GET_VAR(data__->AVG_RAW,) - ___INT_TO_REAL(
    (BOOL)__BOOL_LITERAL(TRUE),
    NULL,
    (INT)__GET_VAR(data__->RAW_MIN,))) * __REAL_LITERAL(100.0)) / (___INT_TO_REAL(
    (BOOL)__BOOL_LITERAL(TRUE),
    NULL,
    (INT)__GET_VAR(data__->RAW_MAX,)) - ___INT_TO_REAL(
    (BOOL)__BOOL_LITERAL(TRUE),
    NULL,
    (INT)__GET_VAR(data__->RAW_MIN,)))));
  __SET_VAR(data__->,HIGH_ALARM,,(__GET_VAR(data__->AVG_PCT,) >= __GET_VAR(data__->ALARM_PCT,)));

  goto __end;

__end:
  return;
} // AVERAGEDALARM_S15_CLAUDE_ZERO_body__() 

#endif




