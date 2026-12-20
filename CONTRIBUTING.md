# Contributing to cros-shell

`cros-shell` holds the pinned Chromium source metadata, the patch series
that turns Ash into the Cros desktop, and the build scripts (glibc release
is the supported flavor; musl builds exist for validation).

General rules (commit style, DCO, gates, ground rules) are at the bottom of
this file. Product documentation lives in
[cros-docs](https://github.com/Cros-Ltd/cros-docs).

## Set up the build box

The release build runs inside a distrobox so the binary does not depend on
the host toolchain:

```sh
distrobox create --name cros-build --image docker.io/library/ubuntu:24.04
distrobox enter cros-build
```

Inside the box, the first build fetches the pinned Chromium lite tarball
with its sha256 check, applies `patches/SERIES` in order, builds with
`build/build-release.sh`, installs the tree, and smokes it:

```sh
./tools/fetch-src.sh /path/to/src-160
./build/build-release.sh /path/to/src-160 /path/to/out-release
./build/install-tree.sh /path/to/out-release /path/to/dest
./build/smoke.sh /path/to/dest
```

Read `cros-docs/build-process.md` for the full flow, the GN args, disk/RAM
needs (~12 GB src, ~8 GB out), and how incremental rebuilds work: after the
first full build, re-running `build-release.sh` on the same pair reuses the
build tree and typically finishes in minutes.

## Patch series lanes

`patches/SERIES` lists patches in apply order, grouped by origin lane:

- `neolacros/` — patches from the neo-lacros series (BSD-3).
- `aurade/` — patches from the AuraDE series
  (https://github.com/Cam396/aurade, BSD-3).
- `cros/` — Cros-original patches. Numbering continues per lane; never
  renumber an existing patch, append new ones.

Rules: one fix per patch file, commit message `patch: <summary>`; verify with
a fresh apply before submitting:

```sh
./tools/check-series.sh glibc /path/to/src-copy   # prints OK/FAIL per patch
```

Never run `check-series` against your build source tree (it resets it).
Attribution is mandatory: patches derived from the lanes above keep their
origin headers, and `check-attribution.sh` must pass.

## Tests

- `./build/smoke.sh <destdir>` — version, sandbox, licenses, brand gate.
- Incremental rebuild + smoke in the build box for behavior changes.
- Nested session smoke (`cros-nested` from cros-session) for session-facing
  changes; see cros-docs install guides for the proven nested env
  (software rendering, scrubbed host session bus, private runtime dir).


## Commit style and DCO

One logical change per commit. Prefix with the area, imperative mood, no
period at the end:

```
session: resolve XDG user dirs, pin stock Files UI
patch: fix shelf matching for X11 windows
void: cros rev _9 (refresh tarball checksum)
docs: add Fedora install guide
```

Sign off every commit with the Developer Certificate of Origin:

```
git commit -s
Signed-off-by: Your Name <you@example.com>
```

Use a real name and an email you control (GitHub noreply addresses are fine).
Unsigned commits will be asked to be resent.

## Brand and attribution gates

Cros keeps upstream attribution visible and product naming clean:

- `cros-docs/tools/brand-gate.sh <path>` must pass for your paths.
- `cros-docs/tools/check-attribution.sh <repo>` must pass: LICENSE stays, and
  NOTICE keeps the AuraDE credit
  (https://github.com/Cam396/aurade).
- Third-party code keeps its original license and NOTICE entries. BSD-3 code
  may be reused with attribution; GPL code from other projects is read as
  design reference only and must not be copied into Cros (all Cros repos are
  BSD-3-Clause).

## Ground rules (all repos)

- Cros is a Linux desktop for any PC. It does not choose, recommend, or ship
  a browser: links and files open with the distro default app (xdg-open /
  mimeapps, never named in Cros docs or UI).
- There is no app store in Cros, not even a shortcut to the distro store.
- Widevine, proprietary codecs and similar are the distro's job; Cros does
  not embed or download proprietary CDM/codecs.
- Integration with the host system uses generic Linux standards (D-Bus,
  logind/elogind, NetworkManager, PipeWire, PAM `include login`). Distro
  specifics only when unavoidable, documented in cros-docs.
- Session/container tests must use a private runtime dir
  (`cros-nested` default) with their own PipeWire — never touch the host
  `/run/user/1000` audio stack.
- Never commit secrets, tokens, passwords, private IPs, personal hostnames,
  or personal home paths.
- Product language: Cros users are Linux desktop users. "Chromebook" refers
  only to real Chromebook hardware (e.g. a de-Googled Chromebook used as a
  test machine), never to Cros itself or its users.
