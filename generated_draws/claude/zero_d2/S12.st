FUNCTION_BLOCK ConveyorInterlock
(*
  Conveyor C-112 run permissive interlock.
  Called once per scan cycle (100 ms).

  conv_run is TRUE only while ALL of the following hold:
    - run_cmd         = TRUE   (operator / sequence run command present)
    - guard_closed    = TRUE   (guard door closed)
    - estop_active    = FALSE  (emergency stop not active)
    - downstream_full = FALSE  (downstream accumulation not full)

  If any condition is lost, conv_run drops to FALSE in the same scan
  (no latching, no delay, no automatic sequencing).

  NOTE: This block is an operational/process interlock only. The emergency
  stop and guard door functions must also be implemented in a rated safety
  system (safety relay / safety PLC) that removes motor power independently
  of this standard PLC logic.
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

(* Pure combinational permissive: evaluated every scan, de-energises immediately
   when any permissive is lost. Default state is FALSE (stopped). *)
conv_run := run_cmd
            AND guard_closed
            AND NOT estop_active
            AND NOT downstream_full;

END_FUNCTION_BLOCK
