#!/usr/bin/env bash
# Reseta <srcdir> ao baseline (tag cros-baseline), aplica patches/SERIES
# (ou SERIES.musl) em ordem com `git apply --3way`, imprime "OK|FAIL <nome>"
# por patch, grava as falhas em <srcdir>/../series-<flavor>.log e sai != 0
# se algum falhar. Sem --keep-going, para no primeiro FAIL.
# Cada OK vira um commit temporário ("series: <nome>") para que um FAIL com
# --keep-going resete ao último OK sem contaminar os próximos; a tag do
# baseline nunca muda. Uso: check-series.sh [--keep-going] <glibc|musl> <srcdir>
set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PATCHES_DIR="$(cd "${SCRIPT_DIR}/../patches" && pwd)"
BASE_TAG="cros-baseline"

keep=0
positionals=()
for arg in "$@"; do
  case "$arg" in
    --keep-going) keep=1 ;;
    -h|--help) echo "uso: $0 [--keep-going] <glibc|musl> <srcdir>" >&2; exit 2 ;;
    --*) echo "opção desconhecida: ${arg}" >&2; exit 2 ;;
    *) positionals+=("$arg") ;;
  esac
done
[ "${#positionals[@]}" -eq 2 ] || { echo "uso: $0 [--keep-going] <glibc|musl> <srcdir>" >&2; exit 2; }
flavor="${positionals[0]}"
srcdir="${positionals[1]}"

case "$flavor" in
  glibc) series="${PATCHES_DIR}/SERIES" ;;
  musl) series="${PATCHES_DIR}/SERIES.musl" ;;
  *) echo "flavor deve ser glibc|musl" >&2; exit 2 ;;
esac
[ -f "$series" ] || { echo "falta ${series}" >&2; exit 2; }
[ -d "${srcdir}/.git" ] || { echo "${srcdir} não é repo git (rode fetch-src.sh)" >&2; exit 2; }
git -C "$srcdir" rev-parse --verify --quiet "$BASE_TAG" >/dev/null \
  || { echo "tag ${BASE_TAG} ausente em ${srcdir}" >&2; exit 2; }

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
    { echo "FAIL ${line}"; echo "  arquivo ausente: ${patch}"; echo; } >> "$log"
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
