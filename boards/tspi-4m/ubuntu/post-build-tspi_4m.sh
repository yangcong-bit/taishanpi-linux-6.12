#!/bin/bash
# TSPI-4M Ubuntu rootfs post-build: install the 6.12 Image and DTB into /boot.
set -e

TARGET_DIR="$1"
SDK_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
KERNEL_DIR="$SDK_ROOT/kernel-6.12"

IMAGE="$KERNEL_DIR/arch/arm64/boot/Image"
DTB="$KERNEL_DIR/arch/arm64/boot/dts/rockchip/tspi-4m.dtb"

if [ ! -f "$IMAGE" ]; then
    echo "ERROR: kernel Image not found: $IMAGE" >&2
    exit 1
fi
if [ ! -f "$DTB" ]; then
    echo "ERROR: DTB not found: $DTB" >&2
    exit 1
fi

install -D -m 0644 "$IMAGE" "$TARGET_DIR/boot/Image"
install -D -m 0644 "$DTB" "$TARGET_DIR/boot/tspi-4m.dtb"
install -d -m 0755 "$TARGET_DIR/boot/extlinux"
