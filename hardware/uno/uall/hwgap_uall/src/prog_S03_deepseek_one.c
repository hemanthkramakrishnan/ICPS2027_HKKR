/* S03_deepseek_one: generated block, renamed; MATIEC's POUS.h and POUS.c included unchanged (renamed files). */
#include "iec_std_lib.h"
#define _____time_add __time_add
#define _____time_sub __time_sub
#define _____time_mul __time_mul
#define _____time_div __time_div
#include "accessor.h"
#include "P_S03_deepseek_one_POUS.h"
#include "P_S03_deepseek_one_POUS_c.h"
#include <string.h>
extern unsigned char hw_fb_mem[];
_Static_assert(sizeof(FLOWTOTALIZER_S03_DEEPSEEK_ONE_data__) <= 512, "block larger than hw_fb_mem");
void p_S03_deepseek_one_reset(void) { FLOWTOTALIZER_S03_DEEPSEEK_ONE_data__ *fb = (FLOWTOTALIZER_S03_DEEPSEEK_ONE_data__ *)hw_fb_mem; memset(fb, 0, sizeof *fb); FLOWTOTALIZER_S03_DEEPSEEK_ONE_init__(fb, 0); }
void p_S03_deepseek_one_scan(const long *in, long *out) {
  FLOWTOTALIZER_S03_DEEPSEEK_ONE_data__ *fb = (FLOWTOTALIZER_S03_DEEPSEEK_ONE_data__ *)hw_fb_mem;
  fb->FLOW_RAW.value = in[0];
  fb->RESET.value = in[1];
  FLOWTOTALIZER_S03_DEEPSEEK_ONE_body__(fb);
  out[0] = (long)fb->BATCH_DONE.value;
}
