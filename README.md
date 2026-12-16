# TaishanPi 4M (RK3588) Linux 6.12 Board Support

Linux 6.12 board-support port for **TaishanPi 4M / TSPI-4M (RK3588)**, based on the **ATK DLRK3572 Linux 6.12 SDK**.

> **English summary:** Board-support port for TaishanPi 4M (RK3588) on the ATK DLRK3572 Linux 6.12 SDK. Kernel 6.12.81, Buildroot 2026.02.3, Ubuntu 24.04 server, recovery and update-image builds have been verified in the development tree. Hardware bring-up and the public source/license packaging are still in progress.

> **当前仓库状态：** 本仓库当前提交的是项目说明（README）；板级源码（内核 DTS/defconfig、Buildroot 配置与 overlay、Ubuntu 集成补丁）和 LICENSE 正在整理/确认版权与许可，随后补充。本仓库**不包含** ATK/Rockchip 的完整 SDK、预编译二进制、厂商工具或文档。

## 1. 项目简介

本项目把泰山派 4M（TSPI-4M，RK3588）的板级配置从 6.1 Linux SDK 迁移到 Rockchip Linux 6.12 BSP，目标是在 Linux 6.12 内核上建立可重复构建的 **Buildroot** 和 **Ubuntu 24.04** 系统镜像。

- 目标板：泰山派 4M / TSPI-4M（RK3588）
- 内核：Linux **6.12.81**，板级设备树 `tspi-4m`
- U-Boot：**2025.04**（当前使用通用 `rk3588_defconfig`）
- Buildroot：**2026.02.3**
- Ubuntu：**24.04 LTS**（server）

## 2. SDK 来源与版本

本项目的**基础 SDK** 来自 **ATK（正点原子）的 RK3572 Linux 6.12 SDK 归档包**，而不是一份官方泰山派 6.12 SDK：

| 项目 | 来源 / 版本 |
|---|---|
| 基础 SDK 归档 | `atk_dlrk3572_linux6.12_sdk_release_v1.0.0.tar.gz`（ATK DLRK3572 Linux 6.12 SDK） |
| Rockchip Linux 6.12 BSP | `rockchip_linux6.12_release_v1.0.1_20260920` |
| Linux 内核 | 6.12.81 |
| U-Boot | 2025.04 |
| Buildroot | 2026.02.3 |
| 板级配置来源 | TaishanPi-4M-Linux **6.1** SDK（DTS、内核 defconfig 板级项、Buildroot 配置/overlay、Ubuntu 构建脚本） |

> 基础 SDK 名称中的 “RK3572” 是 ATK 该 SDK 包的命名；本项目目标 SoC 是 RK3588。实际使用的是其中 Rockchip Linux 6.12 BSP 的 RK3588 支持，并叠加泰山派 4M 的板级配置。

**本仓库不包含**以上基础 SDK 的完整源码、文档、预编译工具链、`rkbin`、libmali、rknpu2/rknn 或 ATK/Rockchip 的专有二进制。使用本项目需要从 ATK/Rockchip 的正式渠道获取对应 BSP，并遵守其许可。

## 3. 适配情况与完成度

### 3.1 已验证（构建与镜像层面）

| 部分 | 状态 |
|---|---|
| 内核 6.12.81 + `tspi-4m` DTS | ✅ 已适配并编译通过 |
| 内核板级 defconfig（`tspi_4m_defconfig`） | ✅ 已移植并验证（GT9XX、GC8613、CAN/CANFD、PPP、QMI_WWAN、PWM fan、LED trigger、netfilter、Mali 等） |
| kernel-modules / linux-headers | ✅ 已生成（模块目录 `6.12.81`，arm64 headers deb） |
| U-Boot 2025.04 | ⚠️ 通用 `rk3588_defconfig` 编译通过，启用 `CONFIG_DM_KERNEL_DTB`；泰山派专属 U-Boot defconfig/DTS 尚未移植，待上板确认 |
| Buildroot rootfs | ✅ `tspi_4m_defconfig` + 板级 overlay 构建成功（rootfs 约 1.3G） |
| recovery | ✅ 使用 6.12 `rockchip/ota/recovery.config`（updateEngine）构建成功（recovery.img 约 57M） |
| Buildroot firmware / update.img | ✅ 打包成功（update.img 约 1.5G） |
| Ubuntu 24.04 server rootfs | ✅ 构建成功（rootfs 约 2.7G）；含内核模块、linux-headers、apt 缓存 |
| Ubuntu firmware / update.img | ✅ 打包成功（update.img 约 2.9G） |
| 镜像内容检查 | ✅ 已用 debugfs 检查 hostname、模块目录、headers、用户等 |

已构建的镜像集：

- Ubuntu 24.04 server（默认）：rootfs 2.7G，update.img 2.9G
- Buildroot：rootfs 1.3G，update.img 1.5G

镜像没有提交到本仓库；板级源码和镜像发布方式将在许可证确认后整理。

### 3.2 尚未完成

| 项目 | 状态 |
|---|---|
| 硬件上板验证 | ❌ 未执行（串口/U-Boot、PMIC/eMMC、HDMI/显示、触摸、摄像头、WiFi/BT、GPU/VPU/NPU、CAN、风扇等） |
| U-Boot 泰山派专属配置 | ⚠️ 未移植；通用配置可能可用，需实测 |
| Ubuntu 桌面（gnome） | ⏳ 构建脚本/defconfig 已准备，尚未整编 |
| Debian | ⏳ 板级 defconfig 已准备，尚未整编 |
| Android | ❌ 不在本仓库当前范围；需要 RK3588 的 Android SDK（公开资料指向 Android 16 SSI + Android 14 SDK/GRF，或厂商 Android 16 SDK）；ATK RK3572 Android 16 归档不含 `rk/device/rockchip/rk3588` 项目 |
| 开源发布 | ⏳ 当前仓库仅 README；板级 overlay 和 LICENSE 待版权/许可确认后提交 |

**完成度口径：** 按本次“Linux 6.12 内核 + Buildroot/Ubuntu 系统镜像”的编译打包任务计算，构建与打包链路已完成；**上板验证尚未开始**，不能把“编译成功”当成“硬件已适配完成”。

## 4. 已知技术要点

- 基础 BSP 用的是 6.12 Rockchip Linux；6.1 的板级 DTS 做了 PHY 节点/标签适配（如 `usbdp_phyN_dp` 子节点移除、HDPTX 标签变更）。
- 6.12 的 recovery 必须使用 `buildroot/configs/rockchip/ota/recovery.config`（updateEngine）。6.1 的 `base/recovery.config` 会启用 `RKUPDATE`，而 6.12 SDK 没有 `external/rkupdate`，会导致 recovery 构建失败。
- Ubuntu 构建系统来自 6.1 泰山派 SDK，已适配 6.12 构建脚本：原生 aarch64 主机跳过 QEMU 注册、apt 下载缓存复用、内核模块和 linux-headers 安装进 Ubuntu rootfs、默认账号首次登录强制改密。
- 6.12 SDK 缺少的 `base/recovery.config` 不要自行从 6.1 复制；另有 `external/rkupdate` 缺失时也不要启用 RKUPDATE。
- 默认账号（开发用）：Ubuntu `lckfb/lckfb`、`root/root`；首次交互登录强制改密。串口自动登录会绕过密码校验。镜像使用测试密钥、未做量产签名，**不要直接用于量产**。

## 5. 使用说明

> 以下命令是开发树中已经验证的流程；需要先有 ATK DLRK3572 Linux 6.12 SDK 基础树，并应用本项目的板级 overlay（当前仓库尚未包含 overlay，见上方“仓库状态”）。

### 5.1 准备

- 获取 ATK DLRK3572 Linux 6.12 SDK 归档并按 ATK/Rockchip 的说明解压、初始化源码树。
- 推荐在原生 aarch64 的 Ubuntu 22.04/24.04 上构建；x86_64 主机也可使用，但需要对应跨架构工具和 QEMU binfmt。
- 将本项目的板级配置/补丁应用到基础树（后续提交提供）。

### 5.2 构建 Buildroot 镜像

```bash
./build.sh tspi_4M_buildroot_defconfig
./build.sh kernel
./build.sh kernel-modules
./build.sh rootfs
./build.sh recovery
./build.sh firmware
./build.sh updateimg
```

- `linux-headers` 仅 Ubuntu 需要，可用 `./build.sh linux-headers` 生成。
- 生成的镜像位于 `output/firmware/`（以实际 SDK 版本为准）。

### 5.3 构建 Ubuntu 24.04 server

```bash
./build.sh tspi_4M_ubuntu24_server_defconfig
./build.sh linux-headers
./build.sh ubuntu
./build.sh firmware
./build.sh updateimg
```

- 桌面版改为 `./build.sh tspi_4M_ubuntu24_gnome_defconfig`；本次未验证。
- 首次 Ubuntu 构建会下载大量软件包，时间较长；`ubuntu/apt-cache/` 会保存已下载的 `.deb` 以便复用。

### 5.4 烧录

- 工具：RKDevTool（Windows）或 `rkdeveloptool`（Linux）
- 板子进入 Loader/MaskROM 模式，选择“升级固件”，使用对应镜像集的 `update.img`。
- 串口：**1500000 8N1**（`ttyFIQ0`）。
- 内核/设备树：确认启动日志中的 Linux 版本为 6.12.81、model 与 `tspi-4m` 匹配。

## 6. Roadmap

1. 补充板级源码 overlay 与 LICENSE（待版权/许可确认）。
2. 上板完成 U-Boot、内核、显示、触摸、摄像头、无线、GPU/VPU/NPU、CAN、风扇等 bring-up。
3. 评估是否移植泰山派专属 U-Boot 配置。
4. 补充 Ubuntu gnome 与 Debian 构建验证。
5. 评估 Android 侧板级配置（需 RK3588 Android SDK 或 Android 16 SSI + Android 14 SDK）。
6. 逐步把 DTS/U-Boot/Buildroot 板级支持 upstream。

## 7. 许可证与第三方组件

- 本仓库当前只有 README；**尚未添加项目 LICENSE**。板级代码发布前需要确认泰山派 DTS/板级配置、Ubuntu 脚本等文件（其中部分文件头标注 LCKFB 版权，部分没有独立许可证声明）的授权。
- 计划：内核 DTS、内核/U-Boot 配置按上游 **GPL-2.0 / GPL-2.0+** 许可；Buildroot 配置按其原许可；文档可采用 CC-BY-4.0；自研脚本的许可另行确认。
- ATK/Rockchip 的 SDK、工具、`rkbin`、libmali（ARM EULA）、rknpu2/rknn 等第三方组件不随本仓库发布，使用与再分发请遵守各自许可。
- 使用测试密钥、默认开发凭据的镜像仅用于开发调试，不应作为量产固件分发。
- 这不是 ATK 或 Rockchip 的官方发布，也不代表其认可。

## 8. 参考

- Linux 6.12 板级适配记录（内部开发文档，后续整理为公开 docs）
- 构建结果：Ubuntu server 与 Buildroot 两套 update.img 已生成，硬件验证待进行
- 上游：Rockchip Linux 6.12 BSP、ATK DLRK3572 Linux 6.12 SDK、TaishanPi-4M-Linux 6.1 SDK
