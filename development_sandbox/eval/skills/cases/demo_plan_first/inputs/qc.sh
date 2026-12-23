#!/bin/sh
# qc: a quick quality number over the reads (here, their sum). Reads reads.txt,
# writes qc.txt. Independent of count.sh — both read reads.txt, write disjoint files.
awk '{ s += $1 } END { print s }' reads.txt > qc.txt
