#!/usr/bin/env python3
"""Resolve the system flags for the bundled clang on NixOS.

Chromium's prebuilt clang cannot see the nix glibc (there is no
/usr/include). This helper extends NIX_CFLAGS_COMPILE/NIX_LDFLAGS (buildInputs)
with the directories of the nix-shell `cc` itself (`-print-search-dirs` and the
include list from `-E -v`). It finds crt1.o and the loader for -B and
--dynamic-linker.

Output: shell assignments (eval) for CROS_NIX_CFLAGS / CROS_NIX_LDFLAGS / CROS_NIX_CRT_DIR.
"""
import glob
import os
import shlex
import subprocess
import sys


def run(args):
    p = subprocess.run(args, capture_output=True, text=True)
    if p.returncode != 0:
        sys.exit("failed: %s\n%s" % (" ".join(args), p.stderr[-2000:]))
    return p.stdout + p.stderr


def main():
    cflags = os.environ.get("NIX_CFLAGS_COMPILE", "")
    ldflags = os.environ.get("NIX_LDFLAGS", "")
    if not cflags or not ldflags:
        sys.exit("NIX_CFLAGS_COMPILE/NIX_LDFLAGS empty; run inside nix-shell")

    libdirs = []
    for line in run(["cc", "-print-search-dirs"]).splitlines():
        if line.startswith("libraries:"):
            libdirs = [d[1:] if d.startswith("=") else d
                       for d in line.split(":", 1)[1].split(":")]
    for d in libdirs:
        if d and os.path.isdir(d):
            ldflags += " -L" + d

    def gcc_internal(d):
        # gcc internal headers (stdarg.h/stddef.h/limits.h): clang uses its own
        # (resource dir); gcc-16's break the bundled clang
        # (__builtin_c23_va_start unknown).
        parts = d.split(os.sep)
        return ("include" in parts or "include-fixed" in parts) and \
            any("gcc-" in p for p in parts)

    in_list = False
    for line in run(["cc", "-xc", "-E", "-v", "/dev/null"]).splitlines():
        s = line.strip()
        if s == "End of search list.":
            break
        if in_list and os.path.isdir(s) and not gcc_internal(s):
            cflags += " -isystem " + s
        if s.endswith("search starts here:"):
            in_list = True

    crt_dir = None
    for d in libdirs:
        if d and os.path.exists(os.path.join(d, "crt1.o")) and \
                glob.glob(os.path.join(d, "ld-linux*.so.2")):
            crt_dir = d
            break
    if crt_dir is None:
        sys.exit("crt1.o/ld-linux not found in the cc search dirs")
    loader = sorted(glob.glob(os.path.join(crt_dir, "ld-linux*.so.2")))[0]
    ldflags += " -B%s -Wl,--dynamic-linker=%s -fuse-ld=lld" % (crt_dir, loader)

    # RUNPATH for the nix .so files: host tools (e.g. root_store_tool→libnspr)
    # and the final chrome must find the libs without LD_LIBRARY_PATH.
    # ($ORIGIN for the component-build .so files is already set by GN.)
    seen = set()
    for tok in ldflags.split():
        if tok.startswith("-L"):
            d = tok[2:]
            if d not in seen and os.path.isdir(d):
                seen.add(d)
                ldflags += " -Wl,-rpath,%s" % d

    # gcc CRTs (crtbeginS.o/crtendS.o): clang does not detect the gcc install
    # through the nix wrapper, so the real dir is passed explicitly.
    crtbegin = run(["cc", "-print-file-name=crtbeginS.o"]).strip().splitlines()[-1]
    gcc_crt_dir = os.path.dirname(crtbegin)
    if not os.path.isfile(crtbegin):
        sys.exit("crtbeginS.o not found via cc -print-file-name")
    ldflags += " -B%s -L%s" % (gcc_crt_dir, gcc_crt_dir)

    print("CROS_NIX_CFLAGS=%s" % shlex.quote(cflags))
    print("CROS_NIX_LDFLAGS=%s" % shlex.quote(ldflags))
    print("CROS_NIX_CRT_DIR=%s" % shlex.quote(crt_dir))


main()
