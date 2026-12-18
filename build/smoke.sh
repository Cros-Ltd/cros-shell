#!/usr/bin/env bash
# smoke.sh <destdir> — verificação mínima da árvore instalada:
# chrome presente, `chrome --version` com o pin, licenças presentes,
# brand-gate limpo. Exit 0 + "smoke PASS", ou 1 com o motivo.
set -u

[ "$#" -eq 1 ] || { echo "uso: $0 <destdir>" >&2; exit 2; }
destdir="$1"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
libdir="${destdir}/usr/lib/cros-shell"
licdir="${destdir}/usr/share/licenses/cros-shell"
fail=0

say() { if [ "$2" -eq 0 ]; then echo "PASS: $1"; else echo "FAIL: $1"; fail=1; fi; }
t() { local d="$1"; shift; if "$@" >/dev/null 2>&1; then say "$d" 0; else say "$d" 1; fi; }

t "chrome executável em ${libdir}" [ -x "${libdir}/chrome" ]
t "chrome_sandbox presente" [ -e "${libdir}/chrome_sandbox" ]

expected_ver="$(tr -d '[:space:]' < "${REPO_ROOT}/pins/chromium.version")"
ver_out="$("${libdir}/chrome" --version 2>&1)"; rc=$?
echo "    chrome --version -> ${ver_out} (exit ${rc})"
case "$ver_out" in *"${expected_ver}"*) say "versão contém ${expected_ver}" 0 ;; *) say "versão contém ${expected_ver}" 1 ;; esac

for lic in LICENSE NOTICE chromium-credits.html; do
  t "licença ${lic} presente e não-vazia" [ -s "${licdir}/${lic}" ]
done

gate=""
for cand in "${CROS_BRAND_GATE:-}" "${REPO_ROOT}/../cros-docs/tools/brand-gate.sh"; do
  [ -n "$cand" ] && [ -x "$cand" ] && { gate="$cand"; break; }
done
if [ -n "$gate" ]; then
  echo "    brand-gate: ${gate}"
  gate_out="$("$gate" "$destdir" 2>&1)"; say "brand-gate limpo em destdir" "$?"
  [ -n "$gate_out" ] && echo "$gate_out"
else
  echo "    brand-gate.sh não achado; grep inline de fallback."
  # Padrão montado por concatenação para o script não acusar a si mesmo.
  hits="$(grep -rnIiE 'aura'"de"'|pacm'"an"'|archlin'"ux"'|chromium'"os-ash'" "$destdir" \
    --exclude-dir=licenses 2>/dev/null | head -5)"
  [ -n "$hits" ] && echo "$hits"
  if [ -z "$hits" ]; then say "brand inline limpo em destdir" 0; else say "brand inline limpo em destdir" 1; fi
fi

file "${libdir}/chrome" 2>/dev/null || true
[ "$fail" -eq 0 ] && echo "smoke PASS: ${destdir}" || echo "smoke FAIL: ${destdir}"
exit "$fail"
