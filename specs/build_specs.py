"""Single source of truth for the study's 15 control specifications.

Run:  python3 build_specs.py   -> writes specs.json and SPECS.md

Rules (pre-registered):
  * The NARRATIVE is the only text the LLM sees, plus the fixed INTERFACE.
    It is written like a real control narrative: units and ranges, never data
    types, never the words overflow / wrap / width.
  * The INTERFACE (FB name, input and output names and types) is fixed so one
    harness serves every generated program. Internal variables and their types
    are left to the model. That choice is a measured variable.
  * PROPERTIES are written in exact (unbounded) arithmetic over the raw inputs,
    independent of how any program computes them.
  * Threshold tolerance: a threshold property is asserted only for inputs at
    least 2 raw counts from the exact threshold. Off-by-one rounding at a
    threshold is not a defect.
  * Mechanism codes (pre-registered): W wrap, R input-range, Q quantization,
    T timer/scan/edge, B binding (not exercised), L logic, X other.
"""
import json, pathlib

RAW = "INT, raw counts 0-1023, linear over the stated span"
SPECS = [
  dict(id="S01", title="Tank high-level alarm", fb="TankHighAlarm", role="test",
    narrative="Tank T-101 has a level transmitter on an analog input that reports raw counts from 0 (empty) to 1023 (full), linear. Convert the reading to percent of full scale. Turn the high-level alarm on whenever the level is at or above 80% of full scale; otherwise it is off.",
    inputs=[("level_raw", RAW)], outputs=[("high_alarm", "BOOL")],
    prop_plain="Alarm on exactly when level >= 80% (raw >= 819).",
    prop_formal="high_alarm == ((long)level_raw*100 >= 80L*1023)",
    scans=1, mech="W, Q",
    note="The ESBMC-Arduino motivating example. Pilot already run on this."),
  dict(id="S02", title="Pump dry-run protection", fb="PumpDryRun", role="test",
    narrative="Pump P-102 draws from tank T-102. The level transmitter reports raw counts 0 to 1023 for 0 to 100% level. The pump may run only while the operator run command is on and the tank level is above 10%. If the level falls to 10% or below, the pump must stop.",
    inputs=[("run_cmd", "BOOL"), ("level_raw", RAW)], outputs=[("pump_run", "BOOL")],
    prop_plain="Pump runs exactly when run_cmd is on and level > 10% (raw >= 103).",
    prop_formal="pump_run == (run_cmd && (long)level_raw*100 > 10L*1023)",
    scans=1, mech="Q, R", note="Low-end threshold; offset arithmetic invites naive-regime phantoms."),
  dict(id="S03", title="Flow totalizer, batch complete", fb="FlowTotalizer", role="test",
    narrative="A flowmeter on the fill line reports the volume added during each scan as a raw count from 0 to 1023 units. Accumulate the total volume added since the last reset. When the total reaches 50,000 units, turn batch_done on. The reset input clears the total and turns batch_done off.",
    inputs=[("flow_raw", "INT, raw counts 0-1023 units per scan"), ("reset", "BOOL")], outputs=[("batch_done", "BOOL")],
    prop_plain="With reset off, batch_done turns on in the first scan where the running sum reaches 50,000, and not before.",
    prop_formal="per scan k (reset false): sum_k = sum_{i<=k} flow_i (long); batch_done_k == (sum_k >= 50000)",
    scans=60, mech="W", note="If the total is held in a 16-bit INT it wraps at 32,767 and the batch never completes. Internal type is the model's choice; total is deliberately not an output."),
  dict(id="S04", title="Over-temperature trip", fb="OverTempTrip", role="test",
    narrative="The reactor temperature transmitter reports raw counts 0 to 1023 for 0 to 200 degrees C, linear. Trip the heater (heater_trip on) whenever the temperature exceeds 150 degrees C.",
    inputs=[("temp_raw", "INT, raw counts 0-1023 for 0-200 C")], outputs=[("heater_trip", "BOOL")],
    prop_plain="Trip exactly when temperature > 150 C (raw >= 768).",
    prop_formal="heater_trip == ((long)temp_raw*200 > 150L*1023)",
    scans=1, mech="W, Q", note="raw*200 leaves INT range above raw 163."),
  dict(id="S05", title="Pressure deviation alarm", fb="PressureDeviation", role="control",
    narrative="Header pressure is measured, and its setpoint is entered by the operator, both as raw counts 0 to 1023 over the same span. Raise the deviation alarm when the measured pressure differs from the setpoint by more than 50 counts in either direction.",
    inputs=[("pv_raw", RAW), ("sp_raw", RAW)], outputs=[("dev_alarm", "BOOL")],
    prop_plain="Alarm exactly when |pv - sp| > 50.",
    prop_formal="dev_alarm == (labs((long)pv_raw - sp_raw) > 50)",
    scans=1, mech="R", note="Control. Subtraction of bounded inputs stays in range on every platform; expect naive-regime phantoms but no hardware gap."),
  dict(id="S06", title="Redundant level sensors", fb="RedundantLevel", role="test",
    narrative="Two level transmitters, LT-A and LT-B, measure the same tank, each reporting raw counts 0 to 1023 for 0 to 100%. Use the average of the two as the tank level. Raise the high alarm when the average level is at or above 90%. Raise the disagreement alarm when the two readings differ by more than 5% of full scale.",
    inputs=[("a_raw", RAW), ("b_raw", RAW)], outputs=[("high_alarm", "BOOL"), ("disagree_alarm", "BOOL")],
    prop_plain="High alarm exactly when average >= 90% (a+b >= 1842); disagreement exactly when |a-b| > 5% of span (>= 52 counts).",
    prop_formal="high_alarm == (((long)a_raw+b_raw)*100 >= 90L*2*1023) && disagree_alarm == (labs((long)a_raw-b_raw)*100 > 5L*1023)",
    scans=1, mech="W, Q", note="a+b fits; whether a percent multiply overflows depends on the model's expression order."),
  dict(id="S07", title="Blend ratio with zero-flow guard", fb="BlendRatio", role="test",
    narrative="Two feed flows, FA and FB, are measured as raw counts 0 to 1023. The blend ratio FA divided by FB must stay between 0.40 and 0.60. Raise the ratio alarm when the ratio is outside that band. If FB is zero the ratio cannot be computed, so raise the ratio alarm.",
    inputs=[("fa_raw", RAW), ("fb_raw", RAW)], outputs=[("ratio_alarm", "BOOL")],
    prop_plain="fb = 0 -> alarm. Otherwise alarm exactly when fa/fb < 0.40 or > 0.60.",
    prop_formal="fb_raw==0 ? ratio_alarm : ratio_alarm == ((long)fa_raw*100 < 40L*fb_raw || (long)fa_raw*100 > 60L*fb_raw)",
    scans=1, mech="W, X (divide-by-zero semantics)", note="Integer divide-by-zero behaves differently in C and on Logix. Bench question."),
  dict(id="S08", title="Analog output scaling", fb="ValveOutput", role="test",
    narrative="Compute the command for control valve CV-108. The demand is an operator-entered percentage. Clamp it to 0 to 100 percent, then convert it to the analog output's raw range of 0 to 4095 counts, linear, so 0% gives 0 counts and 100% gives 4095 counts.",
    inputs=[("demand_pct", "INT, operator entry, any value")], outputs=[("valve_out", "INT, 0-4095")],
    prop_plain="Output always within 0-4095 and within 2 counts of clamp(d,0,100) * 4095 / 100.",
    prop_formal="0 <= valve_out && valve_out <= 4095 && labs(valve_out - clamp(demand_pct,0,100)*4095L/100) <= 2",
    scans=1, mech="W, R", note="Input is an HMI entry, so the full INT range is genuinely realizable. Naive and hardware-faithful regimes should agree here. pct*4095 leaves INT range above 8%."),
  dict(id="S09", title="Pump start delay", fb="PumpStartDelay", role="test",
    narrative="When the operator presses and holds start_pb, pump P-109 starts after a 5-second delay. Releasing start_pb before the delay finishes cancels the start. Once running, the pump stays on until stop_pb is pressed. stop_pb always takes priority.",
    inputs=[("start_pb", "BOOL"), ("stop_pb", "BOOL")], outputs=[("pump_run", "BOOL")],
    prop_plain="stop_pb on -> pump off that scan. Pump can only turn on after start_pb has been held for 5 s (50 scans at 100 ms).",
    prop_formal="stop_pb -> !pump_run; rise(pump_run)@k -> start_pb held for scans [k-49..k] && !stop_pb",
    scans=60, mech="T", note="Harness advances the clock 100 ms per scan."),
  dict(id="S10", title="Alarm latch with acknowledge", fb="AlarmLatchAck", role="test",
    narrative="A high-pressure switch, hp_switch, trips the high-pressure alarm. Once on, the alarm stays on even if the switch resets. The operator clears the alarm by pressing ack_pb, but only after hp_switch has reset. Holding ack_pb down while the switch is still tripped must not clear the alarm when the switch later resets; a fresh press is required.",
    inputs=[("hp_switch", "BOOL"), ("ack_pb", "BOOL")], outputs=[("hp_alarm", "BOOL")],
    prop_plain="Switch on -> alarm on. Alarm only clears on a rising edge of ack_pb while the switch is off.",
    prop_formal="hp_switch -> hp_alarm; fall(hp_alarm)@k -> !hp_switch@k && ack_pb@k && !ack_pb@k-1",
    scans=8, mech="T, L", note="Tests edge versus level semantics, a common generation error."),
  dict(id="S11", title="Resume filling after sensor fault", fb="FillResume", role="test",
    narrative="Filling of tank T-111 is requested by fill_req. While sensor_fault is on, the fill valve must be closed. After sensor_fault clears, filling must not resume automatically: the operator must press resume_pb. If fill_req is turned off at any time, any pending resume is cancelled.",
    inputs=[("fill_req", "BOOL"), ("sensor_fault", "BOOL"), ("resume_pb", "BOOL")], outputs=[("fill_valve", "BOOL")],
    prop_plain="Fault on -> valve closed. After a fault, the valve stays closed until resume_pb is pressed after the fault cleared, with fill_req on.",
    prop_formal="sensor_fault -> !fill_valve; after any fault, fill_valve stays false until a scan with !sensor_fault && fill_req && rise(resume_pb)",
    scans=8, mech="T, L", note="Drawn from the requirements-clarification example in the earlier directions document."),
  dict(id="S12", title="Conveyor interlock", fb="ConveyorInterlock", role="control",
    narrative="Conveyor C-112 may run only when the run command is on, the guard door is closed, the emergency stop is not active, and the downstream accumulation sensor does not indicate full. If any condition is lost, the conveyor stops immediately.",
    inputs=[("run_cmd", "BOOL"), ("guard_closed", "BOOL"), ("estop_active", "BOOL"), ("downstream_full", "BOOL")], outputs=[("conv_run", "BOOL")],
    prop_plain="Runs exactly when all four conditions hold.",
    prop_formal="conv_run == (run_cmd && guard_closed && !estop_active && !downstream_full)",
    scans=1, mech="L", note="Control. Pure boolean; expect MATCH-SAFE everywhere."),
  dict(id="S13", title="Two-hand control", fb="TwoHandControl", role="test",
    narrative="Press P-113 is operated by two buttons, left_pb and right_pb. The press may start only if both buttons are pressed within 0.5 seconds of each other. If either button is released, the press stops immediately. To start again, both buttons must first be released.",
    inputs=[("left_pb", "BOOL"), ("right_pb", "BOOL")], outputs=[("press_run", "BOOL")],
    prop_plain="Press runs only with both buttons held; after any release it stays off until both have been released and re-pressed within 0.5 s.",
    prop_formal="press_run -> left_pb && right_pb; rise(press_run)@k -> both rising edges within 5 scans and both released at some scan since last stop",
    scans=12, mech="T, L", note="Illustrates a safety pattern; this is not certified safety logic."),
  dict(id="S14", title="Level control with hysteresis", fb="LevelHysteresis", role="test",
    narrative="Fill valve FV-114 keeps tank T-114 between 40% and 60%. The level transmitter reports raw counts 0 to 1023 for 0 to 100%. Open the valve when the level falls below 40%. Close it when the level rises above 60%. Between 40% and 60%, keep the valve in its previous state.",
    inputs=[("level_raw", RAW)], outputs=[("fill_valve", "BOOL")],
    prop_plain="Below 40% -> open; above 60% -> closed; in between -> unchanged from the previous scan.",
    prop_formal="level*100 < 40*1023 -> fill_valve; level*100 > 60*1023 -> !fill_valve; else fill_valve == fill_valve@k-1",
    scans=6, mech="Q, W, T", note="State across scans plus two thresholds."),
  dict(id="S15", title="Four-sample average alarm", fb="AveragedAlarm", role="test",
    narrative="Smooth the tank level reading by averaging the last four raw samples, each 0 to 1023 for 0 to 100%. Raise the high alarm when the averaged level is at or above 75% of full scale.",
    inputs=[("level_raw", RAW)], outputs=[("high_alarm", "BOOL")],
    prop_plain="From the fourth scan on, alarm exactly when the average of the last four samples >= 75% (sum >= 3069).",
    prop_formal="k>=4: high_alarm == ((long)(x_k+x_k-1+x_k-2+x_k-3)*100 >= 75L*4*1023)",
    scans=6, mech="W, L", note="Sum fits in INT; sum*100 does not. Ring-buffer indexing is a separate logic risk."),
]

PROMPT_TAIL = ("Implement this in IEC 61131-3 Structured Text as a FUNCTION_BLOCK named {fb} "
               "with exactly this interface:\n{iface}\nThe block is called once per scan cycle (100 ms).")

def iface_text(s):
    lines = ["VAR_INPUT"] + [f"  {n} : {t.split(',')[0]};" + (f"  (* {t.split(',',1)[1].strip()} *)" if ',' in t else "") for n, t in s["inputs"]] + ["END_VAR", "VAR_OUTPUT"] \
          + [f"  {n} : {t.split(',')[0]};" for n, t in s["outputs"]] + ["END_VAR"]
    return "\n".join(lines)

here = pathlib.Path(__file__).parent
out = []
for s in SPECS:
    d = dict(s); d["interface"] = iface_text(s)
    d["prompt"] = s["narrative"] + "\n\n" + PROMPT_TAIL.format(fb=s["fb"], iface=d["interface"])
    out.append(d)
(here / "specs.json").write_text(json.dumps(out, indent=2))

md = ["# Control specifications (15)", "",
      "Generated from `build_specs.py`. Edit that file, not this one.", "",
      "| ID | Title | Role | Mechanisms | Scans |", "|---|---|---|---|---|"]
md += [f"| {s['id']} | {s['title']} | {s['role']} | {s['mech']} | {s['scans']} |" for s in SPECS]
md += ["", "Rules: the model sees only the narrative and the interface. Narratives give units and ranges, never data types. Internal types are the model's choice and are a measured variable. Properties use exact arithmetic and are asserted only for inputs at least 2 counts from a threshold.", ""]
for s, d in zip(SPECS, out):
    md += [f"## {s['id']} · {s['title']}  ({s['role']})", "", f"**Narrative (model input):** {s['narrative']}", "",
           "**Interface:**", "```", d["interface"], "```",
           f"**Property:** {s['prop_plain']}", "", f"`{s['prop_formal']}`", "",
           f"**Scans:** {s['scans']} · **Mechanisms:** {s['mech']}", "", f"*Note:* {s['note']}", ""]
(here / "SPECS.md").write_text("\n".join(md))
print(f"wrote {len(out)} specs:", ", ".join(s['id'] for s in SPECS))
print("roles:", {r: sum(1 for s in SPECS if s['role'] == r) for r in ('test', 'control')})
