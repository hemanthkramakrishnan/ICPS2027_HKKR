(* S11 - Resume filling after sensor fault
   Human reference program (RO4). Written by HK from the narrative and interface only,
   the same information the AI models received. Do not edit the interface.

   Narrative:
   Filling of tank T-111 is requested by fill_req. While sensor_fault is on, the fill valve must
   be closed. After sensor_fault clears, filling must not resume automatically: the operator must
   press resume_pb. If fill_req is turned off at any time, any pending resume is cancelled.

   Called once per scan cycle (100 ms).
   Written on: 2026-11-03    Time taken: 10 min
*)
FUNCTION_BLOCK FillResume
VAR_INPUT
  fill_req : BOOL;
  sensor_fault : BOOL;
  resume_pb : BOOL;
END_VAR
VAR_OUTPUT
  fill_valve : BOOL;
END_VAR
VAR
  fault_latched : BOOL; 
  resume_trig   : R_TRIG; 
END_VAR

resume_trig(CLK := resume_pb);

IF NOT fill_req THEN
  fill_valve    := FALSE;
  fault_latched := FALSE;
ELSIF sensor_fault THEN
  fill_valve    := FALSE;
  fault_latched := TRUE;
ELSE
  IF NOT fault_latched THEN
    fill_valve := TRUE;
  ELSIF resume_trig.Q THEN
    fault_latched := FALSE;
    fill_valve    := TRUE;
  END_IF;
END_IF;

END_FUNCTION_BLOCK
