# TaishanPi 1M (RK3566) Linux 6.12 Board Support

This directory is the official 1M board-support port for LCKFB TaishanPi 1M V10
(RK3566), based on the original Linux 6.1.141 board DTS package and ported to
the ATK DLRK3572 Linux 6.12 SDK (Rockchip Linux 6.12.81 BSP).

The SDK package is distributed by ATK (Alientek) through the RK3572
development-board product page:
<https://www.openedv.com/docs/boards/arm-linux/RK3572.html>.

## Board identity

- Board: LCKFB TaishanPi 1M V10 (RK3566)
- Original model/compatible:
  - `model = "lckfb tspi V10 Board"`
  - `compatible = "lckfb,tspi-v10", "rockchip,rk3566"`
- Target kernel: Linux 6.12.81
- Target rootfs: Ubuntu 24.04 server
- Target U-Boot configuration: `tspi_1m_defconfig`
- Target U-Boot control DTS: `rk3566-lckfb-tspi`
- Target kernel DTS: `tspi-1m`

## Contents

- `device/rockchip/.chips/rk3566_rk3568/tspi_1m_ubuntu24_server_defconfig`
- `kernel/arch/arm64/boot/dts/rockchip/tspi-1m*.dts*` — 6.12 port of the
  original TSPI 1M V10 DTS set
- `u-boot/configs/tspi_1m_defconfig`
- `u-boot/dts/upstream/src/arm64/rockchip/rk3566-lckfb-tspi.dts`
- `u-boot/arch/arm/dts/rk3566-lckfb-tspi-u-boot.dtsi`
- `buildroot/configs/tspi_1m_defconfig`
- `ubuntu/overlay-tspi_1m/` and `ubuntu/post-build-tspi_1m.sh`
- `docs/TARGET_PROFILE.md` — source evidence and porting boundaries

## Build

```bash
rk-board config rk3566-1m
rk-board build rk3566-1m
```

The build uses the clean ATK DLRK3572 Linux 6.12 SDK plus this board overlay; it
does not use the retired full 100GiB worktree images.

## Validation status

- Original 6.1 DTS files pass a direct cpp + dtc compile against the 6.12 SoC
  headers.
- The 6.12 kernel and `tspi-1m.dtb` build through the native SDK.
- The 6.12 U-Boot build with the TSPI 1M `rk3566-lckfb-tspi` configuration
  passes.
- No physical board is connected for this port; hardware validation and boot
  verification remain pending.
