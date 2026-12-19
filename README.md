# TaishanPi Linux 6.12 Board Support (1M / 3M / 4M)

[简体中文](README.zh-CN.md)

Board-support overlays for the LCKFB TaishanPi 1M (RK3566), 3M (RK3576) and
4M (RK3588) boards on the Rockchip Linux 6.12 BSP. This repository is not an
official LCKFB, ATK or Rockchip release and does not include the complete SDK.

## Base SDK

The board ports in this repository target the ATK DLRK3572 Linux 6.12 SDK
(`atk_dlrk3572_linux6.12_sdk_release_v1.0.0.tar.gz`), which is based on the
Rockchip Linux 6.12 BSP. The SDK itself is not included in this repository.
The "RK3572" in the package name is ATK's SDK naming; the ports target the
RK3566, RK3576 and RK3588 SoCs using the BSP support in that SDK plus each
board's configuration.

The SDK package is distributed by ATK (Alientek) through the RK3572
development-board product page:
<https://www.openedv.com/docs/boards/arm-linux/RK3572.html>.

## Boards

| Board | SoC | Board support | Kernel DTS | U-Boot board target | Rootfs |
| --- | --- | --- | --- | --- | --- |
| TaishanPi 1M | RK3566 | [boards/tspi-1m](boards/tspi-1m/README.md) | `tspi-1m` | `tspi_1m_defconfig` / `rk3566-lckfb-tspi` | Ubuntu 24.04 server |
| TaishanPi 3M | RK3576 | [boards/tspi-3m](boards/tspi-3m/README.md) | `tspi-3m-rk3576-panfrost` | Base SDK generic `rk3576_defconfig` | Ubuntu 24.04 Noble server |
| TaishanPi 4M | RK3588 | [boards/tspi-4m](boards/tspi-4m/README.md) | `tspi-4m` | `tspi_4m_defconfig` | Ubuntu 24.04 server |

## Repository layout

```text
boards/tspi-1m/  TaishanPi 1M (RK3566) board support
boards/tspi-3m/  TaishanPi 3M (RK3576) board support
boards/tspi-4m/  TaishanPi 4M (RK3588) board support
LICENSE          Original contributions, GPL-2.0-or-later
NOTICE           Third-party notices, provenance and excluded content
LICENSES/        Third-party license texts
```

Each board directory contains board-level files for use with the ATK DLRK3572
Linux 6.12 SDK. The SDK, full kernel/U-Boot/Buildroot source trees,
toolchains, prebuilt images and most vendor firmware are not included. See each
board README for details and current limitations.

## Validation status

- **1M**: kernel, U-Boot, Ubuntu and recovery images have been built; the 6.12
  port has not been flashed or boot-validated on hardware.
- **3M**: the kernel, U-Boot, Linux headers, Ubuntu and firmware targets build;
  U-Boot currently uses the base SDK's generic RK3576 configuration. Hardware
  validation is pending.
- **4M**: Ubuntu and Buildroot images have been built; the Ubuntu image has been
  flashed and booted. Peripheral bring-up is still in progress.

Detailed per-devicetree board-configuration and device-test-progress tables are
in [README.zh-CN.md](README.zh-CN.md).

## License and vendor content

Original additions made for these ports are licensed under GPL-2.0-or-later
unless otherwise noted. Third-party board files retain their original notices.
See [LICENSE](LICENSE), [NOTICE](NOTICE) and [LICENSES/](LICENSES/).

LCKFB build scripts, the 4M Buildroot rootfs overlay and other vendor-only
files are not redistributed. The 4M exception is documented in
[boards/tspi-4m/docs/LCKFB_ROOTFS_OVERLAY.md](boards/tspi-4m/docs/LCKFB_ROOTFS_OVERLAY.md).

## History

This repository started as the TaishanPi 4M (RK3588) Linux 6.12 support
repository. The 1M and 3M board directories were added later while preserving
the earlier Git history.
