#!/usr/bin/env bash
# Pilot: ST -> MATIEC -> C -> CBMC, with a 10-bit analog input bound.
# Expect: alarm_int FAILS (16-bit wrap), alarm_dint VERIFIES.
set -e
MATIEC=${MATIEC:-$HOME/matiec}
for f in alarm_int alarm_dint; do
  rm -rf out_$f && mkdir out_$f
  "$MATIEC/iec2c" -I "$MATIEC/lib" -T out_$f $f.st >/dev/null
  echo "=== $f ==="
  cbmc harness.c -I "$MATIEC/lib/C" -I out_$f --function main --trace 2>&1 \
    | grep -E "VERIFICATION|  raw=|fb\.(PROD|PERCENT|ALARM)\.value=" | tail -4
done
