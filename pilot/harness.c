#include "iec_std_lib.h"
IEC_TIME __CURRENT_TIME;
IEC_BOOL __DEBUG;
#include "accessor.h"
#include "POUS.h"
#include "POUS.c"

int nondet_int(void);

int main(void) {
  TANKALARM_data__ fb;
  __CPROVER_array_set(&fb, 0);   /* no forced vars: zero all flags before init */
  TANKALARM_init__(&fb, 0);
  int raw = nondet_int();
  __CPROVER_assume(raw >= 0 && raw <= 1023);   /* hardware input range: 10-bit analog card */
  fb.ADC.value = (IEC_INT)raw;
  TANKALARM_body__(&fb);
  /* engineer's safety property: at or above 80% (819 counts), alarm must be ON */
  if (raw >= 819) __CPROVER_assert(fb.ALARM.value, "high-level alarm fires at >= 80%");
  return 0;
}
