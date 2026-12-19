# TSPI-4M / RTL8852CE & RTL8852CU Extras

These are additions made for the TaishanPi 4M Linux 6.12 port. They are not
LCKFB board configuration; LCKFB's build scripts are not included anywhere in
this repository.

## Contents

- `kernel/rtw89-ignore-hw-rfkill.patch`
  - Adds an `ignore_hw_rfkill` boolean module parameter to `rtw89_core`.
  - On this board the mainline RTL8852CE driver sees the hardware RFKILL state
    as blocked even though WiFi is usable. Setting the parameter to `1` makes
    the driver treat the radio as enabled.
  - This is a board workaround, not an upstream fix. A proper solution should
    identify the board's W_DISABLE / RFKILL GPIO or pin.
  - Applies from the kernel source root with `patch -p1`.
- `kernel/0001-arm64-dts-rockchip-add-tspi-4m-dtb.patch`
  - Adds `dtb-$(CONFIG_ARCH_ROCKCHIP) += tspi-4m.dtb` to the kernel's
    `arch/arm64/boot/dts/rockchip/Makefile` so the TSPI-4M DTB is built.
  - Applies from the kernel source root with `patch -p1`.
- `network/rtw89.conf`
  - `options rtw89_core ignore_hw_rfkill=1`; install as
    `/etc/modprobe.d/rtw89.conf` in the target rootfs.
- `network/99-disable-wifi-p2p.conf`
  - Keeps the NetworkManager P2P interface `p2p0` unmanaged so NetworkManager
    uses the real station interface.
  - Install as `/etc/NetworkManager/conf.d/99-disable-wifi-p2p.conf`.
- `network/10-tspi-wifi-main.link` and `network/11-tspi-wifi-p2p.link`
  - Pin the physical interface to `wlan0` and the P2P interface to `p2p0`.
  - Install in `/etc/systemd/network/`.
- `firmware/rtw89/*.bin`
  - RTL8852C WiFi firmware. Install in `/lib/firmware/rtw89/` (or `/usr/lib/firmware/rtw89/`).
  - **Use the 2026-10-19 `rtw8852c_fw-2.bin` included here**, not the newest
    main-branch fw-2; the newer fw-2 triggered the boot-time `SER` log on this
    board.
  - Upstream source, checksums and license details are in
    `firmware/rtw89/README.md`.
- `firmware/rtl_bt/*.bin`
  - RTL8852CU Bluetooth firmware and config. Install all files in
    `/lib/firmware/rtl_bt/`.
  - The kernel loads `rtl8852cu_fw_v2.bin` and `rtl8852cu_config.bin`; the
    config is a copy of upstream's `rtl8761bu_config.bin` target.
  - Upstream source, checksums and license details are in
    `firmware/rtl_bt/README.md`.

## Kernel configuration

The board defconfig already contains:

```text
CONFIG_RTW89=m
CONFIG_RTW89_8852CE=m
```

The `ignore_hw_rfkill` patch and the Makefile DTB patch still need to be applied
when working with the base SDK tree.

## Notes

- The WiFi interface naming/P2P behavior is specific to this board and its
  RTL8852CE module. `p2p0` remains present as an unmanaged, down P2P interface;
  NetworkManager uses `wlan0`.
- The firmware files (WiFi and Bluetooth) are third-party (Realtek / Linux
  firmware), redistributed under their own license; they are not GPL.
- All other files in this directory are original contributions under
  GPL-2.0-or-later. `rtw89-ignore-hw-rfkill.patch` is provided under
  GPL-2.0 OR BSD-3-Clause, matching the upstream rtw89 source.
