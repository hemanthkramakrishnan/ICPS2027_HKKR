(* S03 - Flow totalizer, batch complete
   Human reference program (RO4). Written by HK from the narrative and interface only,
   the same information the AI models received. Do not edit the interface.

   Narrative:
   A flowmeter on the fill line reports the volume added during each scan as a raw count from 0 to
   1023 units. Accumulate the total volume added since the last reset. When the total reaches
   50,000 units, turn batch_done on. The reset input clears the total and turns batch_done off.

   Called once per scan cycle (100 ms).
   Written on: 2026-11-02   Time taken: 6 min
*)
FUNCTION_BLOCK FlowTotalizer
VAR_INPUT
  flow_raw : INT;  (* raw counts 0-1023 units per scan *)
  reset : BOOL;
END_VAR
VAR_OUTPUT
  batch_done : BOOL;
END_VAR
VAR
  total : DINT := 0;
END_VAR
VAR CONSTANT
  raw_min       : INT   := 0;
  raw_max       : INT   := 1023;
  batch_target  : DINT  := 50000;
END_VAR

IF reset THEN
  total := 0;
  batch_done := FALSE;
ELSE
  total := total + INT_TO_DINT(flow_raw);

  IF total >= batch_target THEN
    batch_done := TRUE;
  END_IF;
END_IF;

END_FUNCTION_BLOCK
