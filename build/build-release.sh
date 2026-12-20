#!/usr/bin/env bash
# build-release.sh <srcdir> <outdir> [--gen-only] — portable glibc release.
# Single chrome binary (is_component_build=false) against the bullseye sysroot
# of Chromium (glibc 2.31, loader /lib64/ld-linux-x86-64.so.2), no custom toolchain,
# no /nix paths. Used by packaging (Tasks 7–9).
#
# Distrobox-aware: run on the HOST; the script re-executes itself inside the
# container ${CROS_RELEASE_CONTAINER:-cros-build} (ubuntu:24.04). Everything below
# [1/7] runs INSIDE the container. Re-running is idempotent (passes -k 0).
# Does not apply patches: the Task 3 series must already be applied on cros-baseline
# (accepts "series:" or the equivalent "cros-fix:" at the top of src).
set -euo pipefail

usage() { echo "usage: $0 <srcdir> <outdir> [--gen-only]" >&2; exit 2; }
[ "$#" -ge 2 ] && [ "$#" -le 3 ] || usage
srcdir="$1"; outdir="$2"; gen_only=0
[ "${3:-}" = "--gen-only" ] && gen_only=1
[ "${3:-}" != "" ] && [ "${3:-}" != "--gen-only" ] && usage

SCRIPT_ABS="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/build-release.sh"
SCRIPT_DIR="$(dirname "$SCRIPT_ABS")"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

if [ "${CROS_RELEASE_INNER:-}" != "1" ]; then
  container="${CROS_RELEASE_CONTAINER:-cros-build}"
  # Retry: `distrobox list` can fail while podman's storage is locked, when
  # another container runs in parallel. No -q on grep: with pipefail, -q
  # closes the pipe before the slow `list` finishes → SIGPIPE → false "missing".
  for _try in 1 2 3 4; do
    distrobox list 2>/dev/null | grep "[[:space:]]${container}[[:space:]]" >/dev/null && break
    [ "$_try" = 4 ] && {
      echo "container '${container}' missing; create it with (shim required on this host):" >&2
      echo "  DBX_CONTAINER_MANAGER=\"\$HOME/.local/bin/podman-distrobox-shim\" \\" >&2
      echo "    distrobox create -n ${container} -i docker.io/library/ubuntu:24.04 -Y" >&2
      exit 2
    }
    sleep 5
  done
  echo "==> re-executing inside distrobox ${container}"
  exec distrobox enter "$container" -- \
    env CROS_RELEASE_INNER=1 "CROS_RELEASE_JOBS=${CROS_RELEASE_JOBS:-16}" \
    "$SCRIPT_ABS" "$@"
fi

JOBS="${CROS_RELEASE_JOBS:-16}"
[ -d "${srcdir}/.git" ] || { echo "${srcdir} is not a git repo (run tools/fetch-src.sh)" >&2; exit 2; }
case "$outdir" in /*) ;; *) outdir="$(pwd)/${outdir}" ;; esac
[ -e "$outdir" ] && [ ! -d "$outdir" ] && { echo "${outdir} exists and is not a directory" >&2; exit 2; }
SERIES="${REPO_ROOT}/patches/SERIES"

echo "==> [0/7] minimal container bootstrap (git, file)"
sudo -n true 2>/dev/null || { echo "no passwordless sudo in the container" >&2; exit 2; }
need=""
command -v git >/dev/null || need="$need git"
command -v file >/dev/null || need="$need file"
if [ -n "$need" ]; then
  sudo apt-get update && sudo apt-get install -y $need
fi

echo "==> [1/7] checking the applied series in ${srcdir}"
git -C "$srcdir" rev-parse --verify --quiet cros-baseline >/dev/null \
  || { echo "tag cros-baseline missing in ${srcdir} (run tools/fetch-src.sh)" >&2; exit 1; }
mapfile -t subjects < <(git -C "$srcdir" log --format=%s --reverse cros-baseline..HEAD)
# Presence only (no order): the cros-fix commits are grouped at the top, outside the
# SERIES order, so the ordered pointer in build.sh does not work here. Content
# equivalence with a fresh apply of the SERIES was checked in t4-build.
n=0
while IFS= read -r line || [ -n "$line" ]; do
  case "$line" in ''|'#'*) continue ;; esac
  n=$((n + 1)); found=0
  key="${line%%-*}"; key="${key%.patch}" # ex.: cros/0016
  for s in "${subjects[@]}"; do
    if [ "$s" = "series: ${line}" ] || \
       { [[ "$s" == cros-fix:* ]] && [[ "$s" == *"$key"* ]]; }; then
      found=1; break
    fi
  done
  if [ "$found" -ne 1 ]; then
    echo "patch NOT applied: ${line} (run tools/check-series.sh glibc ${srcdir})" >&2
    exit 1
  fi
done < "$SERIES"
echo "    release series applied (${n} patches)."

echo "==> [2/7] Chromium build deps (apt, in the container)"
"${srcdir}/build/install-build-deps.sh" \
  --no-prompt --no-chromeos-fonts --no-arm --no-nacl

echo "==> [3/7] Chromium toolchain (prebuilt clang+rust)"
python3 "${srcdir}/tools/clang/scripts/update.py"
python3 "${srcdir}/tools/rust/update_rust.py"
# third_party/llvm-libclang: prebuilt package (libclang.so + python bindings
# for the v8 metagen) removed from the lite tarball; restored from the official GCS
# (bucket, object and sha copied from the DEPS of the 160.0.8177.0 pin).
if [ ! -f "${srcdir}/third_party/llvm-libclang/bindings/python/clang/cindex.py" ]; then
  echo "    llvm-libclang from GCS ..."
  _lc_obj="Linux_x64/rust-libclang-96a18bf5ffa2b24f9cf3d1c731a9eb121c1acad9-5-llvmorg-24-init-17044-gc3223914.tar.xz"
  _lc_sha="bdfa70274badca548d73b95f353ebc6451c96c6ada1e561c6da880f857f21bb6"
  _lc_tmp="$(mktemp -d)"; trap 'rm -rf "$_lc_tmp"' EXIT
  curl -sfL --max-time 300 -o "${_lc_tmp}/libclang.tar.xz" \
    "https://commondatastorage.googleapis.com/chromium-browser-clang/${_lc_obj}"
  echo "${_lc_sha}  ${_lc_tmp}/libclang.tar.xz" | sha256sum -c - || exit 1
  mkdir -p "${srcdir}/third_party/llvm-libclang"
  tar -xJf "${_lc_tmp}/libclang.tar.xz" -C "${srcdir}/third_party/llvm-libclang"
  rm -rf "$_lc_tmp"; trap - EXIT
  [ -f "${srcdir}/third_party/llvm-libclang/bindings/python/clang/cindex.py" ] \
    || { echo "llvm-libclang mismatch after download" >&2; exit 1; }
fi
echo "    llvm-libclang OK."
if [ ! -f "${srcdir}/build/util/LASTCHANGE_commit_position.h" ]; then
  python3 - "$srcdir" <<'PYEOF'
import os, sys
srcdir = sys.argv[1]
vals = {}
with open(os.path.join(srcdir, "build/util/LASTCHANGE")) as f:
    for line in f:
        line = line.strip()
        if "=" in line:
            k, v = line.split("=", 1)
            vals[k] = v
rev, _, pos = vals["LASTCHANGE"].partition("-")
ref, _, num = pos.partition("@")
num = num[2:-1] if num.startswith("{#") else ""
hdr = """/* Generated by lastchange.py, do not edit.*/

#ifndef BUILD_UTIL_LASTCHANGE_COMMIT_POSITION_H_
#define BUILD_UTIL_LASTCHANGE_COMMIT_POSITION_H_

#define CHROMIUM_COMMIT_POSITION_IS_MAIN %s
#define CHROMIUM_COMMIT_POSITION_NUMBER "%s"

#endif  // BUILD_UTIL_LASTCHANGE_COMMIT_POSITION_H_
""" % ("1" if ref == "refs/heads/main" else "0", num)
with open(os.path.join(srcdir, "build/util/LASTCHANGE_commit_position.h"),
           "w") as f:
    f.write(hdr)
print("    LASTCHANGE_commit_position.h: IS_MAIN=%s NUMBER=%s"
      % ("1" if ref == "refs/heads/main" else "0", num))
PYEOF
fi

echo "==> [4/7] files removed from the lite tarball (rest of the pin)"
python3 - "$srcdir" "${REPO_ROOT}/build/lite-restore.sha256" \
  "$(tr -d '[:space:]' < "${REPO_ROOT}/pins/chromium.version")" <<'PYEOF'
import hashlib, os, sys, urllib.request
srcdir, manifest, tag = sys.argv[1], sys.argv[2], sys.argv[3]
entries = []
with open(manifest) as f:
    for line in f:
        line = line.strip()
        if line and not line.startswith("#"):
            sha, rel, src = line.split(None, 2)
            entries.append((sha, rel, src))
def ok(sha, rel):
    p = os.path.join(srcdir, rel)
    if not os.path.isfile(p) or os.path.islink(p):
        return False
    h = hashlib.sha256()
    with open(p, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest() == sha
missing = [(sha, rel, src) for sha, rel, src in entries if not ok(sha, rel)]
if not missing:
    print("    lite-restore intact (%d files)." % len(entries))
else:
    print("    downloading %d files ..." % len(missing))
    for sha, rel, src in missing:
        print("      %s" % rel)
        if src == "chromium":
            url = ("https://raw.githubusercontent.com/chromium/chromium/%s/%s"
                   % (tag, rel))
        else:
            url = src
        p = os.path.join(srcdir, rel)
        os.makedirs(os.path.dirname(p), exist_ok=True)
        req = urllib.request.Request(url, headers={"User-Agent": "cros-build"})
        with urllib.request.urlopen(req, timeout=180) as r, open(p, "wb") as f:
            f.write(r.read())
        if not ok(sha, rel):
            sys.exit("sha mismatch after download: %s" % rel)
    print("    lite-restore complete (%d files)." % len(entries))
PYEOF
# node: the exact version the tree requires (already downloaded by the dev build; idempotent).
_node_ver="$(grep -o 'NODE_VERSION="[^"]*"' "${srcdir}/third_party/node/update_node_binaries" | cut -d'"' -f2)"
_node_bin="${srcdir}/third_party/node/linux/node-linux-x64/bin/node"
if [ "$("$_node_bin" --version 2>/dev/null)" != "$_node_ver" ]; then
  echo "    node ${_node_ver} from nodejs.org ..."
  _node_tmp="$(mktemp -d)"; trap 'rm -rf "$_node_tmp"' EXIT
  curl -sfL --max-time 120 -o "${_node_tmp}/SHASUMS256.txt" \
    "https://nodejs.org/dist/${_node_ver}/SHASUMS256.txt"
  _node_tgz="node-${_node_ver}-linux-x64.tar.gz"
  curl -sfL --max-time 300 -o "${_node_tmp}/${_node_tgz}" \
    "https://nodejs.org/dist/${_node_ver}/${_node_tgz}"
  (cd "$_node_tmp" && sha256sum -c <(grep "$_node_tgz" SHASUMS256.txt)) || exit 1
  mkdir -p "$(dirname "$_node_bin")"; rm -f "$_node_bin"
  tar -xzf "${_node_tmp}/${_node_tgz}" --strip-components=2 -C "$(dirname "$_node_bin")" \
    "node-${_node_ver}-linux-x64/bin/node"
  rm -rf "$_node_tmp"; trap - EXIT
  [ "$("$_node_bin" --version)" = "$_node_ver" ] || { echo "node mismatch after download" >&2; exit 1; }
fi
echo "    node: $($_node_bin --version)"
if [ ! -f "${srcdir}/third_party/js_code_coverage/node_modules/argparse/argparse.js" ]; then
  command -v npm >/dev/null || sudo apt-get install -y npm
  echo "    npm install in third_party/js_code_coverage ..."
  (cd "${srcdir}/third_party/js_code_coverage" && npm install --no-bin-links --no-fund --ignore-scripts --omit=dev)
fi
# Host tools python3/go/java: the dev build already linked the nix ones into
# third_party/{cpython3,dawn/tools/golang,jdk}; /nix is mounted in the container
# and these are build tools only (nothing from them links into the final binary).
# Do not touch.

echo "==> [5/7] sysroot bullseye amd64 + libseat + libinput"
python3 "${srcdir}/build/linux/sysroot_scripts/install-sysroot.py" --arch=amd64
SYSROOT_DIR="${srcdir}/build/linux/debian_bullseye_amd64-sysroot"
[ -d "$SYSROOT_DIR" ] || { echo "sysroot missing after install-sysroot.py" >&2; exit 1; }
if [ ! -f "${SYSROOT_DIR}/usr/include/libseat.h" ]; then
  echo "    injecting the Ubuntu libseat into the sysroot ..."
  seat_tmp="$(mktemp -d)"; trap 'rm -rf "$seat_tmp"' EXIT
  (cd "$seat_tmp" && apt-get download libseat1 libseat-dev) || exit 1
  for deb in "$seat_tmp"/libseat*.deb; do dpkg-deb -x "$deb" "$SYSROOT_DIR"; done
  rm -rf "$seat_tmp"; trap - EXIT
fi
[ -f "${SYSROOT_DIR}/usr/include/libseat.h" ] || { echo "libseat.h is still missing" >&2; exit 1; }
# Convention for this sysroot: .pc files centralized in usr/lib/pkgconfig (where
# pkg-config.py looks with system_libdir=lib).
cp "${SYSROOT_DIR}/usr/lib/x86_64-linux-gnu/pkgconfig/libseat.pc" \
   "${SYSROOT_DIR}/usr/lib/pkgconfig/libseat.pc"
ls "${SYSROOT_DIR}"/usr/lib/x86_64-linux-gnu/libseat.so* \
   "${SYSROOT_DIR}"/usr/lib/pkgconfig/libseat.pc
# libinput (use_libinput=true): the bullseye sysroot already ships libinput.h,
# libinput.so.10 and a centralized libinput.pc. This only enforces the convention
# above in a sysroot rebuilt from scratch (idempotent copy, like libseat).
if [ ! -f "${SYSROOT_DIR}/usr/lib/pkgconfig/libinput.pc" ] && \
   [ -f "${SYSROOT_DIR}/usr/lib/x86_64-linux-gnu/pkgconfig/libinput.pc" ]; then
  cp "${SYSROOT_DIR}/usr/lib/x86_64-linux-gnu/pkgconfig/libinput.pc" \
     "${SYSROOT_DIR}/usr/lib/pkgconfig/libinput.pc"
fi
[ -f "${SYSROOT_DIR}/usr/include/libinput.h" ] \
  || { echo "libinput.h missing from the sysroot" >&2; exit 1; }
[ -f "${SYSROOT_DIR}/usr/lib/pkgconfig/libinput.pc" ] \
  || { echo "libinput.pc missing from the sysroot" >&2; exit 1; }
ls "${SYSROOT_DIR}"/usr/lib/x86_64-linux-gnu/libinput.so* \
   "${SYSROOT_DIR}"/usr/lib/pkgconfig/libinput.pc
if [ ! -f "${SYSROOT_DIR}/usr/lib/x86_64-linux-gnu/libffi_pic.a" ]; then
  echo "    WARNING: libffi_pic.a missing from the sysroot (the link will tell)."
fi
echo "    sysroot libc: $(ls "${SYSROOT_DIR}"/usr/lib/x86_64-linux-gnu/libc.so* 2>/dev/null | head -1)"

echo "==> [6/7] args.gn"
mkdir -p "$outdir"
cp "${REPO_ROOT}/build/args.release.gn" "${outdir}/args.gn"
echo "$srcdir" > "${outdir}/cros-src.txt"
cat "${outdir}/args.gn"

echo "==> preflight: hello-world with bundled clang + sysroot"
CLANG_BIN="${srcdir}/third_party/llvm-build/Release+Asserts/bin/clang"
probe="$(mktemp -d "${outdir}/probe.XXXXXX")"
trap 'rm -rf "$probe"' EXIT
printf '#include <stdio.h>\nint main(void){puts("probe-ok");return 0;}\n' > "${probe}/hello.c"
"$CLANG_BIN" -fuse-ld=lld --sysroot="$SYSROOT_DIR" "${probe}/hello.c" -o "${probe}/hello"
readelf -l "${probe}/hello" | grep -i "interpreter" || true
[ "$("${probe}/hello")" = "probe-ok" ] || { echo "preflight FAILED" >&2; exit 1; }
echo "    preflight OK."
trap - EXIT
rm -rf "$probe"

echo "==> [7/7] gn gen"
GN_BIN="${srcdir}/buildtools/linux64/gn"
NINJA_BIN="${srcdir}/third_party/ninja/ninja"
[ -x "$GN_BIN" ] || GN_BIN="gn"
[ -x "$NINJA_BIN" ] || NINJA_BIN="ninja"
(cd "$srcdir" && "$GN_BIN" gen "$outdir")
if [ "$gen_only" -eq 1 ]; then
  echo "gen-only: ${outdir}/args.gn ready."
  exit 0
fi

echo "==> ninja -k 0 -j${JOBS} chrome (+sandbox, crashpad, mojo_proxy)"
ninja_log="$(dirname "$outdir")/ninja-release-$(date +%Y%m%d-%H%M%S).log"
start=$(date +%s)
set +e
"$NINJA_BIN" -k 0 -j"$JOBS" -C "$outdir" \
  chrome chrome_sandbox chrome_crashpad_handler \
  chromeos/ash/components/mojo_proxy/service:mojo_proxy 2>&1 | tee "$ninja_log"
rc=${PIPESTATUS[0]}
set -e
end=$(date +%s)
echo "ninja wall time: $((end - start))s ($(( (end - start) / 60 ))min) log: ${ninja_log}"
fails="$(grep -c "^FAILED: " "$ninja_log" || true)"
echo "FAILED edges: ${fails}"
[ "$rc" -eq 0 ] && echo "build release OK: ${outdir}/chrome"
exit "$rc"
