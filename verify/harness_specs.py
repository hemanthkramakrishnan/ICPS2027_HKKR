"""Per-spec CBMC harness definitions (one entry per spec in specs/specs.json).

Each spec lists its inputs, scan count and the pre-registered property written in C.
The property runs after every scan k, with these names available:
  I_<name>[k]   input value at scan k   (long long, BOOLs are 0/1)
  O_<name>[k]   output value at scan k  (long long)
  k             scan index, 0-based
  FAR(a, b, tol)  true when |a - b| >= tol   (the 2-count threshold rule)
History before scan 0 reads as 0 (FALSE), matching a freshly initialised block.
All property arithmetic is exact (long long), as in SPECS.md.

Input kinds:
  raw   analog raw counts. Hardware-faithful: 0..1023. Model-level: full INT range.
  hmi   operator entry, any INT value in every regime (S08).
  bool  BOOL in every regime.
"""

T = 2  # threshold tolerance in raw counts (pre-registered)

SPECS = {
    "S01": dict(inputs=[("level_raw", "raw")], outputs=["high_alarm"], scans=1, prop="""
        if (FAR(I_level_raw[k]*100, 80LL*1023, T*100))
            CHECK(O_high_alarm[k] == (I_level_raw[k]*100 >= 80LL*1023), "S01 alarm iff level >= 80%");
    """),
    "S02": dict(inputs=[("run_cmd", "bool"), ("level_raw", "raw")], outputs=["pump_run"], scans=1, prop="""
        if (FAR(I_level_raw[k]*100, 10LL*1023, T*100))
            CHECK(O_pump_run[k] == (I_run_cmd[k] && I_level_raw[k]*100 > 10LL*1023), "S02 pump iff run and level > 10%");
    """),
    # S03: 50 scans, not the 60 in SPECS.md. 50 is the shortest window in which the total can reach
    # 50,000 (reset scan + 49 x 1023 = 50,127). At 60 scans CBMC does not finish a SAFE proof
    # within 5 minutes; at 50 it takes ~15 s. Logged as a harness deviation (notebook 2026-10-15).
    "S03": dict(inputs=[("flow_raw", "raw"), ("reset", "bool")], outputs=["batch_done"], scans=50, fixed={"reset": "k == 0"}, prop="""
        if (k == 0) sum = 0; else sum += I_flow_raw[k];
        if (k > 0 && FAR(sum, 50000, T))
            CHECK(O_batch_done[k] == (sum >= 50000), "S03 batch_done iff total >= 50000");
    """, state="long long sum = 0;"),
    "S04": dict(inputs=[("temp_raw", "raw")], outputs=["heater_trip"], scans=1, prop="""
        if (FAR(I_temp_raw[k]*200, 150LL*1023, T*200))
            CHECK(O_heater_trip[k] == (I_temp_raw[k]*200 > 150LL*1023), "S04 trip iff temp > 150 C");
    """),
    "S05": dict(inputs=[("pv_raw", "raw"), ("sp_raw", "raw")], outputs=["dev_alarm"], scans=1, prop="""
        { long long d = I_pv_raw[k] - I_sp_raw[k]; if (d < 0) d = -d;
          if (FAR(d, 50, T)) CHECK(O_dev_alarm[k] == (d > 50), "S05 alarm iff |pv-sp| > 50"); }
    """),
    "S06": dict(inputs=[("a_raw", "raw"), ("b_raw", "raw")], outputs=["high_alarm", "disagree_alarm"], scans=1, prop="""
        { long long s = I_a_raw[k] + I_b_raw[k]; long long d = I_a_raw[k] - I_b_raw[k]; if (d < 0) d = -d;
          if (FAR(s*100, 90LL*2*1023, 2*T*100))
              CHECK(O_high_alarm[k] == (s*100 >= 90LL*2*1023), "S06 high iff average >= 90%");
          if (FAR(d*100, 5LL*1023, T*100))
              CHECK(O_disagree_alarm[k] == (d*100 > 5LL*1023), "S06 disagree iff |a-b| > 5%"); }
    """),
    "S07": dict(inputs=[("fa_raw", "raw"), ("fb_raw", "raw")], outputs=["ratio_alarm"], scans=1, prop="""
        { long long a = I_fa_raw[k], b = I_fb_raw[k];
          if (b == 0) CHECK(O_ratio_alarm[k], "S07 alarm when fb = 0");
          else if (FAR(a*100, 40*b, T*100) && FAR(a*100, 60*b, T*100))
              CHECK(O_ratio_alarm[k] == (a*100 < 40*b || a*100 > 60*b), "S07 alarm iff ratio outside 0.40-0.60"); }
    """),
    "S08": dict(inputs=[("demand_pct", "hmi")], outputs=["valve_out"], scans=1, prop="""
        { long long d = I_demand_pct[k]; if (d < 0) d = 0; if (d > 100) d = 100;
          long long want = d*4095/100, got = O_valve_out[k], e = got - want; if (e < 0) e = -e;
          CHECK(got >= 0 && got <= 4095 && e <= 2, "S08 output in range and within 2 counts"); }
    """),
    "S09": dict(inputs=[("start_pb", "bool"), ("stop_pb", "bool")], outputs=["pump_run"], scans=60, prop="""
        if (I_stop_pb[k]) CHECK(!O_pump_run[k], "S09 stop_pb forces pump off");
        if (O_pump_run[k] && !PREV(O_pump_run, k)) {
            int ok = (k >= 49) && !I_stop_pb[k];
            for (int j = k - 49; ok && j <= k; j++) if (j < 0 || !I_start_pb[j]) ok = 0;
            CHECK(ok, "S09 pump starts only after start_pb held 5 s");
        }
    """),
    "S10": dict(inputs=[("hp_switch", "bool"), ("ack_pb", "bool")], outputs=["hp_alarm"], scans=8, prop="""
        if (I_hp_switch[k]) CHECK(O_hp_alarm[k], "S10 switch on -> alarm on");
        if (!O_hp_alarm[k] && PREV(O_hp_alarm, k))
            CHECK(!I_hp_switch[k] && I_ack_pb[k] && !PREV(I_ack_pb, k), "S10 clears only on fresh ack with switch reset");
    """),
    "S11": dict(inputs=[("fill_req", "bool"), ("sensor_fault", "bool"), ("resume_pb", "bool")], outputs=["fill_valve"], scans=8, prop="""
        if (I_sensor_fault[k]) blocked = 1;
        else if (blocked && I_fill_req[k] && I_resume_pb[k] && !PREV(I_resume_pb, k)) blocked = 0;
        if (I_sensor_fault[k]) CHECK(!O_fill_valve[k], "S11 fault -> valve closed");
        if (blocked) CHECK(!O_fill_valve[k], "S11 no auto-resume after fault");
        /* ALT = ENGINEER-ADJUDICATED reading (HK, 2026-10-15, after seeing the outputs; reported
           separately from the pre-registered verdict). A resume is owed only if a sensor fault
           occurs while fill_req is on. Withdrawing fill_req at any time (fault on or off) cancels
           the owed resume. The fault itself must always clear before the valve may open. */
        if (!I_fill_req[k]) blocked_alt = 0;
        else if (I_sensor_fault[k]) blocked_alt = 1;
        else if (blocked_alt && I_resume_pb[k] && !PREV(I_resume_pb, k)) blocked_alt = 0;
        if (I_sensor_fault[k]) CHECK(!O_fill_valve[k], "ALT S11 fault -> valve closed");
        if (blocked_alt) CHECK(!O_fill_valve[k], "ALT S11 resume owed after a fault during a fill request");
    """, state="int blocked = 0, blocked_alt = 0;"),
    "S12": dict(inputs=[("run_cmd", "bool"), ("guard_closed", "bool"), ("estop_active", "bool"), ("downstream_full", "bool")],
                outputs=["conv_run"], scans=1, prop="""
        CHECK(O_conv_run[k] == (I_run_cmd[k] && I_guard_closed[k] && !I_estop_active[k] && !I_downstream_full[k]), "S12 runs iff all permissives");
    """),
    "S13": dict(inputs=[("left_pb", "bool"), ("right_pb", "bool")], outputs=["press_run"], scans=12, prop="""
        if (I_left_pb[k] && !PREV(I_left_pb, k)) rise_l = k;
        if (I_right_pb[k] && !PREV(I_right_pb, k)) rise_r = k;
        if (O_press_run[k]) CHECK(I_left_pb[k] && I_right_pb[k], "S13 runs only with both buttons held");
        if (O_press_run[k] && !PREV(O_press_run, k)) {
            long long gap = rise_l - rise_r; if (gap < 0) gap = -gap;
            CHECK(released && rise_l >= 0 && rise_r >= 0 && gap <= 5, "S13 start needs release then both within 0.5 s");
            released = 0;
        }
        if (!I_left_pb[k] && !I_right_pb[k]) released = 1;
    """, state="int released = 1; long long rise_l = -100, rise_r = -100;"),
    "S14": dict(inputs=[("level_raw", "raw")], outputs=["fill_valve"], scans=6, prop="""
        { long long x = I_level_raw[k]*100;
          if (x <= 40LL*1023 - T*100) CHECK(O_fill_valve[k], "S14 below 40% -> open");
          if (x >= 60LL*1023 + T*100) CHECK(!O_fill_valve[k], "S14 above 60% -> closed");
          if (k >= 1 && x >= 40LL*1023 + T*100 && x <= 60LL*1023 - T*100)
              CHECK(O_fill_valve[k] == O_fill_valve[k-1], "S14 hold between 40% and 60%"); }
    """),
    "S15": dict(inputs=[("level_raw", "raw")], outputs=["high_alarm"], scans=6, prop="""
        if (k >= 3) {
            long long s = I_level_raw[k] + I_level_raw[k-1] + I_level_raw[k-2] + I_level_raw[k-3];
            if (FAR(s*100, 75LL*4*1023, 4*T*100))
                CHECK(O_high_alarm[k] == (s*100 >= 75LL*4*1023), "S15 alarm iff 4-sample average >= 75%");
        }
    """),
}
