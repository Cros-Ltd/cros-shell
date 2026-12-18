#!/usr/bin/env bash
# install-tree.sh <outdir> <destdir> [srcdir] — instala a árvore Cros Ash:
# $destdir/usr/lib/cros-shell/{chrome,*.pak,locales/,...} +
# $destdir/usr/share/licenses/cros-shell/{LICENSE,NOTICE,chromium-credits.html}.
# Entrada de todo empacotamento (Tasks 7–9). srcdir: 3º arg ou
# <outdir>/cros-src.txt (gravado pelo build.sh).
set -euo pipefail

[ "$#" -ge 2 ] || { echo "uso: $0 <outdir> <destdir> [srcdir]" >&2; exit 2; }
outdir="$1"; destdir="$2"; srcdir="${3:-}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

[ -d "$outdir" ] || { echo "outdir ausente: ${outdir}" >&2; exit 2; }
[ -x "${outdir}/chrome" ] || { echo "falta ${outdir}/chrome (rode build.sh)" >&2; exit 2; }
if [ -z "$srcdir" ]; then
  [ -f "${outdir}/cros-src.txt" ] || { echo "srcdir desconhecido (3º arg ou cros-src.txt)" >&2; exit 2; }
  srcdir="$(cat "${outdir}/cros-src.txt")"
fi
[ -f "${srcdir}/chrome/VERSION" ] || { echo "srcdir inválido: ${srcdir}" >&2; exit 2; }

libdir="${destdir}/usr/lib/cros-shell"
licdir="${destdir}/usr/share/licenses/cros-shell"
mkdir -p "$libdir" "$licdir"

GN_BIN="${srcdir}/buildtools/linux64/gn"
[ -x "$GN_BIN" ] || GN_BIN="gn"

echo "==> runtime_deps de //chrome:chrome"
runtime_deps="$(mktemp)"
trap 'rm -f "$runtime_deps"' EXIT
if (cd "$srcdir" && "$GN_BIN" desc "$outdir" //chrome:chrome runtime_deps >"$runtime_deps" 2>/dev/null); then
  echo "    gn desc OK ($(wc -l < "$runtime_deps") entradas)."
else
  echo "    gn desc falhou; usando lista estática."
  cat >"$runtime_deps" <<'EOF'
./chrome
./chrome_crashpad_handler
./chrome_sandbox
./mojo_proxy
chrome_100_percent.pak
chrome_200_percent.pak
icudtl.dat
keyboard_resources.pak
headless_command_resources.pak
resources.pak
snapshot_blob.bin
libEGL.so
libGLESv2.so
libvk_swiftshader.so
libvulkan.so.1
vk_swiftshader_icd.json
IwaKeyDistribution
MEIPreload
angledata
dbus
locales
mojo_service_manager
resources
EOF
fi

copy_dep() {
  local rel="${1#./}" src dest
  [ -z "$rel" ] && return 0
  case "$rel" in *.TOC|*.rsp|*.runtime_deps) return 0 ;; esac
  src="${outdir}/${rel}"; dest="${libdir}/${rel}"
  [ -e "$src" ] || { echo "    aviso: ausente: ${rel}" >&2; return 0; }
  if [ -d "$src" ]; then
    mkdir -p "$dest"; cp -a "${src}/." "${dest}/"
  else
    mkdir -p "$(dirname "$dest")"
    install -Dm644 "$src" "$dest"
    [ -x "$src" ] && chmod 755 "$dest"
    return 0 # [ -x ] && ... falha p/ nao-executaveis; sem isto o set -e aborta o loop
  fi
}
while IFS= read -r dep || [ -n "$dep" ]; do copy_dep "$dep"; done < <(sort -u "$runtime_deps")
for bin in chrome_sandbox chrome_crashpad_handler mojo_proxy; do
  [ -e "${libdir}/${bin}" ] || copy_dep "$bin"
done

# Árvores generated de acessibilidade (ChromeVox/Select-to-Speak): o
# runtime_deps lista manifests mas nem todo payload (copia direta).
for resdir in accessibility chromeos/accessibility; do
  if [ -d "${outdir}/resources/${resdir}" ]; then
    mkdir -p "${libdir}/resources/${resdir}"
    cp -a "${outdir}/resources/${resdir}/." "${libdir}/resources/${resdir}/"
  fi
done

chmod -R u+rwX,go+rX "$libdir"
if [ -e "${libdir}/chrome_sandbox" ]; then
  chmod 4755 "${libdir}/chrome_sandbox" # setuid; dono root fica p/ o empacotamento
fi

echo "==> licenças"
install -Dm644 "${REPO_ROOT}/LICENSE" "${licdir}/LICENSE"
install -Dm644 "${REPO_ROOT}/NOTICE" "${licdir}/NOTICE"
python3 "${srcdir}/tools/licenses/licenses.py" credits \
  --target-os chromeos --gn-out-dir "$outdir" --gn-target //chrome:chrome \
  "${licdir}/chromium-credits.html"
ls -la "$libdir/chrome" "${licdir}"
echo "install-tree OK: ${destdir}"
