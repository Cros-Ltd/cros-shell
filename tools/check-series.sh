#!/usr/bin/env bash
# Resets <srcdir> to the baseline (tag cros-baseline) and applies patches/SERIES
# (or SERIES.musl) in order with `git apply --3way`, prints "OK|FAIL <name>"
# per patch, writes the failures to <srcdir>/../series-<flavor>.log, and exits != 0
# if any patch fails. Without --keep-going it stops at the first FAIL.
# Each OK becomes a temporary commit ("series: <name>") so that a FAIL with
# --keep-going resets to the last OK without contaminating the next ones. The
# baseline tag never changes. Usage: check-series.sh [--keep-going] <glibc|musl> <srcdir>
set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PATCHES_DIR="$(cd "${SCRIPT_DIR}/../patches" && pwd)"
BASE_TAG="cros-baseline"

keep=0
positionals=()
for arg in "$@"; do
  case "$arg" in
    --keep-going) keep=1 ;;
    -h|--help) echo "usage: $0 [--keep-going] <glibc|musl> <srcdir>" >&2; exit 2 ;;
    --*) echo "unknown option: ${arg}" >&2; exit 2 ;;
    *) positionals+=("$arg") ;;
  esac
done
[ "${#positionals[@]}" -eq 2 ] || { echo "usage: $0 [--keep-going] <glibc|musl> <srcdir>" >&2; exit 2; }
flavor="${positionals[0]}"
srcdir="${positionals[1]}"

case "$flavor" in
  glibc) series="${PATCHES_DIR}/SERIES" ;;
  musl) series="${PATCHES_DIR}/SERIES.musl" ;;
  *) echo "flavor must be glibc|musl" >&2; exit 2 ;;
esac
[ -f "$series" ] || { echo "missing ${series}" >&2; exit 2; }
[ -d "${srcdir}/.git" ] || { echo "${srcdir} is not a git repo (run fetch-src.sh)" >&2; exit 2; }
git -C "$srcdir" rev-parse --verify --quiet "$BASE_TAG" >/dev/null \
  || { echo "tag ${BASE_TAG} missing in ${srcdir}" >&2; exit 2; }

log="$(dirname "$srcdir")/series-${flavor}.log"
echo "# series-${flavor}: $(date -u +%FT%TZ) srcdir=${srcdir} series=${series}" > "$log"

git -C "$srcdir" reset --hard -q "$BASE_TAG"
git -C "$srcdir" clean -fdq

ok=0
fail=0
while IFS= read -r line || [ -n "$line" ]; do
  case "$line" in ''|'#'*) continue ;; esac
  patch="${PATCHES_DIR}/${line}"
  if [ ! -f "$patch" ]; then
    echo "FAIL ${line}"
    { echo "FAIL ${line}"; echo "  file missing: ${patch}"; echo; } >> "$log"
    fail=$((fail + 1))
    [ "$keep" -eq 1 ] || break
    continue
  fi
  if err="$(git -C "$srcdir" apply --3way "$patch" 2>&1)"; then
    echo "OK ${line}"
    ok=$((ok + 1))
    git -C "$srcdir" add -A
    git -C "$srcdir" -c user.name="cros-series" -c user.email="cros-series@local" \
      commit -qm "series: ${line}" --allow-empty
  else
    echo "FAIL ${line}"
    { echo "FAIL ${line}"; echo "$err" | sed 's/^/  /'; echo; } >> "$log"
    fail=$((fail + 1))
    git -C "$srcdir" reset --hard -q HEAD
    git -C "$srcdir" clean -fdq
    [ "$keep" -eq 1 ] || break
  fi
done < "$series"

echo "# ok=${ok} fail=${fail}" | tee -a "$log"
[ "$fail" -eq 0 ]
