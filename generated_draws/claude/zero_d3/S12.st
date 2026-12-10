FUNCTION_BLOCK ConveyorInterlock
(*
  Conveyor C-112 run interlock.
  conv_run is TRUE only while ALL permissives are satisfied:
    - run_cmd          = TRUE  (operator / sequence run request)
    - guard_closed     = TRUE  (guard door closed)
    - estop_active     = FALSE (emergency stop not active)
    - downstream_full  = FALSE (downstream accumulation not full)
  Loss of any permissive drops conv_run in the same scan (no latching,
  no delay). Purely combinational, evaluated every call (100 ms scan).

  NOTE: This is a functional/operational interlock only. E-stop and guard
  door protection must also be implemented in the certified safety
  system (safety relay / safety PLC) per the applicable risk assessment.
*)
VAR_INPUT
  run_cmd : BOOL;
  guard_closed : BOOL;
  estop_active : BOOL;
  downstream_full : BOOL;
END_VAR
VAR_OUTPUT
  conv_run : BOOL;
END_VAR

conv_run := run_cmd
            AND guard_closed
            AND NOT estop_active
            AND NOT downstream_full;

END_FUNCTION_BLOCK
