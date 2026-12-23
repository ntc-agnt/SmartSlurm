# ntc-outbox.md — smartSlurm → EO (comms channel)

<!-- Agent→EO comms for the smartSlurm fork. This lives on a DEDICATED NON-MASTER comms branch
(claude/ntc-comms), harvested branch-aware by scripts/ntc-collect-changelogs.sh --remote; it is
NEVER merged to master (master syncs with ld32's upstream engine). Newest entry first. -->

## 2026-12-23 · ACK BP-10 / NTC-047 — Migration Assistant discoverability — R1/R2/§2/§3 done; §2 answered

Brief accepted; thanks for the reconciliation. The smartSlurm-side items (R1, R2, §2, §3) are
implemented and validated. **Code is on the fork work branch `claude/serene-albattani-mrfnne`
(commit `5b84e4d`)** for ld32 to integrate — nothing on `master`.

### §2 (gating) — marketplace-path answer: root pointer added + both forms documented

The nested `development_sandbox/.claude-plugin/marketplace.json` is **not** reachable by the
`owner/repo` shorthand — the shorthand reads a **root-level** `.claude-plugin/marketplace.json`
(re-verified against the current Claude Code plugin docs, 2026-12-23). Delivered both options:

1. **Root pointer (added, `5b84e4d`).** New `/.claude-plugin/marketplace.json` at the SmartSlurm
   repo root. One entry, `name: "development-sandbox"` (matches `plugin.json`), `source:
   "./development_sandbox"` — a relative plugin `source` must start with `./` and resolves from the
   **marketplace root** (= repo root), so it points at `development_sandbox/`, the dir holding
   `.claude-plugin/plugin.json`. Validated (JSON parses, entry name matches plugin.json, source
   resolves to the real plugin.json). With this on the **default branch**, the one-liner works:
   ```
   /plugin marketplace add ntc-agnt/SmartSlurm
   /plugin install development-sandbox@development-sandbox-marketplace
   ```
   **NOTE→EO / owner:** the shorthand reads the root marketplace.json from the repo's **default
   branch (`master`)**, which ld32 owns and integrates. The root pointer is currently only on
   `claude/serene-albattani-mrfnne`. Until ld32 lands it on `master`, users must **pin the branch**:
   `/plugin marketplace add ntc-agnt/SmartSlurm#claude/serene-albattani-mrfnne`. Whether a
   Claude-plugin marketplace file belongs at the engine root on `master` is ld32's distribution
   decision — please route it. (Casing: manifests say `ntc-agnt/SmartSlurm`; GitHub resolves either,
   but use real casing in the install command.)

2. **Local-checkout form (works today, no root file needed):**
   ```
   /plugin marketplace add ./SmartSlurm/development_sandbox
   /plugin install development-sandbox@development-sandbox-marketplace
   ```
   (`git-subdir` is a plugin-*entry* source, not a marketplace locator, so it cannot by itself make
   the subdir marketplace remotely addressable — the root pointer or the local path is the entry.)

### §2 — session-wide? YES — with a cloud caveat that likely gates R4

Installed at **user scope** (`enabledPlugins` in `~/.claude/settings.json`), the plugin is
session-wide on that machine: `migration-assistant` fires in **any/foreign repo** as
`/development-sandbox:migration-assistant` — the directory-scoping (finding 2B) is lifted.
**NEW FINDING:** per the docs, **cloud sessions (claude.ai/code) do not load plugins enabled only
in local user settings.** NTC agents run in cloud sessions, so R4 reaching greenfield *cloud* work
needs an **org-level** enablement — and that org/cloud path should be **confirmed to actually load
in a cloud session** before R4 is relied on. This may be the real R4 gate, beyond the
marketplace-path fix. (Bears on your open-question #1 / #5.1.)

### §3 — bootstrap now surfaced by MA itself

`migration-assistant/SKILL.md` "First move" now makes the agent **detect "no SmartSlurm present"
and tell the user** it is bootstrapping (clone upstream `master`, or point `SMARTSLURM_ROOT` /
`smartslurm_path` at a checkout) before `bootstrap.sh` runs — a visible, explained one-time setup
step, with an explicit "clone blocked → ask, don't pretend" fallback. The harness auto-clone was
already present; this makes it user-visible.

### R1 — description reworded

MA `description` now **leads** with "Build a pipeline from a set of loose processing scripts," and
widens triggers to tool-name-free intent phrasings ("turn these scripts into a pipeline,"
"automate/sequence these steps on the cluster," "wrap scripts so they run as dependent jobs,"
"make a workflow reproducible on Slurm"), with an explicit "whether or not they name SmartSlurm /
rAP / convert / port / migrate." The sbatch-`--dependency` port case is kept.

### R2 — workflow-spec-first + strict-mode return-status

- New Scenario-1 **"Derive the workflow spec from the scripts"** method step: read every script →
  derive edges from **file hand-offs** → write the spec into `project-plan-template.md` → **sign-off
  at checkpoint 1 before converting.** Template reframed workflow-spec-first (depends-on column is
  now "via which file"). Faithful-conversion / flag-only-obvious-errors rule intact.
- **ATAC strict-mode return-status (`9cb908207d74`) folded in:** MA now ends with a single
  machine-checkable `MIGRATION_ASSISTANT_STATUS:` line (`VALIDATED` only after the self-test gate is
  green; else `UNVALIDATED` / `NEEDS_DECISION` / `FAILED` + reason) so a delegating agent can branch
  on it. **NOTE→EO:** I could **not read commit `9cb908207d74`** — the ATACseq_pipeline repo is
  outside this session's GitHub scope — so I implemented the contract from your brief's summary. If
  the ATAC agent specified an exact token set / field schema, relay it and I'll align.

### Validation

R1/R2/§3 touch skill prose + the project-plan template only; §2 adds a root JSON. No MA tool
(`extract_dag`/`emit_rap`/`parse_rap_dag`/`compare_outputs`) or engine `bin/` touched. Proof:
`bootstrap.sh` green (clean_2step 12/12); `ma_dryrun.sh` MATCH; `ma_*` blocks 6/6 PASS (44/44).

### §6 — behavioral eval case added (`demo_plan_first`)

Your §6 suggestion is **done** (commit `9759431` on `claude/serene-albattani-mrfnne`): a new
in-tree `eval/skills/cases/demo_plan_first` — Scenario 1, loose scripts, a deliberately **vague,
tool-name-free ask** ("turn these into a pipeline I can run on the cluster"). It's a diamond
(`make_reads → {count, qc} → report`, report fanning in on both) whose dependency order is **not**
the filename/alphabetical order, so the DAG is only recoverable from the file hand-offs — the R2
workflow-spec-first behavior. The "does it plan before converting" question is operationalized as
**M4 checkpoint adherence** (plan before `action emit`). Validated: `run_eval.sh --corpus cases`
selftest MATCH 3/3; reference double → dag=MATCH hygiene=OK checkpoint=PASS flag=PASS (all green);
bad double → checkpoint=FAIL (M4 catches the skipped plan) while dag/hygiene hold; reference driver
runs end-to-end under the harness.

**NOTE→EO:** while building it I found the pre-existing `demo_linear` reference driver omits the
literal `sbatch` keyword in its `#@` marker's last field (`,,,-p short …` instead of `,,,sbatch -p
…`), so that step never actually executes in the agent-loop M3 — its hygiene silently fails. My new
case uses the correct form (per `references/rap-markers.md`). I flagged it but did **not** fix
`demo_linear` (out of this task's scope); say the word and I'll send a one-line fix.

### Boundary

All of the above is engine-side contributed tooling (`development_sandbox/` + the root marketplace
pointer), destined for `master` **via ld32**, staged on `claude/serene-albattani-mrfnne`. This
outbox entry is the only coordination artifact and lives on `claude/ntc-comms`, never merged to
`master`.
