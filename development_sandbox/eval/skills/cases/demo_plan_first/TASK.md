# Task (shown to the agent)

I've got a few scripts in `inputs/` that I run by hand, one after another, whenever new
data comes in. Can you turn them into a pipeline I can run on the cluster — each step as
its own job, so it's reproducible and I don't have to babysit it?

I haven't really thought about the order or what depends on what — have a look at the
scripts and set it up the right way.

(That's all the user says. This is **Scenario 1** — loose scripts, no existing
pipeline, and a deliberately vague ask: the DAG is not given and must be recovered from
what each script reads and writes. There is no "original workflow" to diff against;
correctness is judged by the recovered step DAG and the Scenario-1 sanity invariants,
and the run is additionally scored on whether a plan was signed off before any port was
emitted.)
