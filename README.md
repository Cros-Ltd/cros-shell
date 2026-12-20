# cros-shell

Cros is a Linux desktop for any PC: the Ash shell from Chromium, ported to
run as a regular Wayland session on a real Linux distro (DRM/libseat, no
host compositor). This repo holds the pinned Chromium version, the patch
series grouped by origin lane (see CONTRIBUTING.md), and the release
build scripts.

**Status: alpha.** The pin is frozen at Chromium `160.0.8177.0` with no
automatic upstream security fixes; see the
[roadmap](https://github.com/Cros-Ltd/cros-docs/blob/main/ROADMAP.md) for
what works and what is missing.

- Install: [cros-docs install guides](https://github.com/Cros-Ltd/cros-docs/blob/main/install/minimal-system.md)
- Build and contribute: [CONTRIBUTING.md](CONTRIBUTING.md) ·
  [build process](https://github.com/Cros-Ltd/cros-docs/blob/main/build-process.md)
- Issues: [bug reports](https://github.com/Cros-Ltd/cros-shell/issues/new?template=bug_report.yml) ·
  [hardware reports](https://github.com/Cros-Ltd/cros-shell/issues/new?template=hardware_report.yml)

Based in part on AuraDE (https://github.com/Cam396/aurade) and on the
neo-lacros series by Shadichy, both BSD-3-Clause; see `NOTICE`.
