# Runtime-opt: hardware-feedback-guided branch vs branchless selection (x86-64)

Experiment kit: does choosing branchy vs branchless code based on runtime data beat fixed compiler choices (gcc/clang -O2)?

## Run on Google Cloud Shell
```
git clone <your-repo-url> runtime-opt && cd runtime-opt
chmod +x *.sh screening/build.sh final/*.sh final/scripts/*.sh
./setup_cloudshell.sh
./run_all.sh 1            # adaptive/crossover experiment (~3 min). 1 = CPU core to pin to
cd final && ./run_final.sh 1 && cd ..   # head-to-head: gcc -O2 vs our rewrite
zip -r results.zip results logs final/results final/logs
```
Download `results.zip` via the Cloud Shell menu (⋮ → Download), then share it.

## Caveats
- Cloud Shell is a shared VM. Timings are noisier, and hardware perf counters (`logs/pmu_probe.txt`) are almost certainly unavailable. Wall-clock results are still valid; for the counter-based controller you need native Linux on bare metal.
- Never edit results by hand. Report all runs. Checksums must match across variants.

## Layout
- `screening/`: six kernels, each in branch and branchless form, plus the crossover sweep and adaptive-controller harness
- `final/`: minimal method (asm-level jcc+add → lea+cmov rewriter, Capstone validation, differential test) vs gcc/clang
- `scripts/`: analysis and PMU probe
- `AGENT_PROMPT_FINAL.md`: prompt for a coding agent to run everything under pre-registered GO/NO-GO rules
- `README_LOCAL.md`: running on a local machine
