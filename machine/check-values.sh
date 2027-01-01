#!/usr/bin/env bash
# Read-only check: can this machine provide every value the result schema requires?
# Run as root: sudo bash check-values.sh
set -u
export LC_ALL=C
failed=0

pass() { printf 'OK      %-14s %s\n' "$1" "$2"; }
fail() { printf 'MISSING %-14s %s\n' "$1" "$2"; failed=1; }

read_int() { # prints the file content if it is a readable non-negative integer
  local value
  value=$(cat -- "$1" 2>/dev/null) || return 1
  [[ $value =~ ^[0-9]+$ ]] && printf '%s' "$value"
}

[[ $EUID -eq 0 ]] || echo "Note: not running as root; energy and cache misses will likely fail."

virt=$(systemd-detect-virt 2>/dev/null)
[[ $virt == none ]] && pass "bare metal" "no virtualization detected" || fail "bare metal" "${virt:-unknown}"

found=0
for zone in /sys/class/powercap/intel-rapl:*; do
  name=$(cat -- "$zone/name" 2>/dev/null) || continue
  if read_int "$zone/energy_uj" >/dev/null && range=$(read_int "$zone/max_energy_range_uj"); then
    pass "energy" "$name (range ${range} uJ)"
    [[ $name == package-0 ]] && found=1
  else
    fail "energy" "$name is not readable"
  fi
done
[[ $found -eq 1 ]] || fail "energy" "no readable package-0 domain"

temp=
for hwmon in /sys/class/hwmon/hwmon*; do
  case $(cat -- "$hwmon/name" 2>/dev/null) in
    k10temp | coretemp) temp=$(read_int "$hwmon/temp1_input") && break ;;
  esac
done
[[ -n $temp ]] && pass "temperature" "${temp} m°C" || fail "temperature" "no k10temp or coretemp sensor"

freq=$(read_int /sys/devices/system/cpu/cpu0/cpufreq/scaling_cur_freq)
[[ -n $freq ]] && pass "frequency" "${freq} kHz" || fail "frequency" "cpufreq not readable"

if command -v perf >/dev/null 2>&1; then
  misses=$(perf stat -x, -e cache-misses -- true 2>&1 | awk -F, '$3 ~ /^cache-misses/ {print $1}')
  [[ $misses =~ ^[0-9]+$ ]] && pass "cache misses" "hardware counter works" || fail "cache misses" "perf counter not available"
else
  fail "cache misses" "perf is not installed (needed for this check)"
fi

cgroup=/sys/fs/cgroup$(awk -F: '$1 == "0" {print $3}' /proc/self/cgroup)
for file in cpu.stat memory.current memory.peak; do
  [[ -r $cgroup/$file ]] && pass "cgroup v2" "$file" || fail "cgroup v2" "$file not available"
done

microcode=$(awk '$1 == "microcode" {print $3; exit}' /proc/cpuinfo)
[[ -n $microcode ]] && pass "microcode" "$microcode" || fail "microcode" "not reported"
pass "cpu model" "$(awk -F': ' '/^model name/ {print $2; exit}' /proc/cpuinfo)"
pass "kernel" "$(uname -r)"

if [[ -e /sys/devices/system/cpu/cpufreq/boost ]]; then
  echo "Info: boost switch found (current value: $(cat /sys/devices/system/cpu/cpufreq/boost))"
else
  echo "Info: no global boost switch found"
fi
echo "Info: cpufreq driver: $(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_driver 2>/dev/null || echo unknown)"

[[ $failed -eq 0 ]] && echo "RESULT: all required values are available." || echo "RESULT: at least one required value is missing."
exit "$failed"
