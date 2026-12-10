FUNCTION_BLOCK PumpStartDelay
VAR_INPUT
  start_pb : BOOL;
  stop_pb : BOOL;
END_VAR
VAR_OUTPUT
  pump_run : BOOL;
END_VAR
VAR
  start_delay : TON;   (* 5 s hold-to-start timer *)
END_VAR

(* Start delay timer: runs only while start_pb is held and stop_pb is not pressed.
   Releasing start_pb (or pressing stop_pb) resets the timer and cancels the start. *)
start_delay(IN := start_pb AND NOT stop_pb AND NOT pump_run, PT := T#5S);

(* Seal-in logic with stop priority *)
IF stop_pb THEN
  pump_run := FALSE;
ELSIF start_delay.Q THEN
  pump_run := TRUE;
END_IF;

END_FUNCTION_BLOCK
