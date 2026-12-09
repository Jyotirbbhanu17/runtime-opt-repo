# Runtime-opt kit: run the experiment on your own machine

## What this tests
Whether choosing between branchy and branchless code **based on the data actually seen at runtime** reduces runtime. It runs 6 kernels (bsearch, partition, filter, wordcount, dtree, utf8) built several ways, and answers two questions:
1. Where is the crossover (the unpredictability level at which branchless beats branchy)?
2. On a workload whose data changes over time, does a runtime controller that picks per phase beat the fixed compiler choices, after paying for its own trial overhead?

## Requirements
Linux, or WSL2/Ubuntu on Windows. Install with:

    sudo apt update && sudo apt install -y build-essential clang binutils util-linux python3

## Run (about 3 minutes)

    cd runtime-opt-kit
    chmod +x run_all.sh screening/build.sh
    ./run_all.sh 1        # the number is the CPU core to pin to; pick one that is not busy

Close browsers and other heavy programs first. On a laptop, plug in the charger and set the power mode to "Performance".

Output goes to `results/` and `logs/`. Zip them and send them back.

## What to look at
- `results/sweep/sweep_analysis.txt`: per kernel, the crossover table and the end-to-end shifting-workload table.
- Checksums must be identical across all variants. If the script reports a mismatch, the result is invalid.
- `logs/pmu_probe.txt`: shows whether hardware performance counters work on your machine.
  - If HW events are listed as available, the next step (a controller driven by the branch-miss counter, no timing trials) can be built and tested on your machine.
  - On WSL2 and most VMs, they are not available. The wall-clock results are still valid.

## Honest reading rules
- A gain counts only if it shows up in both adaptive runs and beats `gcc_default` AND `clang_default`.
- Report the overhead of the controller, not just the best case.
- Do not pick favorable runs. Report all of them.

---

## Prompt to paste into a coding agent (Antigravity, Claude Code, Cursor, Copilot agent, etc.)

> You are helping me run a performance experiment. The folder `runtime-opt-kit` is already in my workspace.
>
> Rules:
> - Do NOT modify any source file in `screening/` or `scripts/`. Only run them.
> - Do NOT invent, estimate, or "clean up" numbers. Every number you report must come from a file in `results/` or `logs/`.
> - If a step fails, show me the exact error and stop. Do not work around it by changing the experiment.
>
> Steps:
> 1. Check the OS. Need Linux or WSL2. If missing, install gcc, clang, binutils, util-linux, python3.
> 2. Pick a CPU core with low load (`mpstat -P ALL 1 3` or `top`), then run `./run_all.sh <core>`.
> 3. When done, print `logs/env.txt` and `logs/pmu_probe.txt` and tell me whether hardware perf counters are available.
> 4. Print `results/sweep/sweep_analysis.txt`.
> 5. Write a short summary with: (a) the crossover point per kernel, (b) for the shifting workload, the adaptive_slice and adaptive_full speedups vs gcc_default and clang_default for both runs, with the overhead vs oracle, (c) any checksum mismatch, (d) anything that looks noisy or suspicious.
> 6. Do not conclude "it works" unless both runs agree. If they disagree, say so.
> 7. Zip `results/` and `logs/` as `results_<hostname>.zip`.
