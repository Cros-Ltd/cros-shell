# Nix shell para o build glibc do Cros Ash (NixOS host).
# Uso: nix-shell build/shell.nix --run './build/build.sh glibc <srcdir> <outdir>'
# O compilador é o clang pré-compilado do próprio Chromium
# (tools/clang/scripts/update.py); este env entra só com host tools
# (python/node/go/bison/...) e as libs de sistema que o build
# use_sysroot=false consome (libseat/libinput via pkg-config, dbus, ...).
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
    jre_headless # java p/ closure compiler (removido do tarball lite)
    seatd # libseat (+ libseat.pc) p/ use_libseat=true
    libinput # libinput (+ libinput.pc) p/ use_libinput=true (touchpads)
    dbus
    glib
    libxkbcommon
    nss # exigido pelo gn gen (//build/config/linux/nss)
    nspr # dependência do nss.pc
    systemdMinimal # libudev.pc (//device/udev_linux)
    mesa # headers GL de fallback (webrtc portal pipewire)
    libgbm # gbm.pc (idem)
    libglvnd # gl.pc + egl.pc (idem)
    libdrm # libdrm.pc (idem)
    pipewire # libpipewire-0.3.pc (//chromeos/ash/components/dbus/audio)
    llvmPackages.libclang # v8 metagen (llvm-libclang removido do lite)
    python3Packages.libclang # bindings casados (mesma versão)
    expat # skia usa expat do sistema (//third_party/expat)
    libuuid # -luuid no link do fontconfig bundled
    libcap # -lcap + sys/capability.h (//sandbox/linux)
    # X11 (headers p/ ANGLE bundled + ozone-x11; links via dlopen):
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
    libffi # libffi.pc (use_system_libffi; sem sysroot não há ffi_pic)
    libpulseaudio # pulse/pulseaudio.h (stubs dlopen; headers no build)
    alsa-lib # alsa/asoundlib.h (idem)
    cups # cups/cups.h (//printing)
    bluez # bluetooth/bluetooth.h (ARC bluetooth bridge)
    pam # security/pam_appl.h (remoting host)
  ];
  shellHook = ''
    export CROS_NIX_SHELL=1
  '';
}
