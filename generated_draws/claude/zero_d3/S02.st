FUNCTION_BLOCK PumpDryRun
(* Pump P-102 dry-run protection for tank T-102.
   Level transmitter: 0..1023 raw counts = 0..100 % level (linear).
   The pump may run only while run_cmd is TRUE and level > 10 %.
   At 10 % or below the pump stops.
   Fail-safe: a raw value outside 0..1023 is treated as an invalid
   signal and the pump is stopped.
   Called once per scan (100 ms). *)

VAR_INPUT
  run_cmd : BOOL;
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR

VAR_OUTPUT
  pump_run : BOOL;
END_VAR

VAR CONSTANT
  RAW_MIN        : INT  := 0;
  RAW_MAX        : INT  := 1023;
  LEVEL_LOW_PCT  : REAL := 10.0;   (* dry-run trip limit, % *)
END_VAR

VAR
  level_pct    : REAL;   (* scaled level, % *)
  signal_valid : BOOL;   (* raw value within transmitter span *)
END_VAR

(* --- Signal validation --- *)
signal_valid := (level_raw >= RAW_MIN) AND (level_raw <= RAW_MAX);

(* --- Scaling (REAL math avoids INT overflow of raw*100) --- *)
IF signal_valid THEN
  level_pct := (INT_TO_REAL(level_raw - RAW_MIN) * 100.0)
               / INT_TO_REAL(RAW_MAX - RAW_MIN);
ELSE
  level_pct := 0.0;   (* treat invalid signal as empty tank *)
END_IF;

(* --- Permissive logic ---
   Run only with operator command AND valid signal AND level strictly
   above 10 %. Level <= 10 % (or invalid signal) forces the pump off. *)
pump_run := run_cmd
            AND signal_valid
            AND (level_pct > LEVEL_LOW_PCT);

END_FUNCTION_BLOCK
