# TSPI-4M U-Boot 2025.04 Board Support

This directory adds a minimal TaishanPi 4M / TSPI-4M board identity to the U-Boot
2025.04 tree from the ATK DLRK3572 Linux 6.12 SDK.

## Files

```text
dts/upstream/src/arm64/rockchip/rk3588-tspi-4m.dts
arch/arm/dts/rk3588-tspi-4m-u-boot.dtsi
configs/tspi_4m_defconfig
```

- `rk3588-tspi-4m.dts` is based on the upstream RK3588 EVB U-Boot DTS. Its
  `model` and `compatible` are changed to the TSPI-4M board values.
- `rk3588-tspi-4m-u-boot.dtsi` is the corresponding U-Boot overlay, also based
  on the RK3588 EVB overlay.
- `tspi_4m_defconfig` is based on `rk3588_defconfig`; the default device tree
  and default FDT file point to `rockchip/rk3588-tspi-4m`.

This is a **minimal board-identity port**. U-Boot hardware initialization is
still based on the RK3588 EVB configuration. A full TSPI-4M U-Boot hardware
port (power, boot media, board-specific peripherals) would need additional
board DTS work.

## Build

Using the ATK DLRK3572 Linux 6.12 SDK, copy these files into the corresponding
paths in its `u-boot/` tree, then set the board defconfigs to use the new
U-Boot configuration:

```text
RK_UBOOT_CFG="tspi_4m"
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
partition starts at LBA `0x4000` and is 4 MiB. The image can be written from
Loader/MaskROM mode with `rkdeveloptool`:

```bash
rkdeveloptool wlx uboot uboot.img
```

The board was tested by resetting after flashing and reading the `uboot`
partition back through `/dev/mmcblk0`; the readback hash matched the built
`uboot.img`, and the system booted Linux 6.12.81.

## License

The U-Boot board DTS and overlay are derived from the U-Boot 2025.04 RK3588 EVB
files; their original SPDX headers and copyright notices are retained
(GPL-2.0+ OR MIT where stated). The U-Boot configuration files remain under the
U-Boot project's GPL-2.0+ terms.
