/* S05_deepseek_rag: generated block, renamed; MATIEC's POUS.h and POUS.c included unchanged (renamed files). */
#include "iec_std_lib.h"
#define _____time_add __time_add
#define _____time_sub __time_sub
#define _____time_mul __time_mul
#define _____time_div __time_div
#include "accessor.h"
#include "P_S05_deepseek_rag_POUS.h"
#include "P_S05_deepseek_rag_POUS_c.h"
#include <string.h>
extern unsigned char hw_fb_mem[];
_Static_assert(sizeof(PRESSUREDEVIATION_S05_DEEPSEEK_RAG_data__) <= 512, "block larger than hw_fb_mem");
void p_S05_deepseek_rag_reset(void) { PRESSUREDEVIATION_S05_DEEPSEEK_RAG_data__ *fb = (PRESSUREDEVIATION_S05_DEEPSEEK_RAG_data__ *)hw_fb_mem; memset(fb, 0, sizeof *fb); PRESSUREDEVIATION_S05_DEEPSEEK_RAG_init__(fb, 0); }
void p_S05_deepseek_rag_scan(const long *in, long *out) {
  PRESSUREDEVIATION_S05_DEEPSEEK_RAG_data__ *fb = (PRESSUREDEVIATION_S05_DEEPSEEK_RAG_data__ *)hw_fb_mem;
  fb->PV_RAW.value = in[0];
  fb->SP_RAW.value = in[1];
  PRESSUREDEVIATION_S05_DEEPSEEK_RAG_body__(fb);
  out[0] = (long)fb->DEV_ALARM.value;
}
