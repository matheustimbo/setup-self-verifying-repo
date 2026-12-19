#!/usr/bin/env bash
# Skeleton for the lab's verify entry point. Copy into the codebase, replace the marked parts, and port it if the
# codebase's shell differs. It assumes nothing about the product.
# Runs from the repository root. Writes one new evidence folder per run.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
base="${ARTIFACT_ROOT:-${TMPDIR:-/tmp}/self-verify-$(date +%Y%m%d)}"
mkdir -p "$base"
export EVIDENCE
EVIDENCE=$(mktemp -d "$base/verify-XXXXXX")
export BUILD_ROOT="$EVIDENCE/build"
echo "Report at $EVIDENCE/report.md"

# REPLACE: every repository the lab spans, relative to the root.
repos=(.)
# REPLACE: steps that measure time. They never run under the resource guard.
measured=" latency "

# STEP_GUARD, when set, is a command prefix that runs a step under a resource guard, for example one that caps
# and pauses the step on a busy machine. See references/machines.md.
failed=0
guarded() {
  if [[ -n ${STEP_GUARD:-} && $measured != *" $1 "* ]]; then
    # shellcheck disable=SC2086
    $STEP_GUARD "${@:2}"
  else
    "${@:2}"
  fi
}
step() {
  local label=$1
  shift
  if (( failed )); then
    echo "SKIP $label" | tee -a "$EVIDENCE/steps.txt"
    return
  fi
  echo "Running $label"
  if guarded "$label" "$@" > "$EVIDENCE/$label.log" 2>&1; then
    echo "PASS $label" | tee -a "$EVIDENCE/steps.txt"
  else
    echo "FAIL $label" | tee -a "$EVIDENCE/steps.txt"
    tail -15 "$EVIDENCE/$label.log"
    failed=1
  fi
}

echo 'FAIL' > "$EVIDENCE/verdict.txt"
bash "$here/revisions.sh" "${repos[@]}" > "$EVIDENCE/revisions.txt"

# REPLACE: the lab's steps, cheapest first. A step is a label and a command. One step per layer and per surface.
# Reset before anything talks to a running service, and again before the end-to-end flow so it starts from known
# state. For example:
#   step dependencies <install with the lock file enforced>
#   step reset        <recreate the lab's state>
#   step contract     <tests at each boundary>
#   step latency      <write raw samples to $EVIDENCE>
#   step clean        <reset again>
#   step flow-<surface>  <drive that surface, save its artifact, check the system's final state>
step placeholder true

# REPLACE: report writes $EVIDENCE/report.md. Audit prints JSON and exits non-zero on any failed gate.
report() { echo "# Lab run" > "$EVIDENCE/report.md"; }
audit() { echo '{"status":"pass","results":[]}'; }

report || failed=1
audit > "$EVIDENCE/quality.json" || failed=1
if (( failed == 0 )); then
  echo 'PASS' > "$EVIDENCE/verdict.txt"
fi
printf '\nOverall: %s\n' "$(cat "$EVIDENCE/verdict.txt")" >> "$EVIDENCE/report.md"
cat "$EVIDENCE/quality.json"
exit "$failed"
