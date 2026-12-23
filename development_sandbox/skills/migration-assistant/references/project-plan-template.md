# Project plan template (Scenario 1 — loose scripts)

This is the **workflow spec** — build it before writing any rAP script, and get the
user's sign-off on it (checkpoint 1). Keep it short; it exists to pin the DAG and the
per-step contract.

**How to build it (workflow-spec-first):**
1. **Read every script** the user handed you; for each, note what it **reads** and
   **writes** (inputs/outputs) and the tool/env it needs.
2. **Derive the edges from the file hand-offs** — a step depends on whichever earlier
   step produced the files it consumes. Steps that read the same input and write
   disjoint outputs run in parallel. Do **not** order by filename or by the order the
   scripts were given.
3. **Fill the table below** from that analysis, pick the fan-out axis, and list the
   acceptance checks.
4. **Present it to the user for sign-off** before converting; fix on their feedback.
   Faithfully capture what the scripts do — raise only an obvious, high-confidence
   structural error as a question, never a method preference.

## Pipeline: <name>

**Goal:** <one line — what the pipeline produces from what>

**Samples / fan-out axis:** <how work is partitioned — e.g. one row per sample in
`manifest.txt>`; or "single run, no fan-out">. The fan-out list must be knowable at
submit time (from a manifest/dir listing), not from an upstream job's output.

**Environment:** <conda env.yml / container image / module list so the real tools
resolve in the sandbox>

## Steps

For each step:

| # | name | inputs | outputs | depends on (via which file) | resources (mem/time/cores) | tool(s) |
|---|------|--------|---------|-----------------------------|----------------------------|---------|
| 1 | …    | …      | …       | (none)                      | …                          | …       |
| 2 | …    | …      | …       | step 1 (reads `out1.bam`)   | …                          | …       |

> The **depends-on** is the file hand-off, not a guess: step 2 depends on step 1
> because it reads a file step 1 writes. If you can't name the file, the edge is
> probably wrong.

## Acceptance checks (sanity, not just exit-0)

- Which output files must exist and be non-empty?
- Expected formats / simple invariants (row counts, headers, value ranges)?
- Any golden/reference output to diff against? (optional — turns Scenario 1 into a
  Scenario-2-style comparison)

## Test inputs

- Real inputs to downsample, or synthetic tiny inputs to generate (per step's
  declared input format).
