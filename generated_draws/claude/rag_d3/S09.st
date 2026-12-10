FUNCTION_BLOCK PumpStartDelay
VAR_INPUT
  start_pb : BOOL;
  stop_pb : BOOL;
END_VAR
VAR_OUTPUT
  pump_run : BOOL;
END_VAR
VAR
  startDelay : TON;   (* 5 s on-delay for start push-button hold *)
END_VAR

(* The on-delay timer runs only while start_pb is held and stop_pb is not pressed.
   Releasing start_pb (or pressing stop_pb) before 5 s resets the timer,
   which cancels the pending start. *)
startDelay(IN := start_pb AND NOT stop_pb, PT := T#5S);

(* Seal-in logic with stop priority *)
IF stop_pb THEN
  pump_run := FALSE;               (* stop always wins *)
ELSIF startDelay.Q THEN
  pump_run := TRUE;                (* start after 5 s continuous hold *)
END_IF;
(* otherwise pump_run keeps its previous state (latched) *)

END_FUNCTION_BLOCK
