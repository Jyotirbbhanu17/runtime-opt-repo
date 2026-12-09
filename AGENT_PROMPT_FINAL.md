# Final head-to-head: gcc -O2 vs our rewrite (paste the block below into Antigravity / any coding agent)

```
You are a careful systems-performance engineer. The folder `runtime-opt-kit` is in my workspace.
Goal: a fair, final head-to-head to decide GO / NO-GO for our project
"hardware-feedback-guided runtime optimization of hot machine-code regions on x86-64".

HARD RULES
- Never invent, estimate or round-up numbers. Every number you report must come from a file under results/ or logs/.
- Do not edit anything in src/, scripts/ or screening/. Only run them. If something fails, show the exact error and stop.
- Report ALL runs, not the best one. Checksums must match across all variants; if not, the result is invalid.
- Do not conclude GO unless the pre-registered criteria below are met.

STAGE 1 - the minimal method (folder final/)
1. Confirm Linux or WSL2. Install gcc, clang, binutils, util-linux, python3 (pip: capstone) if missing.
2. Pick a quiet CPU core (mpstat -P ALL 1 3). Plug in power, set Performance mode, close heavy apps.
3. cd final && ./run_final.sh <core>
   It validates the rewrite (Capstone checks), runs a 1.2M-input differential test, then 3 independent timing runs
   of: orig_branch, ours_cmov (our rewrite), gcc_O2_default, clang_O2, adaptive_trial, on 4 data distributions.
4. From results/step2/timing_3run_summary.txt report, per distribution, ours_cmov vs gcc_O2_default (speedup, min..max over 3 runs).

STAGE 2 - the adaptive idea (folder runtime-opt-kit/)
5. ./run_all.sh <core>  (about 3 minutes). Read results/sweep/sweep_analysis.txt.
   Report the crossover per kernel, and adaptive_full / adaptive_slice vs gcc_default and clang_default in both runs,
   including controller overhead vs the oracle.

STAGE 3 - hardware counters
6. Print logs/pmu_probe.txt. State whether branch-miss counters are readable (yes/no). If yes, say so clearly; that
   unlocks the counter-driven controller (the real project). If no, say native Linux (not WSL/VM) is needed.

PRE-REGISTERED DECISION RULE (apply literally)
- Minimal method is "better than gcc -O2" only if ours_cmov >= 1.10x vs gcc_O2_default on at least one distribution
  in ALL 3 runs (min of the 3 runs >= 1.10) with identical checksums.
- Adaptive idea is "worth continuing" only if adaptive_full or adaptive_slice >= 1.10x vs BOTH gcc_default and
  clang_default on at least 2 kernels in BOTH runs, overhead included.
- Otherwise say NO-GO for that part. Say which part fails and why. Do not soften it.

FINAL OUTPUT
- One table: method x distribution -> median ms, speedup vs gcc -O2, min..max over runs.
- Two lines: Minimal method: GO / NO-GO. Adaptive idea: GO / NO-GO. Each with the single number that decided it.
- Note anything noisy (MAD > 5%), thermal throttling, or checksum problems.
- Zip final/results, final/logs, results/, logs/ as results_<hostname>.zip.
```
