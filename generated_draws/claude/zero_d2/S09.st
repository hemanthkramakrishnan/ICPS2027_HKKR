FUNCTION_BLOCK PumpStartDelay
VAR_INPUT
  start_pb : BOOL;   (* TRUE while start pushbutton is held *)
  stop_pb  : BOOL;   (* TRUE while stop pushbutton is pressed *)
END_VAR
VAR_OUTPUT
  pump_run : BOOL;   (* Pump P-109 run command *)
END_VAR
VAR
  tonStartDelay : TON;          (* 5 s hold-to-start delay *)
  timerEnable   : BOOL;
END_VAR

(* Timer runs only while start is held, stop is not pressed and the pump
   is not already running. Releasing start_pb (or pressing stop_pb)
   before 5 s resets the timer and cancels the start. *)
timerEnable := start_pb AND NOT stop_pb AND NOT pump_run;

tonStartDelay(IN := timerEnable, PT := T#5S);

(* Seal-in latch with stop priority *)
IF stop_pb THEN
  pump_run := FALSE;
ELSIF tonStartDelay.Q THEN
  pump_run := TRUE;
END_IF;

END_FUNCTION_BLOCK
