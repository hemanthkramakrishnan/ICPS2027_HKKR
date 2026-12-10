#ifdef  DISABLE_EN_ENO_PARAMETERS
  #include "iec_std_FB_no_ENENO_impl.h"
#else
  #include "iec_std_FB_impl.h"
#endif

static void TWOHANDCONTROL_S13_QWEN_ZERO_init__(TWOHANDCONTROL_S13_QWEN_ZERO_data__ *data__, BOOL retain);
#ifndef __POUS_INIT_ONLY__
static void TWOHANDCONTROL_S13_QWEN_ZERO_body__(TWOHANDCONTROL_S13_QWEN_ZERO_data__ *data__);
#endif

static void TWOHANDCONTROL_S13_QWEN_ZERO_init__(TWOHANDCONTROL_S13_QWEN_ZERO_data__ *data__, BOOL retain) {
  __INIT_VAR(data__->EN,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->ENO,__BOOL_LITERAL(TRUE),retain)
  __INIT_VAR(data__->LEFT_PB,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->RIGHT_PB,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->PRESS_RUN,__BOOL_LITERAL(FALSE),retain)
  __INIT_VAR(data__->STATE,__INT_LITERAL(0),retain)
  __INIT_VAR(data__->DELAY_COUNT,__INT_LITERAL(0),retain)
}

#ifndef __POUS_INIT_ONLY__
// Code part
static void TWOHANDCONTROL_S13_QWEN_ZERO_body__(TWOHANDCONTROL_S13_QWEN_ZERO_data__ *data__) {
  // Control execution
  if (!__GET_VAR(data__->EN)) {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(FALSE));
    return;
  }
  else {
    __SET_VAR(data__->,ENO,,__BOOL_LITERAL(TRUE));
  }
  // Initialise TEMP variables

  {
    INT __case_expression = __GET_VAR(data__->STATE,);
    if ((__case_expression == __INT_LITERAL(0))) {
      __SET_VAR(data__->,PRESS_RUN,,__BOOL_LITERAL(FALSE));
      __SET_VAR(data__->,DELAY_COUNT,,__INT_LITERAL(0));
      if ((__GET_VAR(data__->LEFT_PB,) && __GET_VAR(data__->RIGHT_PB,))) {
        __SET_VAR(data__->,STATE,,__INT_LITERAL(3));
        __SET_VAR(data__->,PRESS_RUN,,__BOOL_LITERAL(TRUE));
      } else if (__GET_VAR(data__->LEFT_PB,)) {
        __SET_VAR(data__->,STATE,,__INT_LITERAL(1));
      } else if (__GET_VAR(data__->RIGHT_PB,)) {
        __SET_VAR(data__->,STATE,,__INT_LITERAL(2));
      };
    }
    else if ((__case_expression == __INT_LITERAL(1))) {
      __SET_VAR(data__->,PRESS_RUN,,__BOOL_LITERAL(FALSE));
      if ((__GET_VAR(data__->LEFT_PB,) && __GET_VAR(data__->RIGHT_PB,))) {
        __SET_VAR(data__->,STATE,,__INT_LITERAL(3));
        __SET_VAR(data__->,PRESS_RUN,,__BOOL_LITERAL(TRUE));
        __SET_VAR(data__->,DELAY_COUNT,,__INT_LITERAL(0));
      } else if (__GET_VAR(data__->LEFT_PB,)) {
        __SET_VAR(data__->,DELAY_COUNT,,(__GET_VAR(data__->DELAY_COUNT,) + __INT_LITERAL(1)));
        if ((__GET_VAR(data__->DELAY_COUNT,) >= __INT_LITERAL(5))) {
          __SET_VAR(data__->,STATE,,__INT_LITERAL(4));
          __SET_VAR(data__->,DELAY_COUNT,,__INT_LITERAL(0));
        };
      } else {
        __SET_VAR(data__->,DELAY_COUNT,,__INT_LITERAL(0));
        if (__GET_VAR(data__->RIGHT_PB,)) {
          __SET_VAR(data__->,STATE,,__INT_LITERAL(2));
        } else {
          __SET_VAR(data__->,STATE,,__INT_LITERAL(0));
        };
      };
    }
    else if ((__case_expression == __INT_LITERAL(2))) {
      __SET_VAR(data__->,PRESS_RUN,,__BOOL_LITERAL(FALSE));
      if ((__GET_VAR(data__->LEFT_PB,) && __GET_VAR(data__->RIGHT_PB,))) {
        __SET_VAR(data__->,STATE,,__INT_LITERAL(3));
        __SET_VAR(data__->,PRESS_RUN,,__BOOL_LITERAL(TRUE));
        __SET_VAR(data__->,DELAY_COUNT,,__INT_LITERAL(0));
      } else if (__GET_VAR(data__->RIGHT_PB,)) {
        __SET_VAR(data__->,DELAY_COUNT,,(__GET_VAR(data__->DELAY_COUNT,) + __INT_LITERAL(1)));
        if ((__GET_VAR(data__->DELAY_COUNT,) >= __INT_LITERAL(5))) {
          __SET_VAR(data__->,STATE,,__INT_LITERAL(4));
          __SET_VAR(data__->,DELAY_COUNT,,__INT_LITERAL(0));
        };
      } else {
        __SET_VAR(data__->,DELAY_COUNT,,__INT_LITERAL(0));
        if (__GET_VAR(data__->LEFT_PB,)) {
          __SET_VAR(data__->,STATE,,__INT_LITERAL(1));
        } else {
          __SET_VAR(data__->,STATE,,__INT_LITERAL(0));
        };
      };
    }
    else if ((__case_expression == __INT_LITERAL(3))) {
      if ((__GET_VAR(data__->LEFT_PB,) && __GET_VAR(data__->RIGHT_PB,))) {
        __SET_VAR(data__->,PRESS_RUN,,__BOOL_LITERAL(TRUE));
      } else {
        __SET_VAR(data__->,PRESS_RUN,,__BOOL_LITERAL(FALSE));
        __SET_VAR(data__->,DELAY_COUNT,,__INT_LITERAL(0));
        if ((__GET_VAR(data__->LEFT_PB,) || __GET_VAR(data__->RIGHT_PB,))) {
          __SET_VAR(data__->,STATE,,__INT_LITERAL(4));
        } else {
          __SET_VAR(data__->,STATE,,__INT_LITERAL(0));
        };
      };
    }
    else if ((__case_expression == __INT_LITERAL(4))) {
      __SET_VAR(data__->,PRESS_RUN,,__BOOL_LITERAL(FALSE));
      __SET_VAR(data__->,DELAY_COUNT,,__INT_LITERAL(0));
      if ((!(__GET_VAR(data__->LEFT_PB,)) && !(__GET_VAR(data__->RIGHT_PB,)))) {
        __SET_VAR(data__->,STATE,,__INT_LITERAL(0));
      };
    }
    else {
      __SET_VAR(data__->,STATE,,__INT_LITERAL(0));
      __SET_VAR(data__->,PRESS_RUN,,__BOOL_LITERAL(FALSE));
      __SET_VAR(data__->,DELAY_COUNT,,__INT_LITERAL(0));
    }
  };

  goto __end;

__end:
  return;
} // TWOHANDCONTROL_S13_QWEN_ZERO_body__() 

#endif




