# TSPI-4M U-Boot 2025.04 Board Support

This directory adds TaishanPi 4M / TSPI-4M board support to the U-Boot 2025.04
tree from the ATK DLRK3572 Linux 6.12 SDK.

## Files

```text
dts/upstream/src/arm64/rockchip/rk3588-tspi-4m.dts
dts/upstream/src/arm64/rockchip/rk3588-tspi-4m-rk806.dtsi
arch/arm/dts/rk3588-tspi-4m-u-boot.dtsi
configs/tspi_4m_defconfig
```

- `rk3588-tspi-4m.dts` is the TSPI-4M U-Boot control DTS. It carries the
  board hardware used by U-Boot:
  - RK806 PMIC on SPI2 with the full regulator tree, plus RK8602/RK8603
    regulators for the CPU big cores and NPU.
  - Board fixed rails (`vcc5v0_sys`, USB/host/SD rails, and related supplies).
  - eMMC and microSD (`sdhci`/`sdmmc`).
  - Dual RTL8211F Ethernet ports with the TSPI reset GPIOs and RGMII delays.
  - HYM8563 RTC on I2C0 with its GPIO0/B0 interrupt.
  - USB host/OTG controllers and U2PHY/ComboPHY supplies.
  - UART2 console at 1500000 8N1.
- `rk3588-tspi-4m-rk806.dtsi` is the TSPI RK806 regulator tree imported from
  the TSPI-4M Linux board description.
- `rk3588-tspi-4m-u-boot.dtsi` adds the board model, SPL boot order, `bootph`
  markers (including all pinconf `pcfg_*` nodes) and the TSPI U-Boot overrides.
  The EVB ADC keys are removed; the TSPI board does not use them.
- `tspi_4m_defconfig` enables the TSPI board configuration and disables
  `CONFIG_DM_KERNEL_DTB` and `CONFIG_OF_DTB_PROPS_REMOVE`.

## Why `CONFIG_DM_KERNEL_DTB` is disabled

The Rockchip U-Boot default scans the Linux kernel DTB at runtime and builds
the driver model from it. That mechanism can hide missing U-Boot board DTS
nodes (for example, it supplied the RK806 regulators and SD/Ethernet nodes in
the earlier generic build).

This port marks the TSPI board nodes with `bootph-all` and disables
`CONFIG_DM_KERNEL_DTB`, so U-Boot uses its own TSPI control DTB for its driver
model. Linux still receives the normal kernel TSPI DTB from the FIT image.

The U-Boot control DTB is filtered by U-Boot's `fdtgrep` to nodes tagged with
`bootph`; the board nodes and all pinconf `pcfg_*` nodes are therefore marked
accordingly.

A `pinctrl-0` property does not make `fdtgrep` retain the pinconf nodes it
references. If a `pcfg_*` node is dropped, the pin group keeps a dangling
phandle and the pin configuration is not applied. During bring-up this left
the I2C0/SPI2 pin groups unresolved: RK806 SPI returned chip ID/HW version 0,
the PMIC driver ran the `download` fallback, and U-Boot reset in a loop.
Keeping every `pcfg_*` node in the control DTB fixes the pinmux and allows the
self-contained TSPI board DTB to boot. `CONFIG_OF_DTB_PROPS_REMOVE` is also
disabled because otherwise properties such as `clock-names`, `pinctrl-0` and
`interrupt-parent` are removed from the control DTB.

## Boot-level hardware ported

- Power: RK806 PMIC (SPI2) and RK8602/3 CPU/NPU regulators; board fixed rails.
- Boot media: eMMC and SD card; SD enabled for SPL/U-Boot with board rails.
- Networking: both RTL8211F GMACs, with TSPI reset GPIOs and RGMII TX delays.
- RTC: HYM8563 on I2C0 with the TSPI interrupt pin.
- USB: OTG0 and USB host controller/PHY nodes with the host 5 V rail.
- Console: UART2, 1500000 8N1.
- EVB-only ADC keys removed.

Linux-side display/HDMI/DP, audio, cameras, PCIe/NVMe, WiFi/Bluetooth, CAN,
fan and Type-C PD are not initialized by U-Boot. They are handled by the Linux
kernel and its TSPI DTB.

## Build

Using the ATK DLRK3572 Linux 6.12 SDK, copy these files into the corresponding
paths in its `u-boot/` tree, then set the board defconfigs to use the new
U-Boot configuration:

```text
RK_UBOOT_CFG="tspi_4m"
```

The included `tspi_4m_defconfig` already contains:

```text
# CONFIG_DM_KERNEL_DTB is not set
# CONFIG_OF_DTB_PROPS_REMOVE is not set
```

Build:

```bash
./build.sh uboot
```

The resulting U-Boot DTB should report:

```bash
fdtget u-boot.dtb / model
# TSPI-4M Board
```

A `./build.sh uboot` build produces `u-boot/uboot.img` and
`u-boot/rk3588_loader_v1.24.100.bin`. The TSPI-4M U-Boot was built with the
FIT configuration name `rk3588-tspi-4m`.

## Flashing

Back up the current `uboot` partition first. In this SDK layout the GPT `uboot`
partition starts at LBA `0x4000` and is 4 MiB. If the board is in MaskROM,
download the SDK loader first, then write the partition:

```bash
rkdeveloptool db rk3588_loader_v1.24.100.bin
rkdeveloptool wlx uboot uboot.img
```

The final tested image was flashed with this method. Its SHA-256 was
`949921c1ac568b8c800a077d7d91bcb2b85fa7354b46496af96779b41cca8801`; the eMMC
`uboot` partition read back with the same hash. A cold boot and an `adb reboot`
both booted Linux 6.12.81 from eMMC without entering the download loop.

## Verification status

- Verified for this image: U-Boot build; FIT configuration `rk3588-tspi-4m`;
  board DTB model `TSPI-4M Board`; all referenced pinconf nodes present;
  flashing; eMMC partition readback hash; cold boot and `adb reboot` into
  Ubuntu Linux 6.12.81; ADB connectivity; final CH340 serial boot log at
  1500000 8N1 from SPL through Linux login. U-Boot reads RK8602/3 voltages
  over I2C, reports RK806 SPI2 ID `2`, initializes eMMC as HS400ES, enumerates
  both GMACs (`eth1`/`eth0`), and boots the FIT kernel.
- The final serial log still contains non-fatal `vsel-gpios`/`en-gpios` lookups
  for RK860 and a missing KEY_VOLUMEUP button lookup. These do not affect boot.
- Not yet verified on the U-Boot side: booting U-Boot from microSD, and
  U-Boot Ethernet/USB/RTC functional tests.
- Linux WiFi/Bluetooth/network validations were done with the earlier U-Boot
  image and were not repeated after this U-Boot swap.

## License

The U-Boot board DTS and overlay are derived from the U-Boot 2025.04 RK3588 EVB
support and the TSPI-4M Linux board hardware description. Their original SPDX
headers and copyright notices are retained (GPL-2.0+ OR MIT where stated). The
U-Boot configuration files remain under the U-Boot project's GPL-2.0+ terms.
