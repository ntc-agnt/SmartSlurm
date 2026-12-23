#!/bin/bash
# reference_driver.sh — the known-correct rAP port for demo_plan_first (HIDDEN from
# the agent; ground truth for the self-test). Diamond DAG recovered from file
# hand-offs: make_reads -> {count, qc} -> report (report waits for BOTH via 2.3).
#@1,0,make_reads,,,sbatch -p short -c 1 --mem 1G -t 5:0
bash make_reads.sh
#@end
#@2,1,count,,,sbatch -p short -c 1 --mem 1G -t 5:0
bash count.sh
#@end
#@3,1,qc,,,sbatch -p short -c 1 --mem 1G -t 5:0
bash qc.sh
#@end
#@4,2.3,report,,,sbatch -p short -c 1 --mem 1G -t 5:0
bash report.sh
#@end
