# Nix shell for the glibc build of Cros Ash (NixOS host).
# Usage: nix-shell build/shell.nix --run './build/build.sh glibc <srcdir> <outdir>'
# The compiler is Chromium's own prebuilt clang
# (tools/clang/scripts/update.py); this env only adds host tools
# (python/node/go/bison/...) and the system libs that the build
# consumes with use_sysroot=false (libseat/libinput via pkg-config, dbus, ...).
{ pkgs ? import <nixpkgs> { } }:
pkgs.mkShell {
  name = "cros-shell-glibc";
  buildInputs = with pkgs; [
    pkg-config
    python3
    nodejs
    go
    perl
    bison
    flex
    gperf
    curl
    git
    file
    jre_headless # java for the closure compiler (removed from the lite tarball)
    seatd # libseat (+ libseat.pc) for use_libseat=true
    libinput # libinput (+ libinput.pc) for use_libinput=true (touchpads)
    dbus
    glib
    libxkbcommon
    nss # required by gn gen (//build/config/linux/nss)
    nspr # dependency of nss.pc
    systemdMinimal # libudev.pc (//device/udev_linux)
    mesa # fallback GL headers (webrtc portal pipewire)
    libgbm # gbm.pc (same)
    libglvnd # gl.pc + egl.pc (same)
    libdrm # libdrm.pc (same)
    pipewire # libpipewire-0.3.pc (//chromeos/ash/components/dbus/audio)
    llvmPackages.libclang # v8 metagen (llvm-libclang removed from lite)
    python3Packages.libclang # matching bindings (same version)
    expat # skia uses the system expat (//third_party/expat)
    libuuid # -luuid at link time for the bundled fontconfig
    libcap # -lcap + sys/capability.h (//sandbox/linux)
    # X11 (headers for bundled ANGLE + ozone-x11; links via dlopen):
    libX11
    libxcb
    libXext
    libXfixes
    libXrandr
    libXrender
    libXcomposite
    libXdamage
    libXtst
    libXi
    libXScrnSaver
    libXcursor
    libXinerama
    pciutils # pci/pci.h (ANGLE gpu_info_util)
    libxshmfence # -lxshmfence (viz service)
    libffi # libffi.pc (use_system_libffi; without a sysroot there is no ffi_pic)
    libpulseaudio # pulse/pulseaudio.h (dlopen stubs; headers needed at build time)
    alsa-lib # alsa/asoundlib.h (same)
    cups # cups/cups.h (//printing)
    bluez # bluetooth/bluetooth.h (ARC bluetooth bridge)
    pam # security/pam_appl.h (remoting host)
  ];
  shellHook = ''
    export CROS_NIX_SHELL=1
  '';
}
