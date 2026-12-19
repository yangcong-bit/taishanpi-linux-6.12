#!/bin/bash
# TaishanPi 1M Ubuntu rootfs post-build: install the 6.12 Image, DTB and
# AP6212A1 firmware into the Ubuntu rootfs.
set -e

TARGET_DIR="$1"
SDK_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
KERNEL_DIR="$SDK_ROOT/kernel-6.12"

IMAGE="$KERNEL_DIR/arch/arm64/boot/Image"
DTB="$KERNEL_DIR/arch/arm64/boot/dts/rockchip/tspi-1m.dtb"

if [ ! -f "$IMAGE" ]; then
    echo "ERROR: kernel Image not found: $IMAGE" >&2
    exit 1
fi
if [ ! -f "$DTB" ]; then
    echo "ERROR: DTB not found: $DTB" >&2
    exit 1
fi

install -D -m 0644 "$IMAGE" "$TARGET_DIR/boot/Image"
install -D -m 0644 "$DTB" "$TARGET_DIR/boot/tspi-1m.dtb"
install -d -m 0755 "$TARGET_DIR/boot/extlinux"

# AP6212A1 firmware for brcmfmac/hci_bcm, matching the Buildroot target.
FW_SRC="$SDK_ROOT/external/rkwifibt/firmware/broadcom/AP6212A1"
FW_DST="$TARGET_DIR/lib/firmware/brcm"
if [ -d "$FW_SRC" ]; then
    install -d "$FW_DST"
    install -m 0644 "$FW_SRC/wifi/fw_bcm43438a0.bin" "$FW_DST/brcmfmac43430a0-sdio.bin"
    install -m 0644 "$FW_SRC/wifi/fw_bcm43438a1.bin" "$FW_DST/brcmfmac43430a1-sdio.bin"
    install -m 0644 "$FW_SRC/wifi/fw_bcm43438a1.bin" "$FW_DST/brcmfmac43430-sdio.bin"
    install -m 0644 "$FW_SRC/wifi/nvram_ap6212.txt" "$FW_DST/brcmfmac43430-sdio.txt"
    install -m 0644 "$FW_SRC/wifi/nvram_ap6212.txt" "$FW_DST/brcmfmac43430a0-sdio.txt"
    install -m 0644 "$FW_SRC/wifi/nvram_ap6212a.txt" "$FW_DST/brcmfmac43430a1-sdio.txt"
    install -m 0644 "$FW_SRC/wifi/nvram_ap6212a.txt" "$FW_DST/brcmfmac43430-sdio.AP6212A1.txt"
    install -m 0644 "$FW_SRC/bt/BCM4343A1.hcd" "$FW_DST/BCM4343A1.hcd"
    install -m 0644 "$FW_SRC/bt/BCM4343A1.hcd" "$FW_DST/BCM43430A1.hcd"
fi
