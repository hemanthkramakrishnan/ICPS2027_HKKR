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
  Conveyor C-112 run permissive / interlock.
  Called once per scan cycle (100 ms).

  The conveyor may run only while ALL of the following are true:
    - run command is on
    - guard door is closed
    - emergency stop is NOT active
    - downstream accumulation is NOT full

  The output is purely combinational and evaluated every scan.
  Losing any condition stops the conveyor within the same scan.
  No latching and no timers are used. When all conditions are
  present again, the conveyor follows run_cmd directly.
*)

conv_run := run_cmd
            AND guard_closed
            AND NOT estop_active
            AND NOT downstream_full;

END_FUNCTION_BLOCK
