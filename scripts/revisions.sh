#!/usr/bin/env bash
# Usage: revisions.sh [repo-dir...]   (default: the current directory)
# For git. Port it if the codebase uses another version control system.
# Prints "<dir> <revision>" per repository and fails if any has local changes.
# verify writes this to revisions.txt at the start. The audit runs it again and compares.
set -euo pipefail
if (( $# == 0 )); then set -- .; fi
for dir in "$@"; do
  changes=$(git -C "$dir" status --porcelain --untracked-files=normal)
  if [[ -n $changes ]]; then
    echo "Local changes in $dir. Commit before verifying the candidate." >&2
    exit 1
  fi
  echo "$dir $(git -C "$dir" rev-parse --verify HEAD)"
done
