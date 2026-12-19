# 泰山派 3M（RK3576）Linux 6.12 板级支持

本目录包含 LCKFB 泰山派 3M（RK3576）的 Linux 6.12 板级支持，目标 rootfs 为
Ubuntu 24.04 Noble server。板级输入来自 LCKFB 泰山派 3M Linux 6.1 DTS/defconfig
包，基础 SDK 为 ATK DLRK3572 Linux 6.12 SDK（Rockchip Linux 6.12.81 BSP）。

SDK 的来源及获取地址为 ATK（正点原子）RK3572 开发板产品资料页：
<https://www.openedv.com/docs/boards/arm-linux/RK3572.html>。

## 板卡与目标

- 板卡：LCKFB 泰山派 3M（RK3576）
- 内核：Linux 6.12.81
- Rootfs：Ubuntu 24.04 Noble server
- 设备配置：`device/rockchip/.chips/rk3576/tspi_3m_rk3576_ubuntu_noble_server_defconfig`
- 内核 DTS：`tspi-3m-rk3576-panfrost`，基础 DTS 为 `tspi-3m-rk3576`
- 分区表：`device/rockchip/.chips/rk3576/parameter-tspi-3m.txt`
- U-Boot：使用基础 SDK 的通用 `rk3576_defconfig`，本目录不提供 3M 专用 U-Boot 板级文件
- Buildroot：仅移植 Ubuntu 目标；未移植 Buildroot rootfs 或 recovery

## 内容

- `device/rockchip/.chips/rk3576/`：3M Ubuntu defconfig 和分区表
- `kernel/arch/arm64/boot/dts/rockchip/tspi-3m-rk3576*.dts*`：3M 设备树
- `kernel/arch/arm64/configs/rk3576_panfrost.config`：启用 Panfrost，关闭闭源 Mali Bifrost
- `kernel/arch/arm64/configs/rk3576_server_console.config`：启用 framebuffer console

## 移植要点

- 6.12 SoC 基础 DTSI 使用 SDK 自带版本，不复制 6.1 包内的 SoC 基础 DTSI。
- 6.12 的 USBDP/HDMI PHY 节点与 6.1 不同，已做最小映射：
  - `&hdptxphy_hdmi` -> `&hdptxphy`
  - `&usbdp_phy_u3` -> `&usbdp_phy`
  - `&usbdp_phy_dp` -> `&usbdp_phy`
- 内核 Makefile 已注册 `tspi-3m-rk3576.dtb` 和
  `tspi-3m-rk3576-panfrost.dtb`。
- Ubuntu 目标使用 `RK_KERNEL_DTS_NAME="tspi-3m-rk3576-panfrost"`。

## 构建

在 ATK DLRK3572 Linux 6.12 SDK 上应用本目录的板级文件；本地 cache-only 工作区可使用：

```bash
rk-board config rk3576-3m
rk-board build rk3576-3m
```

基础 SDK、内核/U-Boot/Buildroot 源码树、工具链、镜像和大多数厂商固件不在本仓库中。

## 验证与限制

- 6.1 包内两个 DTB 已独立重建校验；3M DTS 在 6.12 SoC DTS 下编译通过。
- kernel、kernel-modules、uboot、linux-headers、ubuntu、firmware、updateimg
  阶段已构建成功。
- 尚未把 6.12 镜像烧录到 3M 板卡验证启动。
- U-Boot 仍为 RK3576 通用 `rk3576_defconfig`，PMIC/DDR/eMMC 等初始化需要实板确认。
- 3M 的 Buildroot rootfs 和 Ubuntu 的 recovery 未移植；USBDP/Type-C/DP/USB3
  行为需要实板验证。

## 许可证

原始 DTS 文件保留其原有版权和许可证声明。仓库整体许可和第三方说明见根目录
[LICENSE](../../LICENSE)、[NOTICE](../../NOTICE)；LCKFB 构建脚本等非板级文件未收录。
