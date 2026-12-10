/* S11_deepseek_one: generated block, renamed; MATIEC's POUS.h and POUS.c included unchanged (renamed files). */
#include "iec_std_lib.h"
#define _____time_add __time_add
#define _____time_sub __time_sub
#define _____time_mul __time_mul
#define _____time_div __time_div
#include "accessor.h"
#include "P_S11_deepseek_one_POUS.h"
#include "P_S11_deepseek_one_POUS_c.h"
#include <string.h>
extern unsigned char hw_fb_mem[];
_Static_assert(sizeof(FILLRESUME_S11_DEEPSEEK_ONE_data__) <= 512, "block larger than hw_fb_mem");
void p_S11_deepseek_one_reset(void) { FILLRESUME_S11_DEEPSEEK_ONE_data__ *fb = (FILLRESUME_S11_DEEPSEEK_ONE_data__ *)hw_fb_mem; memset(fb, 0, sizeof *fb); FILLRESUME_S11_DEEPSEEK_ONE_init__(fb, 0); }
void p_S11_deepseek_one_scan(const long *in, long *out) {
  FILLRESUME_S11_DEEPSEEK_ONE_data__ *fb = (FILLRESUME_S11_DEEPSEEK_ONE_data__ *)hw_fb_mem;
  fb->FILL_REQ.value = in[0];
  fb->SENSOR_FAULT.value = in[1];
  fb->RESUME_PB.value = in[2];
  FILLRESUME_S11_DEEPSEEK_ONE_body__(fb);
  out[0] = (long)fb->FILL_VALVE.value;
}
