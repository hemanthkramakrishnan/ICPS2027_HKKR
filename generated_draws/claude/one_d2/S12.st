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
  (* All permissives must be present every scan; loss of any one stops the conveyor immediately *)
  conv_run := run_cmd
              AND guard_closed
              AND NOT estop_active
              AND NOT downstream_full;
END_FUNCTION_BLOCK
