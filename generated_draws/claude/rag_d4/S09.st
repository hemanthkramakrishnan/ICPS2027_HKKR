FUNCTION_BLOCK PumpStartDelay
VAR_INPUT
  start_pb : BOOL;
  stop_pb : BOOL;
END_VAR
VAR_OUTPUT
  pump_run : BOOL;
END_VAR
VAR
  start_delay : TON;
  run_latch : BOOL;
END_VAR

(* Start delay timer: runs only while start_pb is held and stop_pb is not pressed.
   Releasing start_pb (or pressing stop_pb) resets the timer and cancels the start. *)
start_delay(IN := start_pb AND NOT stop_pb, PT := T#5S);

(* Stop always has priority *)
IF stop_pb THEN
  run_latch := FALSE;
ELSIF start_delay.Q THEN
  run_latch := TRUE;
END_IF;

pump_run := run_latch;

END_FUNCTION_BLOCK
