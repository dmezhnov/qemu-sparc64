#!/bin/bash
# Builds qemu-system-sparc64 with the patches of patches/ on Ubuntu 24.04 (x86_64), as root.
# Usage: ./build.sh <outdir>
# Writes <outdir>/qemu-<version>-sparc64-noble.tar.zst
# (the program and its data) and the sources, <outdir>/qemu-<version>.tar.xz. The layout:
#   qemu10-sparc64/bin/qemu-system-sparc64
#   qemu10-sparc64/share/qemu/{openbios-sparc64,efi-e1000.rom,keymaps/}
# QEMU finds its data relative to the program, so the tree works in any directory.
# Derived from files/build-qemu-sparc64.sh of https://github.com/anyvm-org/openbsd-builder (MIT License).
set -euo pipefail

# renovate: datasource=github-tags depName=qemu/qemu extractVersion=^v(?<version>.+)$
QEMU_VERSION=10.2.3

here="$(cd "$(dirname "$0")" && pwd)"
mkdir -p "${1:?usage: build.sh <outdir>}"
out="$(cd "$1" && pwd)"

export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
apt-get install -y -qq build-essential ninja-build pkg-config python3-venv \
  libglib2.0-dev libpixman-1-dev libslirp-dev libfdt-dev zlib1g-dev \
  ca-certificates wget xz-utils zstd >/dev/null

work="$(mktemp -d)"
cd "$work"
wget -q "https://download.qemu.org/qemu-$QEMU_VERSION.tar.xz"
tar xf "qemu-$QEMU_VERSION.tar.xz"
cp "qemu-$QEMU_VERSION.tar.xz" "$out/"
cd "qemu-$QEMU_VERSION"
for patch in "$here"/patches/*.patch; do patch -p1 <"$patch"; done

./configure --target-list=sparc64-softmmu --prefix="$work/install" \
  --disable-docs --disable-gtk --disable-sdl --disable-opengl \
  --disable-virglrenderer --disable-spice --disable-smartcard \
  --disable-usb-redir --disable-libiscsi --disable-rbd --disable-glusterfs \
  --disable-libnfs --disable-seccomp --disable-linux-aio --disable-libusb \
  --disable-tpm --enable-slirp --enable-vnc --enable-fdt=system
make -j"$(nproc)"
make install

tree="$work/pkg/qemu10-sparc64"
mkdir -p "$tree/bin" "$tree/share/qemu"
cp "$work/install/bin/qemu-system-sparc64" "$tree/bin/"
cp -r "$work/install/share/qemu/"{openbios-sparc64,efi-e1000.rom,keymaps} "$tree/share/qemu/"
"$tree/bin/qemu-system-sparc64" --version
tar --zstd -cf "$out/qemu-$QEMU_VERSION-sparc64-noble.tar.zst" -C "$work/pkg" qemu10-sparc64
sha512sum "$out/qemu-$QEMU_VERSION-sparc64-noble.tar.zst"
