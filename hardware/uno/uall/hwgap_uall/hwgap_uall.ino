// hwgap_uall: runs 65 generated PLC programs on an Arduino Uno. Do not edit; regenerate instead.
// Protocol (115200 baud, one command per line): P <i> select program, R reset block,
// S <k> <inputs...> run one scan at time k*100 ms -> "<out0> <out1>", N number of programs.
#include "src/runner.h"
char line[72];
byte n = 0;
int cur = -1;

void handle() {
  char *p = line;
  char cmd = *p++;
  long v[6] = {0, 0, 0, 0, 0, 0};
  int nv = 0;
  while (*p && nv < 6) {
    while (*p == ' ') p++;
    if (!*p) break;
    v[nv++] = strtol(p, &p, 10);
  }
  if (cmd == 'P') { cur = (int)v[0]; Serial.println(cur >= 0 && cur < hw_n_progs() ? F("OK") : F("ERR")); }
  else if (cmd == 'R') { hw_reset(cur); Serial.println(F("OK")); }
  else if (cmd == 'S') {
    long out[2] = {0, 0};
    hw_set_time(v[0]);
    hw_scan(cur, v + 1, out);
    Serial.print(out[0]); Serial.print(' '); Serial.println(out[1]);
  }
  else if (cmd == 'N') { Serial.println(hw_n_progs()); }
  else Serial.println(F("ERR"));
}

void setup() {
  Serial.begin(115200);
  Serial.println(F("READY uall"));
}

void loop() {
  while (Serial.available()) {
    char c = Serial.read();
    if (c == '\n') { line[n] = 0; handle(); n = 0; }
    else if (c != '\r' && n < sizeof(line) - 1) line[n++] = c;
  }
}
