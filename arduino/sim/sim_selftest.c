// Bare-metal ATmega328P build of the self-test, for simavr. Same alarm_logic.h as the sketch.
#define F_CPU 16000000UL
#include <avr/io.h>
#include <stdio.h>
#include <avr/sleep.h>
#include <avr/interrupt.h>
#include "../tank_alarm/alarm_logic.h"
static int uart_putc(char c, FILE *f) { (void)f; while (!(UCSR0A & (1<<UDRE0))); UDR0 = c; return 0; }
static FILE out = FDEV_SETUP_STREAM(uart_putc, NULL, _FDEV_SETUP_WRITE);
int main(void) {
  UCSR0B = (1<<TXEN0); stdout = &out;
  for (int16_t raw = 0; raw <= 1023; raw++) {
    volatile int16_t v = raw;   /* opaque to the optimizer: the loop stays well-defined */
    Result a = alarm_int(v), b = alarm_dint(v);
    printf("SELF,%d,%ld,%ld,%u,%ld,%ld,%u,%u\n", raw, (long)a.prod, (long)a.percent, a.alarm,
           (long)b.prod, (long)b.percent, b.alarm, intended(raw));
  }
  printf("# done\n");
  cli(); sleep_cpu();     // simavr exits on sleep with interrupts disabled
}
