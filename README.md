# TaishanPi 4M (RK3588) Linux 6.12 Board Support

Linux 6.12 board-support port for **TaishanPi 4M / TSPI-4M (RK3588)**, based on the **ATK DLRK3572 Linux 6.12 SDK**.

> **English summary:** Board-support port for TaishanPi 4M (RK3588) on the ATK DLRK3572 Linux 6.12 SDK. Kernel 6.12.81, Buildroot 2026.02.3 and Ubuntu 24.04 server images have been built; the Ubuntu image has been flashed and booted on the board. RTL8852CE WiFi connectivity/Internet access and a 1 TB NVMe drive have been validated. Remaining peripheral bring-up and the public source/license packaging are still in progress.

> **当前仓库状态：** 本仓库当前提交的是项目说明（README）；板级源码（内核 DTS/defconfig、Buildroot 配置与 overlay、Ubuntu 集成补丁）和 LICENSE 正在整理/确认版权与许可，随后补充。本仓库**不包含** ATK/Rockchip 的完整 SDK、预编译二进制、厂商工具或文档。

## 1. 项目简介

本项目把泰山派 4M（TSPI-4M，RK3588）的板级配置从 6.1 Linux SDK 迁移到 Rockchip Linux 6.12 BSP，目标是在 Linux 6.12 内核上建立可重复构建的 **Buildroot** 和 **Ubuntu 24.04** 系统镜像。

- 目标板：泰山派 4M / TSPI-4M（RK3588）
- 内核：Linux **6.12.81**，板级设备树 `tspi-4m`
- U-Boot：**2025.04**（当前使用通用 `rk3588_defconfig`）
- Buildroot：**2026.02.3**
- Ubuntu：**24.04 LTS**（server）
- 无线：M.2 E-Key **RTL8852CE**（PCIe WiFi 6E）
- NVMe：M.2 M-Key，当前验证盘为 Micron 1 TB NVMe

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
| 内核 6.12.81 + `tspi-4m` DTS | ✅ 已适配并编译通过；已上板运行 |
| 内核板级 defconfig（`tspi_4m_defconfig`） | ✅ 已移植并验证（GT9XX、GC8613、CAN/CANFD、PPP、QMI_WWAN、PWM fan、LED trigger、netfilter、Mali 等）；已加入 RTW89/8852CE；已移除 Broadcom `bcmdhd` 板级选择 |
| kernel-modules / linux-headers | ✅ 已生成（模块目录 `6.12.81`，arm64 headers deb）；已额外生成 rtw89 模块 |
| U-Boot 2025.04 | ⚠️ 通用 `rk3588_defconfig` 编译通过，并能启动 Ubuntu；泰山派专属 U-Boot defconfig/DTS 尚未移植，U-Boot 阶段日志未抓取 |
| Buildroot rootfs | ✅ `tspi_4m_defconfig` + 板级 overlay 构建成功（rootfs 约 1.3G）；未上板验证 |
| recovery | ✅ 使用 6.12 `rockchip/ota/recovery.config`（updateEngine）构建成功（recovery.img 约 57M） |
| Buildroot firmware / update.img | ✅ 打包成功（update.img 约 1.5G）；未上板验证 |
| Ubuntu 24.04 server rootfs | ✅ 构建成功（rootfs 约 2.7G）；含内核模块、linux-headers、apt 缓存 |
| Ubuntu firmware / update.img | ✅ 打包成功（update.img 约 2.9G）；已烧录并启动 |
| 镜像内容检查 | ✅ 已用 debugfs 检查 hostname、模块目录、headers、用户等 |

已构建的镜像集：

- Ubuntu 24.04 server（默认）：rootfs 2.7G，update.img 2.9G
- Buildroot：rootfs 1.3G，update.img 1.5G

> **注意：** 当前已构建的两份 `update.img` 是在本次 WiFi/NVMe/内核配置调整之前打包的，不包含最新的 RTL8852CE 驱动、固件和 `bcmdhd` 清理。当前运行中的 Ubuntu 系统已手工更新相应模块和固件；如需可烧录镜像，需要重新构建 rootfs 和 update.img。

镜像没有提交到本仓库；板级源码和镜像发布方式将在许可证确认后整理。

### 3.2 已上板验证（Ubuntu 24.04.5 + Linux 6.12.81）

- **系统启动**：已通过 RKDevTool/`upgrade_tool` 烧录 Ubuntu 镜像并启动；`/etc/os-release` 为 Ubuntu 24.04.5 LTS，hostname 为 `TSPI-4M-ubuntu24`，设备树模型为 `TSPI-4M Board`
- **ADB**：adb 设备可连接，`adb shell` 获得 root；systemd 无 failed unit
- **基础设备**：
  - `/dev/dri/card0`、`card1`、`renderD128/129` 已出现
  - `/dev/video-dec0`、`/dev/video-enc0` 已出现
  - 8 核 CPU，约 15 GiB 可用内存
- **WiFi（RTL8852CE）**：
  - PCI 设备 `0002:21:00.0`，Realtek RTL8852CE，PCIe Gen2 x1，链路正常
  - 驱动 `rtw89_8852ce` 已加载；固件 `rtw8852c_fw-1.bin` 加载成功（版本 `0.27.122.0`）
  - 能扫描到附近 AP；`rfkill` 已无 hardware block
  - 使用了一个板级 workaround：`rtw89_core.ignore_hw_rfkill=1`（见“已知技术要点”）
  - 已成功关联 WPA2 热点，DHCP 获取地址、DNS 解析和外网 HTTPS 访问均正常；主接口固定为 `wlan0`，重启后自动连接验证通过
  - P2P 接口 `p2p0` 设为 unmanaged 且保持 down，不再抢占主接口；systemd `.link` 文件固定 `wlan0`/`p2p0` 命名，NetworkManager 只使用 `wlan0`
- **NVMe**：
  - 1 TB Micron NVMe（`MTFDHBM1T0TDP`）已识别，PCIe 3.0 x4
  - 分区：16M Microsoft reserved + 约 954G NTFS（卷标“新加卷”）
  - **只读挂载并读取成功**；读写挂载被内核拒绝，原因见“已知技术要点”
- **串口**：当前未接 USB-TTL，因此没有抓到 U-Boot/内核早期串口日志
- **原有 Android**：上板前板子运行 Android 14 userdebug；在烧录 Linux 前已在开发机备份 GPT、`boot`、`recovery`、`super`、`dtbo`、`vbmeta`、`uboot`、`trust`、`security`、`metadata` 等分区（`userdata` 未做完整 raw 备份）。备份不在本仓库中

尚未完整验证的外设：HDMI/DP/MIPI 显示、触摸、音频、MIPI 摄像头、以太网、CAN、风扇、NPU/GPU/VPU 的功能性测试，以及 WiFi 实际连接。摄像头相关的 `rkcif` 日志中有 sensor 未连接的告警（当前未接摄像头）。

### 3.3 尚未完成

| 项目 | 状态 |
|---|---|
| 硬件上板验证 | ⏳ 已开始：Ubuntu 启动、ADB、WiFi 扫描与实际上网、NVMe 只读已通过；显示/触摸/摄像头/以太网/CAN/风扇/音频、NVMe 读写仍待验证 |
| U-Boot 泰山派专属配置 | ⚠️ 未移植；通用配置已能启动 Ubuntu；串口日志未抓取 |
| Ubuntu 桌面（gnome） | ⏳ 构建脚本/defconfig 已准备，尚未整编 |
| Debian | ⏳ 板级 defconfig 已准备，尚未整编 |
| Android | ❌ 不在本仓库当前范围；需要 RK3588 的 Android SDK（公开资料指向 Android 16 SSI + Android 14 SDK/GRF，或厂商 Android 16 SDK）；ATK RK3572 Android 16 归档不含 `rk/device/rockchip/rk3588` 项目 |
| 开源发布 | ⏳ 当前仓库仅 README；板级 overlay 和 LICENSE 待版权/许可确认后提交 |
| 镜像重新打包 | ⏳ 最新 rtw89 驱动/固件和 `bcmdhd` 清理尚未打包进已有 `update.img` |

**完成度口径：** 按“Linux 6.12 内核 + Buildroot/Ubuntu 系统镜像”的编译打包链路计算已完成；硬件 bring-up 已开始但尚未完成，不能把“编译成功”或“能启动”当成所有外设已适配。

## 4. 已知技术要点

- 基础 BSP 用的是 6.12 Rockchip Linux；6.1 的板级 DTS 做了 PHY 节点/标签适配（如 `usbdp_phyN_dp` 子节点移除、HDPTX 标签变更）。
- 6.12 的 recovery 必须使用 `buildroot/configs/rockchip/ota/recovery.config`（updateEngine）。6.1 的 `base/recovery.config` 会启用 `RKUPDATE`，而 6.12 SDK 没有 `external/rkupdate`，会导致 recovery 构建失败。
- Ubuntu 构建系统来自 6.1 泰山派 SDK，已适配 6.12 构建脚本：原生 aarch64 主机跳过 QEMU 注册、apt 下载缓存复用、内核模块和 linux-headers 安装进 Ubuntu rootfs、默认账号首次登录强制改密。
- 6.12 SDK 缺少的 `base/recovery.config` 不要自行从 6.1 复制；另有 `external/rkupdate` 缺失时也不要启用 RKUPDATE。
- 默认账号（开发用）：Ubuntu `lckfb/lckfb`、`root/root`；首次交互登录强制改密。串口自动登录会绕过密码校验。镜像使用测试密钥、未做量产签名，**不要直接用于量产**。
- **RTL8852CE WiFi**：
  - 板级内核配置启用 `CONFIG_RTW89=m`、`CONFIG_RTW89_8852CE=m`；生成 `rtw89_core`、`rtw89_pci`、`rtw89_8852c`、`rtw89_8852ce` 模块。
  - 固件使用较新的上游 `rtw89/rtw8852c_fw-1.bin`、`rtw8852c_fw-2.bin`、`rtw8852c_fw.bin`；Ubuntu 自带的 2024 版固件会出现 `parse fw header fail`。
  - 主线的 `rtw89` 驱动在当前板子上读到 hardware RFKILL blocked；而板级 DTS 的 `wireless-wlan` 节点只有 `wifi_chip_type`，没有 WiFi 电源/复位/射频 GPIO。当前采用 **板级 workaround**：在 `rtw89_core` 增加 `ignore_hw_rfkill` 参数，并通过 `/etc/modprobe.d/rtw89.conf` 设置 `ignore_hw_rfkill=1`。这不是上游标准修复，后续应根据原理图确认 W_DISABLE/射频控制 GPIO，再改成正确的 DTS/GPIO 方案。
  - 板级配置中已移除 `CONFIG_BCMDHD_PCIE=y` 并显式 `# CONFIG_BCMDHD is not set`，后续内核构建不再选择 Broadcom `bcmdhd`。当前板子上运行的内核镜像仍是此前构建的版本；重新构建并更新内核/镜像后该清理才会完全生效。
  - 蓝牙侧 `hci0` 已识别，但缺少 `rtl_bt/rtl8852cu_fw*.bin`，蓝牙尚未工作（本次只处理 WiFi）。
- **WiFi 接口命名与 NetworkManager**：
  - 当前系统会同时出现物理接口和 P2P 接口（`p2p0`），二者在 udev 可预测命名下可能竞争 `wlP2p33s0`（`wl` + PCI domain 2 + bus 33 + slot 0）名称，导致 NetworkManager 误用 P2P 接口。当前用 systemd `.link` 文件固定物理接口为 `wlan0`、P2P 接口为 `p2p0`。
  - NetworkManager 1.46 不支持 `wifi.p2p-disabled` 配置项；当前在 `/etc/NetworkManager/conf.d/` 中使用 `[keyfile] unmanaged-devices=interface-name:p2p0`，让主接口 `wlan0` 正常连接。
  - 该方案在重启后验证通过：`wlan0` 自动连接，`p2p0` 为 unmanaged/down，Internet 访问正常。
- **NVMe**：
  - 盘上 NTFS 卷带有 dirty 标志，内核提示 `volume is dirty and "force" flag is not set`，拒绝读写挂载；只读挂载可正常读取
  - 没有 `hiberfil.sys`，存在约 45G 的 `pagefile.sys`
  - 未强制挂载、未写入数据；需在 Windows 上跑 `chkdsk` 清脏标志后再做读写测试，或在确认数据风险后使用 `force`
- 当前没有抓到 U-Boot/内核早期串口日志；若要做底层调试，需要接 USB-TTL 到 debug UART（1500000 8N1）。

## 5. 使用说明

> 以下命令是开发树中已经验证的流程；需要先有 ATK DLRK3572 Linux 6.12 SDK 基础树，并应用本项目的板级 overlay（当前仓库尚未包含 overlay，见上方“仓库状态”）。部分上板后的临时修改（见第 3、4 节）尚未打包进现有镜像。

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

- 工具：RKDevTool（Windows）或 `upgrade_tool`（Linux）
- 板子进入 Loader/MaskROM 模式，选择“升级固件”，使用对应镜像集的 `update.img`。
- 串口：**1500000 8N1**（`ttyFIQ0`）。
- 内核/设备树：确认启动日志中的 Linux 版本为 6.12.81、model 与 `tspi-4m` 匹配。

### 5.5 当前 Ubuntu 上的 WiFi 验证

当前运行的 Ubuntu 系统已手工安装 RTL8852CE 驱动模块、较新固件和 modprobe 配置；主 WiFi 接口已固定为 `wlan0`，P2P 接口 `p2p0` 不再由 NetworkManager 管理。验证方式：

```bash
nmcli device status
nmcli device wifi list
```

如果重新构建镜像，板级 defconfig 和 Ubuntu overlay 已包含相应内核配置、固件与 modprobe 配置。

## 6. Roadmap

1. 补充板级源码 overlay 与 LICENSE（待版权/许可确认）。
2. 完成硬件 bring-up：显示/触摸/摄像头/音频/以太网/CAN/风扇，NVMe 读写（先处理 NTFS dirty），以及带串口的 U-Boot/内核日志。
3. 评估是否移植泰山派专属 U-Boot 配置。
4. 用最新的 RTL8852CE 支持、固件和 `bcmdhd` 清理重新构建 Ubuntu/Buildroot 镜像，并重新烧录验证。
5. 补充 Ubuntu gnome 与 Debian 构建验证。
6. 评估 Android 侧板级配置（需 RK3588 Android SDK 或 Android 16 SSI + Android 14 SDK）。
7. 逐步把 DTS/U-Boot/Buildroot 板级支持 upstream。

## 7. 许可证与第三方组件

- 本仓库当前只有 README；**尚未添加项目 LICENSE**。板级代码发布前需要确认泰山派 DTS/板级配置、Ubuntu 脚本等文件（其中部分文件头标注 LCKFB 版权，部分没有独立许可证声明）的授权。
- 计划：内核 DTS、内核/U-Boot 配置按上游 **GPL-2.0 / GPL-2.0+** 许可；Buildroot 配置按其原许可；文档可采用 CC-BY-4.0；自研脚本的许可另行确认。
- RTL8852CE 固件来自 Linux firmware 上游，使用与再分发遵循其自身许可；本仓库不包含固件二进制。
- ATK/Rockchip 的 SDK、工具、`rkbin`、libmali（ARM EULA）、rknpu2/rknn 等第三方组件不随本仓库发布，使用与再分发请遵守各自许可。
- 使用测试密钥、默认开发凭据的镜像仅用于开发调试，不应作为量产固件分发。
- 这不是 ATK 或 Rockchip 的官方发布，也不代表其认可。

## 8. 参考

- Linux 6.12 板级适配记录（内部开发文档，后续整理为公开 docs）
- 构建结果：Ubuntu server 与 Buildroot 两套 update.img 已生成；Ubuntu 已烧录并启动，硬件验证仍在进行
- 上游：Rockchip Linux 6.12 BSP、ATK DLRK3572 Linux 6.12 SDK、TaishanPi-4M-Linux 6.1 SDK
