(* S09 - Pump start delay
   Human reference program (RO4). Written by HK from the narrative and interface only,
   the same information the AI models received. Do not edit the interface.

   Narrative:
   When the operator presses and holds start_pb, pump P-109 starts after a 5-second delay.
   Releasing start_pb before the delay finishes cancels the start. Once running, the pump stays on
   until stop_pb is pressed. stop_pb always takes priority.

   Called once per scan cycle (100 ms).
   Written on: 2026-11-02    Time taken: 10 min
*)
FUNCTION_BLOCK PumpStartDelay
VAR_INPUT
  start_pb : BOOL;
  stop_pb : BOOL;
END_VAR
VAR_OUTPUT
  pump_run : BOOL;
END_VAR
VAR
  delay_tmr : TON;
  start_en : BOOL;
END_VAR

delay_tmr(IN := (start_pb AND NOT stop_pb), PT := T#5S);
pump_run := (pump_run OR delay_tmr.q) AND NOT stop_pb;

END_FUNCTION_BLOCK
