(* S12 - Conveyor interlock
   Human reference program (RO4). Written by HK from the narrative and interface only,
   the same information the AI models received. Do not edit the interface.

   Narrative:
   Conveyor C-112 may run only when the run command is on, the guard door is closed, the emergency
   stop is not active, and the downstream accumulation sensor does not indicate full. If any
   condition is lost, the conveyor stops immediately.

   Called once per scan cycle (100 ms).
   Written on: 2026-11-03    Time taken: 2 min
*)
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

conv_run := run_cmd 
            AND guard_closed 
            AND NOT estop_active 
            AND NOT downstream_full;

END_FUNCTION_BLOCK
