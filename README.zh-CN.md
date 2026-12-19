# 泰山派 1M / 3M / 4M Linux 6.12 板级支持

[English](README.md)

本仓库提供 LCKFB 泰山派 1M（RK3566）、3M（RK3576）和 4M（RK3588）在
Rockchip Linux 6.12 BSP 上的板级配置和设备树支持。本仓库不是 LCKFB、ATK
或 Rockchip 的官方发布，也不包含完整 SDK。

## SDK 来源

本仓库各板级移植使用的基座 SDK 为 **ATK DLRK3572 Linux 6.12 SDK**
（`atk_dlrk3572_linux6.12_sdk_release_v1.0.0.tar.gz`），其内核基线为
Rockchip Linux 6.12 BSP。SDK 本身未随本仓库发布。

SDK 名称中的 “RK3572” 是 ATK 的包命名；本仓库目标 SoC 为 RK3566、RK3576、
RK3588，各板使用该 SDK 内 Rockchip Linux 6.12 BSP 的对应 SoC 支持，并叠加
各自板级配置。

SDK 的来源及获取地址为 ATK（正点原子）RK3572 开发板产品资料页：
<https://www.openedv.com/docs/boards/arm-linux/RK3572.html>。

## 支持的板卡

| 板卡 | SoC | 板级支持 | 内核 DTS | U-Boot 板级目标 | Rootfs |
| --- | --- | --- | --- | --- | --- |
| 泰山派 1M | RK3566 | [boards/tspi-1m](boards/tspi-1m/README.md) | `tspi-1m` | `tspi_1m_defconfig` / `rk3566-lckfb-tspi` | Ubuntu 24.04 server |
| 泰山派 3M | RK3576 | [boards/tspi-3m](boards/tspi-3m/README.md) | `tspi-3m-rk3576-panfrost` | 基础 SDK 通用 `rk3576_defconfig` | Ubuntu 24.04 Noble server |
| 泰山派 4M | RK3588 | [boards/tspi-4m](boards/tspi-4m/README.md) | `tspi-4m` | `tspi_4m_defconfig` | Ubuntu 24.04 server |

## 设备树、板级配置与测试进度

> 统计截至 2026-12-19，依据仓库内各板 README 和现有构建、上板记录。
> 只有记录了实际测试结果的项目才标为“已验证”；未上板或没有记录的项目标为“未验证”。
> 编译、打包成功不等同于硬件验证通过。

| 板卡 | 设备树 / DTB | 主要板级配置 | U-Boot | 构建状态 | 烧录 / 启动 | 设备测试进度 |
| --- | --- | --- | --- | --- | --- | --- |
| 泰山派 1M | `tspi-1m.dts` -> `tspi-1m.dtb` | `tspi_1m_ubuntu24_server_defconfig`<br>Buildroot 基础配置：`tspi_1m_defconfig` | `tspi_1m_defconfig`<br>控制 DTS：`rk3566-lckfb-tspi.dts` | kernel/DTB、U-Boot、Ubuntu 24.04、recovery、firmware、update.img 已构建 | 未烧录 | 无实板验证；外设均待测 |
| 泰山派 3M（基础） | `tspi-3m-rk3576.dts` -> `tspi-3m-rk3576.dtb` | `tspi_3m_rk3576_ubuntu_noble_server_defconfig`；当前镜像选用 Panfrost DTS | 基础 SDK 通用 `rk3576_defconfig`；无专用 U-Boot 板级 DTS | DTB 编译通过；当前目标镜像使用 Panfrost 版本 | 未烧录 | 无实板验证；外设均待测 |
| 泰山派 3M（Panfrost） | `tspi-3m-rk3576-panfrost.dts` -> `tspi-3m-rk3576-panfrost.dtb` | `tspi_3m_rk3576_ubuntu_noble_server_defconfig` | 基础 SDK 通用 `rk3576_defconfig`；无专用 U-Boot 板级 DTS | kernel、kernel-modules、U-Boot、linux-headers、Ubuntu、firmware、update.img 已构建；Buildroot/recovery 未移植 | 未烧录 | 无实板验证；通用 U-Boot 的 PMIC/DDR/eMMC 等需实板确认 |
| 泰山派 4M | `tspi-4m.dts` -> `tspi-4m.dtb` | `tspi_4M_ubuntu24_server_defconfig`（主验证目标）；其他目标见下表 | `tspi_4m_defconfig` / `rk3588-tspi-4m.dts` | U-Boot、kernel/DTB、Ubuntu、recovery、firmware、update.img 已构建；Buildroot 镜像已构建；2026-12-19 最新完整重建尚未重新烧录 | U-Boot 已烧录并启动；Ubuntu 实板镜像已烧录并启动；Buildroot 未烧录 | 见下方“设备测试进度” |

> 表中按实际可构建的主 DTS/DTB 列出。各板目录中的 `*.dtsi` 是主 DTS
> 使用的板级片段，不单独生成 DTB；3M 同时提供基础 DTB 和 Panfrost DTB，
> 当前 Ubuntu 目标使用 Panfrost 版本。

### 4M 板级构建目标

| 目标配置 | 目标系统 | 构建 | 烧录 / 启动 | 备注 |
| --- | --- | --- | --- | --- |
| `tspi_4M_ubuntu24_server_defconfig` | Ubuntu 24.04 server | 已构建 | 已烧录并启动 | 当前主要验证目标；最新重建镜像尚未重新烧录 |
| `tspi_4M_buildroot_defconfig` / `buildroot/configs/tspi_4m_defconfig` | Buildroot | 已构建（历史本地构建，含 LCKFB overlay） | 未烧录 | 公开仓库已移除该 overlay，不能直接复现旧镜像的摄像头/Weston/EC20 功能 |
| `tspi_4M_ubuntu24_gnome_defconfig` | Ubuntu GNOME | 未构建 | 未验证 | 仅 defconfig 就绪 |
| `tspi_4M_debian_defconfig` | Debian | 未构建 | 未验证 | 仅 defconfig 就绪 |

### 设备测试进度

| 板卡 | 已验证 | 部分验证 / 已知问题 | 尚未验证 |
| --- | --- | --- | --- |
| 泰山派 1M | 无实板验证（仅完成构建） | — | 启动、串口、显示、触摸、音频、摄像头、网络、存储、USB 等全部设备测试 |
| 泰山派 3M | 无实板验证（仅完成构建） | U-Boot 为 RK3576 通用 `rk3576_defconfig`；Buildroot/recovery 未移植 | 全部设备测试；U-Boot 的 PMIC/DDR/eMMC 初始化 |
| 泰山派 4M | 系统与引导：Ubuntu 启动、U-Boot→Linux、ADB、串口日志<br>U-Boot 级：RK806/RK860 电源、eMMC/SD、双 RTL8211F、HYM8563 RTC、USB host/OTG<br>Linux：WiFi 关联/DHCP/DNS/HTTPS（`wlan0` 自动连接）、蓝牙固件加载/HCI 启动、NVMe 读写删除、双网口直连回环（约 941 Mbit/s 每方向）、USB3 SSD 顺序读（约 425 MB/s） | WiFi 启动 SER `0xffffff92` 未解决；当前 `rtw89_8852c` 只加载 fw-1，fw-2 未实际加载，WiFi 仍可恢复连接<br>2026-12-19 最新重建镜像未重新烧录；现有 `update.img` 未包含最新驱动、固件和网络配置<br>双网口仅做直连回环，外接交换机/路由器未验证<br>Buildroot 未上板<br>蓝牙仅记录固件加载/HCI 启动，功能数据传输未测试<br>DRM/VPU 节点出现，功能未验证 | HDMI/DP/MIPI 显示、触摸、音频、MIPI 摄像头、CAN、风扇<br>NPU/GPU/VPU 功能性测试<br>Type-C PD<br>U-Boot 对显示/音频/PCIe/Type-C PD 的初始化 |

> 4M 的已测项目来自此前烧录的 Ubuntu 镜像，以及在该系统上手工更新驱动、固件
> 和网络配置后的验证；2026-12-19 最新重建的镜像尚未重新烧录，不能视为这些结果
> 已在该镜像上复测。

## 仓库布局

```text
boards/tspi-1m/  泰山派 1M（RK3566）板级支持
boards/tspi-3m/  泰山派 3M（RK3576）板级支持
boards/tspi-4m/  泰山派 4M（RK3588）板级支持
LICENSE          本项目原始贡献，GPL-2.0-or-later
NOTICE           第三方声明、来源和排除内容
LICENSES/        第三方许可证文本
```

各板目录只包含板级文件，需要配合 ATK DLRK3572 Linux 6.12 SDK（Rockchip Linux
6.12 BSP）使用。完整的
SDK、内核/U-Boot/Buildroot 源码树、工具链、预构建镜像和大多数厂商固件不包含
在本仓库中。详细构建方式、已知问题和限制见各板 README。

## 许可证与厂商内容

除另有说明外，本项目新增内容按 GPL-2.0-or-later 许可。第三方板级文件保留其
原有声明。许可证文本和第三方说明见 [LICENSE](LICENSE)、[NOTICE](NOTICE) 和
[LICENSES/](LICENSES/)。

LCKFB 的构建脚本、4M Buildroot rootfs overlay 等厂商专用文件未随仓库发布。
4M 的排除范围和获取方式记录在
[boards/tspi-4m/docs/LCKFB_ROOTFS_OVERLAY.md](boards/tspi-4m/docs/LCKFB_ROOTFS_OVERLAY.md)。

## 历史

本仓库最初是泰山派 4M（RK3588）Linux 6.12 板级支持仓库，后来加入 1M 和 3M
板级目录，并保留原有 Git 历史。
