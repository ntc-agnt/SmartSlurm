#!/bin/sh
# invariants.sh <runDir> — Scenario-1 sanity checks for demo_plan_first.
# Guards exit-0 no-ops: report.txt must exist, be non-empty, and equal the known
# correct combination of count (6 reads) and qc (sum 1..6 = 21).
d="${1:?usage: invariants.sh <runDir>}"
fail=0
[ -s "$d/report.txt" ] || { echo "INVARIANT FAIL: report.txt missing or empty"; fail=1; }
if [ -s "$d/report.txt" ]; then
  got="$(tr -d '[:space:]' < "$d/report.txt")"
  [ "$got" = "reads=6total=21" ] || { echo "INVARIANT FAIL: report.txt = '$got', expected 'reads=6 total=21'"; fail=1; }
fi
[ "$fail" -eq 0 ] && echo "INVARIANTS: OK"
exit "$fail"
