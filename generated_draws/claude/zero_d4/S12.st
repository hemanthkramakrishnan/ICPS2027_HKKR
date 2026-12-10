FUNCTION_BLOCK ConveyorInterlock
(*
  Conveyor C-112 run interlock.
  The conveyor runs only while ALL permissives are satisfied:
    - run command is on
    - guard door is closed
    - emergency stop is NOT active
    - downstream accumulation is NOT full
  Loss of any permissive stops the conveyor in the same scan.
  There is no latching, so the conveyor restarts only while run_cmd is TRUE
  and all permissives are healthy.

  NOTE: This is a functional/operational interlock only. The E-stop and the
  guard door must also be implemented in a certified safety circuit
  (safety relay / safety PLC) per the applicable standard (e.g. ISO 13849-1,
  IEC 62061). This logic must not be relied upon as the sole safety function.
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

(* Pure combinational permissive chain, evaluated every scan (100 ms).
   The output is assigned every scan, so it never retains a stale TRUE. *)
conv_run := run_cmd
            AND guard_closed
            AND NOT estop_active
            AND NOT downstream_full;

END_FUNCTION_BLOCK
