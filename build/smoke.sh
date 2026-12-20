#!/usr/bin/env bash
# smoke.sh <destdir> — minimal check of the installed tree:
# chrome present, `chrome --version` matches the pin, licenses present,
# brand-gate clean. Exit 0 + "smoke PASS", or 1 with the reason.
set -u

[ "$#" -eq 1 ] || { echo "usage: $0 <destdir>" >&2; exit 2; }
destdir="$1"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
libdir="${destdir}/usr/lib/cros-shell"
licdir="${destdir}/usr/share/licenses/cros-shell"
fail=0

say() { if [ "$2" -eq 0 ]; then echo "PASS: $1"; else echo "FAIL: $1"; fail=1; fi; }
t() { local d="$1"; shift; if "$@" >/dev/null 2>&1; then say "$d" 0; else say "$d" 1; fi; }

t "chrome executable in ${libdir}" [ -x "${libdir}/chrome" ]
t "chrome_sandbox present" [ -e "${libdir}/chrome_sandbox" ]

expected_ver="$(tr -d '[:space:]' < "${REPO_ROOT}/pins/chromium.version")"
ver_out="$("${libdir}/chrome" --version 2>&1)"; rc=$?
echo "    chrome --version -> ${ver_out} (exit ${rc})"
case "$ver_out" in *"${expected_ver}"*) say "version contains ${expected_ver}" 0 ;; *) say "version contains ${expected_ver}" 1 ;; esac

for lic in LICENSE NOTICE chromium-credits.html; do
  t "license ${lic} present and non-empty" [ -s "${licdir}/${lic}" ]
done

gate=""
for cand in "${CROS_BRAND_GATE:-}" "${REPO_ROOT}/../cros-docs/tools/brand-gate.sh"; do
  [ -n "$cand" ] && [ -x "$cand" ] && { gate="$cand"; break; }
done
if [ -n "$gate" ]; then
  echo "    brand-gate: ${gate}"
  gate_out="$("$gate" "$destdir" 2>&1)"; say "brand-gate clean in destdir" "$?"
  [ -n "$gate_out" ] && echo "$gate_out"
else
  echo "    brand-gate.sh not found; using inline grep fallback."
  # Pattern built by concatenation so this script does not match itself.
  hits="$(grep -rnIiE 'aura'"de"'|pacm'"an"'|archlin'"ux"'|chromium'"os-ash'" "$destdir" \
    --exclude-dir=licenses 2>/dev/null | head -5)"
  [ -n "$hits" ] && echo "$hits"
  if [ -z "$hits" ]; then say "brand inline clean in destdir" 0; else say "brand inline clean in destdir" 1; fi
fi

file "${libdir}/chrome" 2>/dev/null || true
[ "$fail" -eq 0 ] && echo "smoke PASS: ${destdir}" || echo "smoke FAIL: ${destdir}"
exit "$fail"
