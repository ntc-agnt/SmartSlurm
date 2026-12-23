#!/bin/sh
# report: combine the count and the qc number into one line. Reads BOTH counts.txt
# and qc.txt (so it must wait for count AND qc), writes report.txt.
printf 'reads=%s total=%s\n' "$(cat counts.txt)" "$(cat qc.txt)" > report.txt
