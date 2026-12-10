(* S10 - Alarm latch with acknowledge
   Human reference program (RO4). Written by HK from the narrative and interface only,
   the same information the AI models received. Do not edit the interface.

   Narrative:
   A high-pressure switch, hp_switch, trips the high-pressure alarm. Once on, the alarm stays on
   even if the switch resets. The operator clears the alarm by pressing ack_pb, but only after
   hp_switch has reset. Holding ack_pb down while the switch is still tripped must not clear the
   alarm when the switch later resets; a fresh press is required.

   Called once per scan cycle (100 ms).
   Written on: 2026-11-03    Time taken: 5 min
*)
FUNCTION_BLOCK AlarmLatchAck
VAR_INPUT
  hp_switch : BOOL;
  ack_pb : BOOL;
END_VAR
VAR_OUTPUT
  hp_alarm : BOOL;
END_VAR
VAR
  ack_trig : R_TRIG;
END_VAR

ack_trig(CLK := ack_pb);
IF hp_switch THEN
  hp_alarm := TRUE;
ELSIF ack_trig.Q THEN
  hp_alarm := FALSE;
END_IF;

END_FUNCTION_BLOCK
