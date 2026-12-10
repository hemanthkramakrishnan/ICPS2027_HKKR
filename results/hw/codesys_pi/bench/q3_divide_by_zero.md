# Raspberry Pi 3 B+ (CODESYS Control for Raspberry Pi MC SL) divide-by-zero bench (Nov 2, 2026)

Run in the CODESYS IDE (P_Bench online, values written with Ctrl+F7); screenshots in this folder.

- Q3a, REAL 10.0 / 0.0 (`q3a_real_div0_pbench.png`): q3a_result = Infinity, q3a_after = TRUE. The PLC kept running.
- Q3b, integer DINT 10 / 0 (`q3b_int_div0_pbench.png`, `q3b_int_div0_status.png`): execution stopped at
  `q3b_result := ten / zero` (line 16, highlighted), q3b_after stayed FALSE; status bar STOP, "Program loaded - EXCEPTION".

Same behaviour as the AutomationDirect P2CDS-622. TwinCAT 3 on the PC stopped on both (0xC000008E REAL, 0xC0000094 integer).
