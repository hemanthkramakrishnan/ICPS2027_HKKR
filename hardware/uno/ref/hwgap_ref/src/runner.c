#include "iec_types_all.h"
#include "runner.h"
unsigned char hw_fb_mem[512];
IEC_TIME __CURRENT_TIME;
IEC_BOOL __DEBUG;
double iec_lib_fmod(double x, double y) { return x - (double)(long long)(x / y) * y; }  /* runtime-provided in Beremiz */
void p_S01_human_ref_reset(void); void p_S01_human_ref_scan(const long *in, long *out);
void p_S02_human_ref_reset(void); void p_S02_human_ref_scan(const long *in, long *out);
void p_S03_human_ref_reset(void); void p_S03_human_ref_scan(const long *in, long *out);
void p_S04_human_ref_reset(void); void p_S04_human_ref_scan(const long *in, long *out);
void p_S05_human_ref_reset(void); void p_S05_human_ref_scan(const long *in, long *out);
void p_S06_human_ref_reset(void); void p_S06_human_ref_scan(const long *in, long *out);
void p_S07_human_ref_reset(void); void p_S07_human_ref_scan(const long *in, long *out);
void p_S08_human_ref_reset(void); void p_S08_human_ref_scan(const long *in, long *out);
void p_S09_human_ref_reset(void); void p_S09_human_ref_scan(const long *in, long *out);
void p_S10_human_ref_reset(void); void p_S10_human_ref_scan(const long *in, long *out);
void p_S11_human_ref_reset(void); void p_S11_human_ref_scan(const long *in, long *out);
void p_S12_human_ref_reset(void); void p_S12_human_ref_scan(const long *in, long *out);
void p_S13_human_ref_reset(void); void p_S13_human_ref_scan(const long *in, long *out);
void p_S14_human_ref_reset(void); void p_S14_human_ref_scan(const long *in, long *out);
void p_S15_human_ref_reset(void); void p_S15_human_ref_scan(const long *in, long *out);
void p_S01_human_v1_reset(void); void p_S01_human_v1_scan(const long *in, long *out);
int hw_n_progs(void) { return 16; }
void hw_set_time(long k) { __CURRENT_TIME.tv_sec = (k * 100L) / 1000L; __CURRENT_TIME.tv_nsec = ((k * 100L) % 1000L) * 1000000L; }
void hw_reset(int i) {
  switch (i) {
    case 0: p_S01_human_ref_reset(); break;
    case 1: p_S02_human_ref_reset(); break;
    case 2: p_S03_human_ref_reset(); break;
    case 3: p_S04_human_ref_reset(); break;
    case 4: p_S05_human_ref_reset(); break;
    case 5: p_S06_human_ref_reset(); break;
    case 6: p_S07_human_ref_reset(); break;
    case 7: p_S08_human_ref_reset(); break;
    case 8: p_S09_human_ref_reset(); break;
    case 9: p_S10_human_ref_reset(); break;
    case 10: p_S11_human_ref_reset(); break;
    case 11: p_S12_human_ref_reset(); break;
    case 12: p_S13_human_ref_reset(); break;
    case 13: p_S14_human_ref_reset(); break;
    case 14: p_S15_human_ref_reset(); break;
    case 15: p_S01_human_v1_reset(); break;
  }
}
void hw_scan(int i, const long *in, long *out) {
  switch (i) {
    case 0: p_S01_human_ref_scan(in, out); break;
    case 1: p_S02_human_ref_scan(in, out); break;
    case 2: p_S03_human_ref_scan(in, out); break;
    case 3: p_S04_human_ref_scan(in, out); break;
    case 4: p_S05_human_ref_scan(in, out); break;
    case 5: p_S06_human_ref_scan(in, out); break;
    case 6: p_S07_human_ref_scan(in, out); break;
    case 7: p_S08_human_ref_scan(in, out); break;
    case 8: p_S09_human_ref_scan(in, out); break;
    case 9: p_S10_human_ref_scan(in, out); break;
    case 10: p_S11_human_ref_scan(in, out); break;
    case 11: p_S12_human_ref_scan(in, out); break;
    case 12: p_S13_human_ref_scan(in, out); break;
    case 13: p_S14_human_ref_scan(in, out); break;
    case 14: p_S15_human_ref_scan(in, out); break;
    case 15: p_S01_human_v1_scan(in, out); break;
  }
}
