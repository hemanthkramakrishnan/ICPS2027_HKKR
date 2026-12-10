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

(* Conveyor C-112 run permissive.
   Pure combinational interlock evaluated every scan (100 ms):
   the conveyor runs only while ALL conditions are true and stops
   on the very scan in which any condition is lost.
   No latching: when all conditions return, the run command alone
   determines whether the conveyor runs again.
   NOTE: This is a functional (process) interlock only. The emergency
   stop and guard door must also be enforced by a hardwired / safety-rated
   circuit (e.g. safety relay or safety PLC) per the applicable standards. *)

conv_run := run_cmd
            AND guard_closed
            AND (NOT estop_active)
            AND (NOT downstream_full);

END_FUNCTION_BLOCK
