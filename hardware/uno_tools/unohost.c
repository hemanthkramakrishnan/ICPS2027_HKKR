/* Drive a compiled sketch in simavr over its serial port, exactly as read_uno.py drives the board.
   Usage: unohost firmware.elf commands.txt > replies.txt
   Sends each line of commands.txt (plus '\n') and prints the board's one-line reply. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <simavr/sim_avr.h>
#include <simavr/sim_elf.h>
#include <simavr/avr_uart.h>

static char rx[256]; static int rxn = 0, got_line = 0;
static char outline[256];
static int xon = 1;
static void on_out(struct avr_irq_t *irq, uint32_t v, void *p) {
  char c = (char)v;
  if (c == '\r') return;
  if (c == '\n') { rx[rxn] = 0; strcpy(outline, rx); rxn = 0; got_line = 1; return; }
  if (rxn < 255) rx[rxn++] = c;
}
static void on_xon(struct avr_irq_t *irq, uint32_t v, void *p) { xon = 1; }
static void on_xoff(struct avr_irq_t *irq, uint32_t v, void *p) { xon = 0; }

int main(int argc, char **argv) {
  elf_firmware_t f; memset(&f, 0, sizeof f);
  if (elf_read_firmware(argv[1], &f)) { fprintf(stderr, "cannot read %s\n", argv[1]); return 1; }
  avr_t *avr = avr_make_mcu_by_name("atmega328p");
  avr_init(avr); avr->frequency = 16000000; avr_load_firmware(avr, &f);
  avr->log = 0;
  uint32_t flags = 0; avr_ioctl(avr, AVR_IOCTL_UART_GET_FLAGS('0'), &flags);
  flags &= ~AVR_UART_FLAG_STDIO; avr_ioctl(avr, AVR_IOCTL_UART_SET_FLAGS('0'), &flags);
  avr_irq_t *out = avr_io_getirq(avr, AVR_IOCTL_UART_GETIRQ('0'), UART_IRQ_OUTPUT);
  avr_irq_t *in = avr_io_getirq(avr, AVR_IOCTL_UART_GETIRQ('0'), UART_IRQ_INPUT);
  avr_irq_register_notify(out, on_out, NULL);
  avr_irq_register_notify(avr_io_getirq(avr, AVR_IOCTL_UART_GETIRQ('0'), UART_IRQ_OUT_XON), on_xon, NULL);
  avr_irq_register_notify(avr_io_getirq(avr, AVR_IOCTL_UART_GETIRQ('0'), UART_IRQ_OUT_XOFF), on_xoff, NULL);
  /* wait for the READY banner */
  long guard = 0;
  while (!got_line && guard++ < 200000000L) { int st = avr_run(avr); if (st == cpu_Done || st == cpu_Crashed) return 2; }
  printf("%s\n", outline); got_line = 0;
  FILE *cmd = fopen(argv[2], "r"); char line[256];
  while (fgets(line, sizeof line, cmd)) {
    line[strcspn(line, "\r\n")] = 0;
    size_t n = strlen(line);
    for (size_t i = 0; i <= n; i++) {
      char c = i < n ? line[i] : '\n';
      while (!xon) avr_run(avr);
      avr_raise_irq(in, (uint8_t)c);
      for (int s = 0; s < 400; s++) avr_run(avr);   /* ~ one byte time at 115200 */
    }
    guard = 0;
    while (!got_line && guard++ < 50000000L) { int st = avr_run(avr); if (st == cpu_Done || st == cpu_Crashed) return 3; }
    if (!got_line) { fprintf(stderr, "timeout on: %s\n", line); return 4; }
    printf("%s\n", outline); got_line = 0;
  }
  return 0;
}
