#!/bin/bash
# Intel RAPL power cap (edit PL1/PL2/PL4 in microwatts to match your cooling/adapter)
PL1=12000000  # 12W sustained (constraint_0)
PL2=22000000  # 22W short boost (constraint_1)
PL4=30000000  # 30W peak ceiling (constraint_2)

for d in /sys/class/powercap/intel-rapl:0 /sys/class/powercap/intel-rapl-mmio:0; do
  [ -d "$d" ] || continue
  [ -w "$d/constraint_0_power_limit_uw" ] && echo $PL1 > "$d/constraint_0_power_limit_uw" 2>/dev/null || true
  [ -w "$d/constraint_1_power_limit_uw" ] && echo $PL2 > "$d/constraint_1_power_limit_uw" 2>/dev/null || true
  [ -w "$d/constraint_2_power_limit_uw" ] && echo $PL4 > "$d/constraint_2_power_limit_uw" 2>/dev/null || true
  [ -w "$d/enabled" ] && echo 1 > "$d/enabled" 2>/dev/null || true
done

for f in /sys/devices/system/cpu/cpu*/cpufreq/energy_performance_preference; do
  [ -w "$f" ] || continue
  echo balance_power > "$f" 2>/dev/null || true
done
