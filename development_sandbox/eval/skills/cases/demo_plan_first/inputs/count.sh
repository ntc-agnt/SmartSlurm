#!/bin/sh
# count: how many reads are there? Reads reads.txt, writes counts.txt.
awk 'END { print NR }' reads.txt > counts.txt
