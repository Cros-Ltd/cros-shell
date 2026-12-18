#!/usr/bin/env python3
"""Resolve as flags de sistema p/ o clang bundled no NixOS.

O clang pré-compilado do Chromium não enxerga o glibc do nix (não há
/usr/include); este helper soma NIX_CFLAGS_COMPILE/NIX_LDFLAGS (buildInputs)
com os dirs do próprio `cc` do nix-shell (`-print-search-dirs` e a lista de
includes do `-E -v`), achando crt1.o + loader p/ -B/--dynamic-linker.

Saída: atribuições shell (eval) CROS_NIX_CFLAGS / CROS_NIX_LDFLAGS / CROS_NIX_CRT_DIR.
"""
import glob
import os
import shlex
import subprocess
import sys


def run(args):
    p = subprocess.run(args, capture_output=True, text=True)
    if p.returncode != 0:
        sys.exit("falhou: %s\n%s" % (" ".join(args), p.stderr[-2000:]))
    return p.stdout + p.stderr


def main():
    cflags = os.environ.get("NIX_CFLAGS_COMPILE", "")
    ldflags = os.environ.get("NIX_LDFLAGS", "")
    if not cflags or not ldflags:
        sys.exit("NIX_CFLAGS_COMPILE/NIX_LDFLAGS vazios; rode dentro do nix-shell")

    libdirs = []
    for line in run(["cc", "-print-search-dirs"]).splitlines():
        if line.startswith("libraries:"):
            libdirs = [d[1:] if d.startswith("=") else d
                       for d in line.split(":", 1)[1].split(":")]
    for d in libdirs:
        if d and os.path.isdir(d):
            ldflags += " -L" + d

    def gcc_internal(d):
        # Headers internos do gcc (stdarg.h/stddef.h/limits.h): o clang usa os
        # seus (resource dir); os do gcc-16 quebram o clang bundled
        # (__builtin_c23_va_start desconhecido).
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
        sys.exit("crt1.o/ld-linux não achados nos search dirs do cc")
    loader = sorted(glob.glob(os.path.join(crt_dir, "ld-linux*.so.2")))[0]
    ldflags += " -B%s -Wl,--dynamic-linker=%s -fuse-ld=lld" % (crt_dir, loader)

    # RUNPATH p/ os .so do nix: host tools (ex.: root_store_tool→libnspr)
    # e o chrome final precisam achar as libs fora do LD_LIBRARY_PATH.
    # ($ORIGIN p/ os .so do component build o GN já põe.)
    seen = set()
    for tok in ldflags.split():
        if tok.startswith("-L"):
            d = tok[2:]
            if d not in seen and os.path.isdir(d):
                seen.add(d)
                ldflags += " -Wl,-rpath,%s" % d

    # CRTs do gcc (crtbeginS.o/crtendS.o): o clang não detecta o install do
    # gcc através do wrapper do nix, então o dir real entra explícito.
    crtbegin = run(["cc", "-print-file-name=crtbeginS.o"]).strip().splitlines()[-1]
    gcc_crt_dir = os.path.dirname(crtbegin)
    if not os.path.isfile(crtbegin):
        sys.exit("crtbeginS.o não achado via cc -print-file-name")
    ldflags += " -B%s -L%s" % (gcc_crt_dir, gcc_crt_dir)

    print("CROS_NIX_CFLAGS=%s" % shlex.quote(cflags))
    print("CROS_NIX_LDFLAGS=%s" % shlex.quote(ldflags))
    print("CROS_NIX_CRT_DIR=%s" % shlex.quote(crt_dir))


main()
