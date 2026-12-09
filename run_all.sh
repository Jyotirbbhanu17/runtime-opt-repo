#!/usr/bin/env bash
# One-command experiment: environment check, build, screening, crossover sweep, adaptive test, analysis.
# Needs Linux (or WSL2/Ubuntu): gcc, clang, python3, taskset. ~3 minutes. Output: results/ and logs/
# usage: ./run_all.sh [CPU_CORE]   (default core 1; use a core other than 0 on a quiet machine)
set -euo pipefail
cd "$(dirname "$0")"
CORE="${1:-1}"
mkdir -p build/screen results/screening results/sweep logs
for t in gcc clang python3 taskset objdump; do command -v $t >/dev/null || { echo "MISSING tool: $t (Ubuntu: sudo apt install -y build-essential clang binutils util-linux python3)"; exit 1; }; done
echo "== 1. environment (saved to logs/env.txt)"
{ date -u; uname -a; lscpu | grep -E "Model name|Hypervisor|Thread|Core|Socket|MHz|Flags" | cut -c1-120
  echo "governor: $(cat /sys/devices/system/cpu/cpu$CORE/cpufreq/scaling_governor 2>&1)"
  echo "load: $(uptime)"; gcc --version | head -1; clang --version | head -1; } | tee logs/env.txt
echo "== 2. perf-counter probe (hardware counters needed for the future counter-based controller)"
gcc -O2 -o build/pmu_probe scripts/pmu_probe.c && ./build/pmu_probe | tee logs/pmu_probe.txt || true
echo "== 3. build"
( cd screening && ./build.sh ) > logs/build.log 2>&1 && echo built || { cat logs/build.log; exit 1; }
gcc -O2 -o build/screen/sweep screening/sweep.c build/screen/fb.o build/screen/gd.o build/screen/cl.o -Iscreening
echo "== 4. screening (2 runs)"
for i in 1 2; do taskset -c "$CORE" ./build/screen/screen 11 > results/screening/raw_run$i.csv 2> logs/screening_run$i.err; done
echo "== 5. crossover sweep"
taskset -c "$CORE" ./build/screen/sweep sweep 7 > results/sweep/sweep_raw.csv 2> logs/sweep.err
echo "== 6. adaptive shifting-workload test (2 runs)"
for i in 1 2; do taskset -c "$CORE" ./build/screen/sweep adaptive 9 > results/sweep/adaptive_raw_run$i.csv 2> logs/adaptive_run$i.err; done
echo "== 7. analysis"
python3 -I scripts/analyze_screening.py | tee results/screening/screening_table.txt
python3 -I scripts/analyze_sweep.py | tee results/sweep/sweep_analysis.txt
echo; echo "DONE. Send back: results/ and logs/ (zip them)."
