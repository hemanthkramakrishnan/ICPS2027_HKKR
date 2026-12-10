#ifndef HW_RUNNER_H
#define HW_RUNNER_H
#ifdef __cplusplus
extern "C" {
#endif
int hw_n_progs(void);
void hw_set_time(long k);
void hw_reset(int i);
void hw_scan(int i, const long *in, long *out);
#ifdef __cplusplus
}
#endif
#endif
