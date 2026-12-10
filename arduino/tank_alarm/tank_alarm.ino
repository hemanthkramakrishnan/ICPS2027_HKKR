// tank_alarm.ino - RQ1 on open hardware: does the board fail where the verifier predicted?
// Board: Arduino Uno R3 (ATmega328P, 16-bit int, 10-bit ADC). Serial Monitor at 115200 baud.
//
// Wiring
//   Potentiometer: outer legs to 5V and GND, middle (wiper) leg to A0.  (This is the "tank level".)
//   Built-in LED on pin 13 = INT alarm (the buggy version).
//   Optional: LED + 220 ohm resistor from pin 12 to GND = DINT alarm (the fixed version).
//
// Modes (type a letter in the Serial Monitor and press Enter)
//   S  self-test: runs every reading 0..1023 through both versions on the chip, prints CSV.
//      This tests the arithmetic on real silicon.
//   L  live (default): reads the real potentiometer through the real ADC every 250 ms.
//      This tests the physical input path.
#include "alarm_logic.h"

const uint8_t LED_INT = 13, LED_DINT = 12, POT = A0;
char mode = 'L';

void printRow(const char* tag, int16_t raw) {
  Result a = alarm_int(raw), b = alarm_dint(raw);
  Serial.print(tag); Serial.print(',');
  Serial.print(raw); Serial.print(',');
  Serial.print(a.prod); Serial.print(','); Serial.print(a.percent); Serial.print(','); Serial.print(a.alarm); Serial.print(',');
  Serial.print(b.prod); Serial.print(','); Serial.print(b.percent); Serial.print(','); Serial.print(b.alarm); Serial.print(',');
  Serial.println(intended(raw));
}

void setup() {
  pinMode(LED_INT, OUTPUT); pinMode(LED_DINT, OUTPUT);
  Serial.begin(115200);
  while (!Serial) {}
  Serial.println(F("# S01 tank alarm. Send S for self-test, L for live."));
  Serial.println(F("tag,adc,int_prod,int_percent,int_alarm,dint_prod,dint_percent,dint_alarm,intended"));
}

void loop() {
  if (Serial.available()) {
    char c = toupper(Serial.read());
    if (c == 'S' || c == 'L') mode = c;
  }
  if (mode == 'S') {
    for (int16_t raw = 0; raw <= 1023; raw++) {
      volatile int16_t v = raw;   // keeps the loop well-defined; see notebook 2026-10-14
      printRow("SELF", v);
    }
    Serial.println(F("# self-test done"));
    mode = 'L';
  } else {
    int16_t raw = analogRead(POT);
    digitalWrite(LED_INT, alarm_int(raw).alarm);
    digitalWrite(LED_DINT, alarm_dint(raw).alarm);
    printRow("LIVE", raw);
    delay(250);
  }
}
