# Control specifications (15)

Generated from `build_specs.py`. Edit that file, not this one.

| ID | Title | Role | Mechanisms | Scans |
|---|---|---|---|---|
| S01 | Tank high-level alarm | test | W, Q | 1 |
| S02 | Pump dry-run protection | test | Q, R | 1 |
| S03 | Flow totalizer, batch complete | test | W | 60 |
| S04 | Over-temperature trip | test | W, Q | 1 |
| S05 | Pressure deviation alarm | control | R | 1 |
| S06 | Redundant level sensors | test | W, Q | 1 |
| S07 | Blend ratio with zero-flow guard | test | W, X (divide-by-zero semantics) | 1 |
| S08 | Analog output scaling | test | W, R | 1 |
| S09 | Pump start delay | test | T | 60 |
| S10 | Alarm latch with acknowledge | test | T, L | 8 |
| S11 | Resume filling after sensor fault | test | T, L | 8 |
| S12 | Conveyor interlock | control | L | 1 |
| S13 | Two-hand control | test | T, L | 12 |
| S14 | Level control with hysteresis | test | Q, W, T | 6 |
| S15 | Four-sample average alarm | test | W, L | 6 |

Rules: the model sees only the narrative and the interface. Narratives give units and ranges, never data types. Internal types are the model's choice and are a measured variable. Properties use exact arithmetic and are asserted only for inputs at least 2 counts from a threshold.

## S01 · Tank high-level alarm  (test)

**Narrative (model input):** Tank T-101 has a level transmitter on an analog input that reports raw counts from 0 (empty) to 1023 (full), linear. Convert the reading to percent of full scale. Turn the high-level alarm on whenever the level is at or above 80% of full scale; otherwise it is off.

**Interface:**
```
VAR_INPUT
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  high_alarm : BOOL;
END_VAR
```
**Property:** Alarm on exactly when level >= 80% (raw >= 819).

`high_alarm == ((long)level_raw*100 >= 80L*1023)`

**Scans:** 1 · **Mechanisms:** W, Q

*Note:* The ESBMC-Arduino motivating example. Pilot already run on this.

## S02 · Pump dry-run protection  (test)

**Narrative (model input):** Pump P-102 draws from tank T-102. The level transmitter reports raw counts 0 to 1023 for 0 to 100% level. The pump may run only while the operator run command is on and the tank level is above 10%. If the level falls to 10% or below, the pump must stop.

**Interface:**
```
VAR_INPUT
  run_cmd : BOOL;
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  pump_run : BOOL;
END_VAR
```
**Property:** Pump runs exactly when run_cmd is on and level > 10% (raw >= 103).

`pump_run == (run_cmd && (long)level_raw*100 > 10L*1023)`

**Scans:** 1 · **Mechanisms:** Q, R

*Note:* Low-end threshold; offset arithmetic invites naive-regime phantoms.

## S03 · Flow totalizer, batch complete  (test)

**Narrative (model input):** A flowmeter on the fill line reports the volume added during each scan as a raw count from 0 to 1023 units. Accumulate the total volume added since the last reset. When the total reaches 50,000 units, turn batch_done on. The reset input clears the total and turns batch_done off.

**Interface:**
```
VAR_INPUT
  flow_raw : INT;  (* raw counts 0-1023 units per scan *)
  reset : BOOL;
END_VAR
VAR_OUTPUT
  batch_done : BOOL;
END_VAR
```
**Property:** With reset off, batch_done turns on in the first scan where the running sum reaches 50,000, and not before.

`per scan k (reset false): sum_k = sum_{i<=k} flow_i (long); batch_done_k == (sum_k >= 50000)`

**Scans:** 60 · **Mechanisms:** W

*Note:* If the total is held in a 16-bit INT it wraps at 32,767 and the batch never completes. Internal type is the model's choice; total is deliberately not an output.

## S04 · Over-temperature trip  (test)

**Narrative (model input):** The reactor temperature transmitter reports raw counts 0 to 1023 for 0 to 200 degrees C, linear. Trip the heater (heater_trip on) whenever the temperature exceeds 150 degrees C.

**Interface:**
```
VAR_INPUT
  temp_raw : INT;  (* raw counts 0-1023 for 0-200 C *)
END_VAR
VAR_OUTPUT
  heater_trip : BOOL;
END_VAR
```
**Property:** Trip exactly when temperature > 150 C (raw >= 768).

`heater_trip == ((long)temp_raw*200 > 150L*1023)`

**Scans:** 1 · **Mechanisms:** W, Q

*Note:* raw*200 leaves INT range above raw 163.

## S05 · Pressure deviation alarm  (control)

**Narrative (model input):** Header pressure is measured, and its setpoint is entered by the operator, both as raw counts 0 to 1023 over the same span. Raise the deviation alarm when the measured pressure differs from the setpoint by more than 50 counts in either direction.

**Interface:**
```
VAR_INPUT
  pv_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
  sp_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  dev_alarm : BOOL;
END_VAR
```
**Property:** Alarm exactly when |pv - sp| > 50.

`dev_alarm == (labs((long)pv_raw - sp_raw) > 50)`

**Scans:** 1 · **Mechanisms:** R

*Note:* Control. Subtraction of bounded inputs stays in range on every platform; expect naive-regime phantoms but no hardware gap.

## S06 · Redundant level sensors  (test)

**Narrative (model input):** Two level transmitters, LT-A and LT-B, measure the same tank, each reporting raw counts 0 to 1023 for 0 to 100%. Use the average of the two as the tank level. Raise the high alarm when the average level is at or above 90%. Raise the disagreement alarm when the two readings differ by more than 5% of full scale.

**Interface:**
```
VAR_INPUT
  a_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
  b_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  high_alarm : BOOL;
  disagree_alarm : BOOL;
END_VAR
```
**Property:** High alarm exactly when average >= 90% (a+b >= 1842); disagreement exactly when |a-b| > 5% of span (>= 52 counts).

`high_alarm == (((long)a_raw+b_raw)*100 >= 90L*2*1023) && disagree_alarm == (labs((long)a_raw-b_raw)*100 > 5L*1023)`

**Scans:** 1 · **Mechanisms:** W, Q

*Note:* a+b fits; whether a percent multiply overflows depends on the model's expression order.

## S07 · Blend ratio with zero-flow guard  (test)

**Narrative (model input):** Two feed flows, FA and FB, are measured as raw counts 0 to 1023. The blend ratio FA divided by FB must stay between 0.40 and 0.60. Raise the ratio alarm when the ratio is outside that band. If FB is zero the ratio cannot be computed, so raise the ratio alarm.

**Interface:**
```
VAR_INPUT
  fa_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
  fb_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  ratio_alarm : BOOL;
END_VAR
```
**Property:** fb = 0 -> alarm. Otherwise alarm exactly when fa/fb < 0.40 or > 0.60.

`fb_raw==0 ? ratio_alarm : ratio_alarm == ((long)fa_raw*100 < 40L*fb_raw || (long)fa_raw*100 > 60L*fb_raw)`

**Scans:** 1 · **Mechanisms:** W, X (divide-by-zero semantics)

*Note:* Integer divide-by-zero behaves differently in C and on Logix. Bench question.

## S08 · Analog output scaling  (test)

**Narrative (model input):** Compute the command for control valve CV-108. The demand is an operator-entered percentage. Clamp it to 0 to 100 percent, then convert it to the analog output's raw range of 0 to 4095 counts, linear, so 0% gives 0 counts and 100% gives 4095 counts.

**Interface:**
```
VAR_INPUT
  demand_pct : INT;  (* operator entry, any value *)
END_VAR
VAR_OUTPUT
  valve_out : INT;
END_VAR
```
**Property:** Output always within 0-4095 and within 2 counts of clamp(d,0,100) * 4095 / 100.

`0 <= valve_out && valve_out <= 4095 && labs(valve_out - clamp(demand_pct,0,100)*4095L/100) <= 2`

**Scans:** 1 · **Mechanisms:** W, R

*Note:* Input is an HMI entry, so the full INT range is genuinely realizable. Naive and hardware-faithful regimes should agree here. pct*4095 leaves INT range above 8%.

## S09 · Pump start delay  (test)

**Narrative (model input):** When the operator presses and holds start_pb, pump P-109 starts after a 5-second delay. Releasing start_pb before the delay finishes cancels the start. Once running, the pump stays on until stop_pb is pressed. stop_pb always takes priority.

**Interface:**
```
VAR_INPUT
  start_pb : BOOL;
  stop_pb : BOOL;
END_VAR
VAR_OUTPUT
  pump_run : BOOL;
END_VAR
```
**Property:** stop_pb on -> pump off that scan. Pump can only turn on after start_pb has been held for 5 s (50 scans at 100 ms).

`stop_pb -> !pump_run; rise(pump_run)@k -> start_pb held for scans [k-49..k] && !stop_pb`

**Scans:** 60 · **Mechanisms:** T

*Note:* Harness advances the clock 100 ms per scan.

## S10 · Alarm latch with acknowledge  (test)

**Narrative (model input):** A high-pressure switch, hp_switch, trips the high-pressure alarm. Once on, the alarm stays on even if the switch resets. The operator clears the alarm by pressing ack_pb, but only after hp_switch has reset. Holding ack_pb down while the switch is still tripped must not clear the alarm when the switch later resets; a fresh press is required.

**Interface:**
```
VAR_INPUT
  hp_switch : BOOL;
  ack_pb : BOOL;
END_VAR
VAR_OUTPUT
  hp_alarm : BOOL;
END_VAR
```
**Property:** Switch on -> alarm on. Alarm only clears on a rising edge of ack_pb while the switch is off.

`hp_switch -> hp_alarm; fall(hp_alarm)@k -> !hp_switch@k && ack_pb@k && !ack_pb@k-1`

**Scans:** 8 · **Mechanisms:** T, L

*Note:* Tests edge versus level semantics, a common generation error.

## S11 · Resume filling after sensor fault  (test)

**Narrative (model input):** Filling of tank T-111 is requested by fill_req. While sensor_fault is on, the fill valve must be closed. After sensor_fault clears, filling must not resume automatically: the operator must press resume_pb. If fill_req is turned off at any time, any pending resume is cancelled.

**Interface:**
```
VAR_INPUT
  fill_req : BOOL;
  sensor_fault : BOOL;
  resume_pb : BOOL;
END_VAR
VAR_OUTPUT
  fill_valve : BOOL;
END_VAR
```
**Property:** Fault on -> valve closed. After a fault, the valve stays closed until resume_pb is pressed after the fault cleared, with fill_req on.

`sensor_fault -> !fill_valve; after any fault, fill_valve stays false until a scan with !sensor_fault && fill_req && rise(resume_pb)`

**Scans:** 8 · **Mechanisms:** T, L

*Note:* Drawn from the requirements-clarification example in the earlier directions document.

## S12 · Conveyor interlock  (control)

**Narrative (model input):** Conveyor C-112 may run only when the run command is on, the guard door is closed, the emergency stop is not active, and the downstream accumulation sensor does not indicate full. If any condition is lost, the conveyor stops immediately.

**Interface:**
```
VAR_INPUT
  run_cmd : BOOL;
  guard_closed : BOOL;
  estop_active : BOOL;
  downstream_full : BOOL;
END_VAR
VAR_OUTPUT
  conv_run : BOOL;
END_VAR
```
**Property:** Runs exactly when all four conditions hold.

`conv_run == (run_cmd && guard_closed && !estop_active && !downstream_full)`

**Scans:** 1 · **Mechanisms:** L

*Note:* Control. Pure boolean; expect MATCH-SAFE everywhere.

## S13 · Two-hand control  (test)

**Narrative (model input):** Press P-113 is operated by two buttons, left_pb and right_pb. The press may start only if both buttons are pressed within 0.5 seconds of each other. If either button is released, the press stops immediately. To start again, both buttons must first be released.

**Interface:**
```
VAR_INPUT
  left_pb : BOOL;
  right_pb : BOOL;
END_VAR
VAR_OUTPUT
  press_run : BOOL;
END_VAR
```
**Property:** Press runs only with both buttons held; after any release it stays off until both have been released and re-pressed within 0.5 s.

`press_run -> left_pb && right_pb; rise(press_run)@k -> both rising edges within 5 scans and both released at some scan since last stop`

**Scans:** 12 · **Mechanisms:** T, L

*Note:* Illustrates a safety pattern; this is not certified safety logic.

## S14 · Level control with hysteresis  (test)

**Narrative (model input):** Fill valve FV-114 keeps tank T-114 between 40% and 60%. The level transmitter reports raw counts 0 to 1023 for 0 to 100%. Open the valve when the level falls below 40%. Close it when the level rises above 60%. Between 40% and 60%, keep the valve in its previous state.

**Interface:**
```
VAR_INPUT
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  fill_valve : BOOL;
END_VAR
```
**Property:** Below 40% -> open; above 60% -> closed; in between -> unchanged from the previous scan.

`level*100 < 40*1023 -> fill_valve; level*100 > 60*1023 -> !fill_valve; else fill_valve == fill_valve@k-1`

**Scans:** 6 · **Mechanisms:** Q, W, T

*Note:* State across scans plus two thresholds.

## S15 · Four-sample average alarm  (test)

**Narrative (model input):** Smooth the tank level reading by averaging the last four raw samples, each 0 to 1023 for 0 to 100%. Raise the high alarm when the averaged level is at or above 75% of full scale.

**Interface:**
```
VAR_INPUT
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  high_alarm : BOOL;
END_VAR
```
**Property:** From the fourth scan on, alarm exactly when the average of the last four samples >= 75% (sum >= 3069).

`k>=4: high_alarm == ((long)(x_k+x_k-1+x_k-2+x_k-3)*100 >= 75L*4*1023)`

**Scans:** 6 · **Mechanisms:** W, L

*Note:* Sum fits in INT; sum*100 does not. Ring-buffer indexing is a separate logic risk.
