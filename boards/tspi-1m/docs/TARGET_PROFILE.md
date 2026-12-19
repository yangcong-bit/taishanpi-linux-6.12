# TaishanPi 1M (RK3566) Linux 6.12 Port Target

日期：2026-12-19

## 目标

把原版泰山派 1M V10（RK3566）的 Linux 6.1.141 板级配置和设备树，移植为
ATK DLRK3572 Linux 6.12 SDK 的正式 1M 板级支持，并保留为 1M/3M/4M 开源仓库中的
`1M` 板卡。

## 旧端证据

- 原版板卡：LCKFB TaishanPi 1M V10（RK3566）
- 原版内核：Linux 6.1.141（Rockchip Linux SDK）
- 原始来源包：`TaishanPi-1M-RK3566-Linux6.1-DTS`
- 板级 defconfig：`rockchip_rk3566_taishanpi_1m_v10_defconfig`
- 主 DTS：`tspi-rk3566-user-v10-linux.dts`
- 原版 DTS 包还包含：
  - `tspi-rk3566-core-v10.dtsi`
  - `tspi-rk3566-csi-v10.dtsi`
  - `tspi-rk3566-dsi-v10.dtsi`
  - `tspi-rk3566-edp-v10.dtsi`
  - `tspi-rk3566-gmac1-v10.dtsi`
  - `tspi-rk3566-hdmi-v10.dtsi`
- 原版 model/compatible：
  - `model = "lckfb tspi V10 Board"`
  - `compatible = "lckfb,tspi-v10", "rockchip,rk3566"`
- 原版 DTB：`out/tspi-rk3566-user-v10-linux.dtb`
  - SHA256：`af9cdf0af8544f43aee729eadd4ddb7629608e787763ec4b0da012ece016a1b1`
- 原版构建说明：使用 `rockchip_linux_defconfig`，另有 `rk3566.config` 片段。

## 目标端

- 目标 SDK：ATK DLRK3572 Linux 6.12 SDK（Rockchip Linux 6.12.81 BSP）
- SDK 获取/产品资料页：<https://www.openedv.com/docs/boards/arm-linux/RK3572.html>
- 目标内核：Linux 6.12.81
- 目标 SDK 快照：固定版本的本地 SDK 基线；本仓库不包含 SDK 文件
- 目标 SoC：RK3566
- 目标板卡：TaishanPi 1M V10
- 目标 Defconfig：`tspi_1m_ubuntu24_server_defconfig`
- 目标 DTS：`tspi-1m.dts`（由原版 6.1 DTS 移植并重命名）
- 目标 U-Boot 配置：`tspi_1m_defconfig`
- 目标 U-Boot 主 DTS：`rk3566-lckfb-tspi.dts`（归属官方 1M）
- 目标 U-Boot 板级 overlay：`rk3566-lckfb-tspi-u-boot.dtsi`
- 目标内核配置：`rockchip_linux_defconfig`
- 目标 rootfs：Ubuntu 24.04 server
- 目标工作区：本地使用 cache-only + overlayfs 架构管理 SDK、板级 overlay
  和缓存；本仓库不包含 SDK、缓存或构建输出。

## 同板检查

原版 6.1 DTS 与目标板均为 TaishanPi 1M V10；目标 SDK 中没有原版 `lckfb,tspi-v10`
板级 DTS，但 6.12 中含有另一份 `rk3566-lckfb-tspi`（LCKFB Taishan Pi RK3566）
参考实现。本移植以用户提供的 6.1 V10 板级 DTS 为硬件来源，不把 6.12 参考实现的
板级值当作 1M V10 的硬件事实。

## 已验证

- 原版 6.1 设备树文件在目标 6.12 SoC 头文件下可通过 cpp + dtc 编译（仅做语法/结构
  验证，不代表驱动 probe）。
- `rk-board config rk3566-1m` 已通过，目标 DTS 名称解析为 `tspi-1m`。
- 6.12 `tspi-1m.dtb`、U-Boot 配置和 Ubuntu 24.04 server 镜像已构建完成。

## 验证边界与待办

- 尚未连接实板，未进行烧录或启动验证；不执行擦除或分区操作。
- 需逐项确认原版 6.1 vendor 属性在 6.12 binding/driver 中的支持情况；不能仅以编译
  通过作为硬件结论。
- 原版 6.1 U-Boot 配置未随 DTS 包提供；当前 U-Boot 配置基于已验证的 RK3566
  U-Boot 流程和 6.12 TSPI 参考，需要后续实板验证。
