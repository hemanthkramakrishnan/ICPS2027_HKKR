/* S06_deepseek_zero: generated block, renamed; MATIEC's POUS.h and POUS.c included unchanged (renamed files). */
#include "iec_std_lib.h"
#define _____time_add __time_add
#define _____time_sub __time_sub
#define _____time_mul __time_mul
#define _____time_div __time_div
#include "accessor.h"
#include "P_S06_deepseek_zero_POUS.h"
#include "P_S06_deepseek_zero_POUS_c.h"
#include <string.h>
extern unsigned char hw_fb_mem[];
_Static_assert(sizeof(REDUNDANTLEVEL_S06_DEEPSEEK_ZERO_data__) <= 512, "block larger than hw_fb_mem");
void p_S06_deepseek_zero_reset(void) { REDUNDANTLEVEL_S06_DEEPSEEK_ZERO_data__ *fb = (REDUNDANTLEVEL_S06_DEEPSEEK_ZERO_data__ *)hw_fb_mem; memset(fb, 0, sizeof *fb); REDUNDANTLEVEL_S06_DEEPSEEK_ZERO_init__(fb, 0); }
void p_S06_deepseek_zero_scan(const long *in, long *out) {
  REDUNDANTLEVEL_S06_DEEPSEEK_ZERO_data__ *fb = (REDUNDANTLEVEL_S06_DEEPSEEK_ZERO_data__ *)hw_fb_mem;
  fb->A_RAW.value = in[0];
  fb->B_RAW.value = in[1];
  REDUNDANTLEVEL_S06_DEEPSEEK_ZERO_body__(fb);
  out[0] = (long)fb->HIGH_ALARM.value;
  out[1] = (long)fb->DISAGREE_ALARM.value;
}
