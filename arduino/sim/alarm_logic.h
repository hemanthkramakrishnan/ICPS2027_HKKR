// alarm_logic.h - Spec S01 (tank high-level alarm), shared by the sketch and the simulator test.
//
// Line-for-line translation of the Structured Text in pilot/alarm_int.st and alarm_dint.st:
//     prod := level_raw * 100;  percent := prod / 1023;  high_alarm := percent >= 80;
// IEC 61131-3 fixes INT at 16 bits and DINT at 32 bits. On the AVR (Uno R3) C `int` is
// also 16 bits, so the INT version computes in 16 bits exactly as a PLC would.
//
// `volatile` stops the compiler from folding the three statements into one wider
// expression, so each intermediate is stored at its declared width, as on a PLC.
// Note for the paper: signed overflow is undefined behavior in C. What we measure is what
// avr-gcc actually emits; that is the point of measuring on the device.
#ifndef ALARM_LOGIC_H
#define ALARM_LOGIC_H
#include <stdint.h>

typedef struct { int32_t prod; int32_t percent; uint8_t alarm; } Result;

static Result alarm_int(int16_t level_raw) {          // INT intermediates (as LLMs often write)
  volatile int16_t prod = level_raw * 100;
  volatile int16_t percent = prod / 1023;
  Result r = { prod, percent, (uint8_t)(percent >= 80) };
  return r;
}

static Result alarm_dint(int16_t level_raw) {         // DINT intermediates (correct)
  volatile int32_t prod = (int32_t)level_raw * 100;
  volatile int32_t percent = prod / 1023;
  Result r = { prod, percent, (uint8_t)(percent >= 80) };
  return r;
}

// Ground truth from the spec, exact arithmetic: alarm iff level >= 80% of full scale.
static uint8_t intended(int16_t level_raw) { return (int32_t)level_raw * 100 >= 80L * 1023; }
#endif
