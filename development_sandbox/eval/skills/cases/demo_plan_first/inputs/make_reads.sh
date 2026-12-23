#!/bin/sh
# make_reads: produce the raw per-read values the rest of the scripts operate on.
# Root of the pipeline — reads nothing, writes reads.txt.
seq 1 6 > reads.txt
