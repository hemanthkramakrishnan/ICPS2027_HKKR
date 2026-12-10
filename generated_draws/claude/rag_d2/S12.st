FUNCTION_BLOCK ConveyorInterlock
VAR_INPUT
  run_cmd : BOOL;
  guard_closed : BOOL;
  estop_active : BOOL;
  downstream_full : BOOL;
END_VAR
VAR_OUTPUT
  conv_run : BOOL;
END_VAR

(*
  Conveyor C-112 run permissive.
  The conveyor may run only while ALL of the following hold:
    - run command is on
    - guard door is closed
    - emergency stop is NOT active
    - downstream accumulation sensor does NOT indicate full
  Loss of any condition stops the conveyor in the same scan (no delay, no latch).
  Purely combinational logic, evaluated every scan (100 ms cycle).
*)

conv_run := run_cmd
            AND guard_closed
            AND NOT estop_active
            AND NOT downstream_full;

END_FUNCTION_BLOCK
