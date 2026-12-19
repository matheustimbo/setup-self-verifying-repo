#!/usr/bin/env bash
# EXAMPLE, written 2026-12 for one Linux machine with systemd and a CPU temperature sensor in hwmon.
# Check it against the machine and current tooling before reuse. It is one way to build the resource guard
# described in references/machines.md, not the way.
# Usage: resource-guard-linux-systemd.sh <CPUQuota, e.g. 400%> command...
# Linux with systemd. Caps the command's CPU, waits for the CPU to cool before starting, freezes the group
# while it is hot and stops the group when the command ends.
# THERMAL_HOT and THERMAL_COOL are millidegrees. THERMAL_WAIT is the limit in seconds to start or to stay frozen.
set -euo pipefail
quota=$1
shift
hot=${THERMAL_HOT:-93000}
cool=${THERMAL_COOL:-85000}
limit=${THERMAL_WAIT:-900}
interval=${THERMAL_INTERVAL:-3}
log=${EVIDENCE:-${TMPDIR:-/tmp}}/thermal.log
sensor=
for name in /sys/class/hwmon/hwmon*/name; do
  if [[ -z ${THERMAL_SENSOR_COMMAND:-} && ( $(cat "$name") == coretemp || $(cat "$name") == k10temp ) ]]; then
    sensor=${name%name}temp1_input
  fi
done
temperature() {
  if [[ -n ${THERMAL_SENSOR_COMMAND:-} ]]; then "$THERMAL_SENSOR_COMMAND"; else cat "${sensor:?No CPU temperature sensor found}"; fi
}
note() { echo "$(date +%FT%T) $*" >> "$log" || true; }
elapsed() { awk -v n="$1" -v i="$interval" 'BEGIN { exit !(n * i >= '"$limit"') }'; }

ticks=0
while (( $(temperature) > cool )); do
  if elapsed "$ticks"; then
    echo "CPU at $(( $(temperature) / 1000 )) °C after ${limit}s. Not started." >&2
    exit 75
  fi
  sleep "$interval"
  ticks=$(( ticks + 1 ))
done

unit="self-verify-$$-$RANDOM.scope"
watch() {
  local frozen=0 ticks=0 t
  while sleep "$interval"; do
    t=$(temperature) || continue
    if (( !frozen && t >= hot )); then
      systemctl --user freeze "$unit" && frozen=1 && ticks=0
      note "FREEZE $t $*"
    elif (( frozen && t <= cool )); then
      systemctl --user thaw "$unit" && frozen=0
      note "THAW $t $*"
    elif (( frozen )); then
      ticks=$(( ticks + 1 ))
      if elapsed "$ticks"; then
        note "TIMEOUT $t $*"
        systemctl --user kill "$unit" || true
        systemctl --user thaw "$unit" || true
        return
      fi
    fi
  done
}
watcher=
# Build daemons outlive the command. Without stopping the scope they would stay capped and freezable.
cleanup() {
  if [[ -n $watcher ]]; then kill "$watcher" 2> /dev/null || true; fi
  systemctl --user thaw "$unit" 2> /dev/null || true
  systemctl --user stop "$unit" 2> /dev/null || true
}
trap cleanup EXIT
trap 'exit 130' INT TERM
watch "$@" &
watcher=$!
status=0
systemd-run --user --scope --quiet --unit="$unit" -p CPUQuota="$quota" nice -n 10 "$@" || status=$?
exit "$status"
