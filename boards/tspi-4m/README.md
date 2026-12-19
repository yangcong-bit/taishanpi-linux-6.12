# TaishanPi 4M (RK3588) Linux 6.12 Board Support

Linux 6.12 board-support port for **TaishanPi 4M / TSPI-4M (RK3588)**, based on the **ATK DLRK3572 Linux 6.12 SDK**.

> **English summary:** Board-support port for TaishanPi 4M (RK3588) on the ATK DLRK3572 Linux 6.12 SDK. Kernel 6.12.81, Buildroot 2026.02.3 and Ubuntu 24.04 server images have been built; the Ubuntu image has been flashed and booted on the board. RTL8852CE WiFi connectivity/Internet access (a boot-time SER `0xffffff92` still occurs; unresolved), Bluetooth (RTL8852CU) firmware loading, a 1 TB NTFS NVMe drive (read/write after clearing the dirty flag with `ntfsfix`), dual-GbE port-to-port loopback throughput (about 941 Mbit/s in each direction) and a USB 3.0 SuperSpeed SSD (about 425 MB/s sequential read) have been validated. A TSPI-4M U-Boot board port covering the RK806/RK860 power tree, eMMC/SD, dual RTL8211F Ethernet, HYM8563 RTC and USB host/OTG has also been built, flashed and validated; U-Boot now uses its own board DTB with `CONFIG_DM_KERNEL_DTB` disabled and boots the board to Linux. This repository now contains the board-level configuration and port extras; LCKFB scripts and the Buildroot rootfs overlay are intentionally not redistributed. Remaining peripheral bring-up is still in progress.

> **当前仓库状态：** 本仓库包含 TSPI-4M 的板级配置（含 U-Boot DTS/defconfig、内核 DTS/defconfig、Buildroot 与设备板级配置）、移植补丁和 RTL8852CE/RTL8852CU 相关 extras。根据 LCKFB 的许可范围，**LCKFB 的 Ubuntu/构建脚本、SDK 工具、Buildroot rootfs overlay 等非板级脚本文件不包含在本仓库中**，需从 LCKFB 泰山派 6.1 SDK 获取。ATK/Rockchip 的完整 SDK 也不包含在仓库中。

> **2026-12-19 当前架构状态：** 已通过 cache-only + overlayfs 架构完成 4M 完整构建，
> 发布包已导出并通过 SHA256SUMS 校验；本次新构建尚未重新烧录验证。

## 1. 项目简介

本项目把泰山派 4M（TSPI-4M，RK3588）的板级配置从 6.1 Linux SDK 迁移到 Rockchip Linux 6.12 BSP，目标是在 Linux 6.12 内核上建立可重复构建的 **Buildroot** 和 **Ubuntu 24.04** 系统镜像。

- 目标板：泰山派 4M / TSPI-4M（RK3588）
- 内核：Linux **6.12.81**，板级设备树 `tspi-4m`
- U-Boot：**2025.04**（TSPI-4M 板级 DTS/defconfig，RK806/RK860 电源、eMMC/SD、双网口、RTC、USB host/OTG；`CONFIG_DM_KERNEL_DTB` 关闭；已烧写并验证启动）
- Buildroot：**2026.02.3**
- Ubuntu：**24.04 LTS**（server）
- 无线：M.2 E-Key **RTL8852CE**（PCIe WiFi 6E）
- 蓝牙：同模块的 **RTL8852CU**（USB，Realtek）
- NVMe：M.2 M-Key，当前验证盘为 Micron 1 TB NVMe

## 2. SDK 来源与版本

本项目的**基础 SDK** 来自 **ATK（正点原子）的 RK3572 Linux 6.12 SDK 归档包**，而不是一份官方泰山派 6.12 SDK：

**SDK 获取/产品资料页：** [正点原子 RK3572 开发板](https://www.openedv.com/docs/boards/arm-linux/RK3572.html)（页面内提供 SDK 包下载入口）。

| 项目 | 来源 / 版本 |
|---|---|
| 基础 SDK 归档 | `atk_dlrk3572_linux6.12_sdk_release_v1.0.0.tar.gz`（ATK DLRK3572 Linux 6.12 SDK） |
| Rockchip Linux 6.12 BSP | `rockchip_linux6.12_release_v1.0.1_20260920` |
| Linux 内核 | 6.12.81 |
| U-Boot | 2025.04 |
| Buildroot | 2026.02.3 |
| 板级配置来源 | TaishanPi-4M-Linux **6.1** SDK（DTS、内核 defconfig 板级项、Buildroot 配置、设备 defconfig）；U-Boot 板级配置为本项目新增 |

> 基础 SDK 名称中的 “RK3572” 是 ATK 该 SDK 包的命名；本项目目标 SoC 是 RK3588。实际使用的是其中 Rockchip Linux 6.12 BSP 的 RK3588 支持，并叠加泰山派 4M 的板级配置。

**本仓库不包含**以上基础 SDK 的完整源码、文档、预编译工具链、`rkbin`、libmali、rknpu2/rknn 或 ATK/Rockchip 的专有二进制。使用本项目需要从 ATK/Rockchip 的正式渠道获取对应 BSP，并遵守其许可。

## 3. 仓库内容

### 3.1 包含

```text
u-boot/dts/upstream/src/arm64/rockchip/rk3588-tspi-4m.dts
u-boot/dts/upstream/src/arm64/rockchip/rk3588-tspi-4m-rk806.dtsi
u-boot/arch/arm/dts/rk3588-tspi-4m-u-boot.dtsi
u-boot/configs/tspi_4m_defconfig
kernel/arch/arm64/boot/dts/rockchip/tspi-4m*.dts*
kernel/arch/arm64/configs/tspi_4m_defconfig
buildroot/configs/tspi_4m_defconfig
buildroot/configs/rockchip_tspi_4m_recovery_defconfig
device/rockchip/rk3588/tspi_4M_*_defconfig
device/rockchip/.chips/rk3588/tspi_4M_*_defconfig
extras/kernel/0001-arm64-dts-rockchip-add-tspi-4m-dtb.patch
extras/kernel/rtw89-ignore-hw-rfkill.patch
extras/network/10-tspi-wifi-main.link
extras/network/11-tspi-wifi-p2p.link
extras/network/99-disable-wifi-p2p.conf
extras/network/rtw89.conf
extras/firmware/rtw89/rtw8852c_fw-1.bin
extras/firmware/rtw89/rtw8852c_fw-2.bin
extras/firmware/rtw89/rtw8852c_fw.bin
extras/firmware/rtl_bt/rtl8852cu_fw.bin
extras/firmware/rtl_bt/rtl8852cu_fw_v2.bin
extras/firmware/rtl_bt/rtl8852cu_config.bin
extras/firmware/rtl_bt/rtl8761bu_config.bin
docs/LCKFB_ROOTFS_OVERLAY.md
```

- **板级配置**：泰山派 4M U-Boot 电源/存储/外设板级 DTS/defconfig、内核 DTS/defconfig、Buildroot 板级配置和设备板级 defconfig。U-Boot 的构建与烧写说明见 [u-boot/README.md](u-boot/README.md)。
- **集成补丁**：内核 DTS Makefile 的 `tspi-4m.dtb` 构建入口，以及 RTL8852CE 的板级 workaround。
- **extras**：RTL8852CE/RTL8852CU 固件、udev `.link`、NetworkManager 和 modprobe 配置。详细说明见 [extras/README.md](extras/README.md)。
- **许可证文件**：见 [LICENSE](../../LICENSE)、[NOTICE](../../NOTICE) 和 [LICENSES/](../../LICENSES/)。

### 3.2 明确不包含（按 LCKFB 的许可范围）

- **LCKFB 的脚本和其他非板级文件**，包括：
  - `ubuntu/` 下的构建脚本（如 `chroot-script.sh`、`mk-rootfs.sh`、`post-build.sh` 等）
  - `build.sh`、设备构建脚本、SDK 中的其他工具脚本
  - `buildroot/board/rockchip/rk3588/tspi-4m/` 下的 rootfs overlay，包括 `cam-preview`、`weston-player`、`S46ec20`、`ppp/peers/ec20`、`ppp/ip-up`
  - `ubuntu/overlay/etc/update-motd.d/00-tspi`
  - LCKFB 的其他工具、文档、预编译二进制、镜像和厂商固件
- ATK/Rockchip 的完整 SDK、除 `extras/firmware/` 中列出的 Realtek WiFi/Bluetooth 固件之外的厂商固件、测试密钥和预编译工具。
- 上述 Buildroot overlay 只用于 Buildroot 镜像的摄像头预览、Weston 播放和 EC20 4G 功能；它不属于内核/板级启动配置。源包中未发现明确的版权、许可证或再分发授权声明，因此这些文件未收录到仓库，公开仓库的 `buildroot/configs/tspi_4m_defconfig` 也已移除 `BR2_ROOTFS_OVERLAY+="board/rockchip/rk3588/tspi-4m"` 这一行。Buildroot rootfs 目标默认不带这些用户态功能；如需恢复，请从 LCKFB 6.1 SDK 获取 overlay 后自行恢复该行。详见 [docs/LCKFB_ROOTFS_OVERLAY.md](docs/LCKFB_ROOTFS_OVERLAY.md)。

> LCKFB 已确认可以公开板级配置；脚本等文件不在该许可范围内，因此这里只说明它们的来源，不复制其内容。

## 4. 适配情况与完成度

### 4.1 已验证（构建与镜像层面）

| 部分 | 状态 |
|---|---|
| 内核 6.12.81 + `tspi-4m` DTS | ✅ 已适配并编译通过；已上板运行 |
| 内核板级 defconfig（`tspi_4m_defconfig`） | ✅ 已移植并验证（GT9XX、GC8613、CAN/CANFD、PPP、QMI_WWAN、PWM fan、LED trigger、netfilter、Mali 等）；已加入 RTW89/8852CE；已移除 Broadcom `bcmdhd` 板级选择 |
| kernel-modules / linux-headers | ✅ 已生成（模块目录 `6.12.81`，arm64 headers deb）；已额外生成 rtw89 模块 |
| U-Boot 2025.04 | ✅ TSPI-4M 板级 U-Boot（RK806/RK860 电源、eMMC/SD、双 RTL8211F、HYM8563 RTC、USB host/OTG）已构建并烧写；`CONFIG_DM_KERNEL_DTB` 与 `CONFIG_OF_DTB_PROPS_REMOVE` 关闭，控制 DTB 的全部 pcfg pinconf 节点已保留；镜像 SHA256 `949921c1ac568b8c800a077d7d91bcb2b85fa7354b46496af96779b41cca8801`，eMMC 回读一致，冷启动及重启均进入 Ubuntu 6.12.81（ADB 验证）；最终版串口启动日志已抓取，RK860 电压读取、RK806 SPI2 ID、eMMC HS400ES、网口 eth0/eth1 均正常，Linux 启动到登录提示；仅保留 RK860 可选 GPIO 和无 VOLUMEUP 按键的非致命提示 |
| Buildroot rootfs | ✅ `tspi_4m_defconfig` + LCKFB 板级 overlay 构建成功（rootfs 约 1.3G）；overlay 不随本仓库发布，公开配置已不再引用该 overlay |
| recovery | ✅ 使用 6.12 `rockchip/ota/recovery.config`（updateEngine）构建成功（recovery.img 约 57M） |
| Buildroot firmware / update.img | ✅ 打包成功（update.img 约 1.5G）；未上板验证 |
| Ubuntu 24.04 server rootfs | ✅ 构建成功（rootfs 约 2.7G）；含内核模块、linux-headers、apt 缓存 |
| Ubuntu firmware / update.img | ✅ 打包成功（update.img 约 2.9G）；已烧录并启动 |
| 镜像内容检查 | ✅ 已用 debugfs 检查 hostname、模块目录、headers、用户等 |

已构建的镜像集：

- Ubuntu 24.04 server（默认）：rootfs 2.7G，update.img 2.9G
- Buildroot：rootfs 1.3G，update.img 1.5G

> **注意：** 当前已构建的两份 `update.img` 是在 WiFi/蓝牙/NVMe/内核配置调整之前打包的，不包含最新的 RTL8852CE 驱动、回退后的 fw-2、RTL8852CU 蓝牙固件、网络配置和 `bcmdhd` 清理。当前运行中的 Ubuntu 系统已手工更新相应模块和配置；如需可烧录镜像，需要重新构建 rootfs 和 update.img。

镜像没有提交到本仓库。

### 4.2 已上板验证（Ubuntu 24.04.5 + Linux 6.12.81）

- **系统启动**：已烧录 Ubuntu 镜像并启动；`/etc/os-release` 为 Ubuntu 24.04.5 LTS，hostname 为 `TSPI-4M-ubuntu24`，设备树模型为 `TSPI-4M Board`
- **ADB**：adb 设备可连接，`adb shell` 获得 root；systemd 无 failed unit
- **基础设备**：
  - `/dev/dri/card0`、`card1`、`renderD128/129` 已出现
  - `/dev/video-dec0`、`/dev/video-enc0` 已出现
  - 8 核 CPU，约 15 GiB 可用内存
- **WiFi（RTL8852CE）**：
  - PCI 设备 `0002:21:00.0`，Realtek RTL8852CE，PCIe Gen2 x1，链路正常
  - 驱动 `rtw89_8852ce` 已加载；固件 `rtw8852c_fw-1.bin` 加载成功（版本 `0.27.122.0`）
  - 最新 `rtw8852c_fw-2.bin` 在启动时会触发 SER `0xffffff92`；回退到 linux-firmware 2026-10-19 的 fw-2 后，重启 1 分钟后 `SER catches error` 和 `Polling FW err status fail` 计数均为 0，WiFi 正常连接
  - `rfkill` 已无 hardware block；已成功关联 WPA2 热点，DHCP、DNS 和外网 HTTPS 访问正常
  - 主接口固定为 `wlan0`，重启后自动连接验证通过
  - P2P 接口 `p2p0` 设为 unmanaged 且保持 down，不再抢占主接口
  - 当前热点链路为 2.4GHz / 20MHz / HE 2x2，PHY 速率约 RX 258 Mbit/s、TX 219 Mbit/s；本地 iperf3（PC 侧 WSL 客户端，板子作服务端）实测单流 PC→板约 66.5 Mbit/s、板→PC 约 80.8 Mbit/s，4 流聚合约 71.6 / 84.9 Mbit/s。当前限速主要在 2.4GHz 热点侧，PC 热点支持 5GHz 时可改 5GHz 复测
- **Bluetooth（RTL8852CU）**：
  - 安装 `rtl8852cu_fw_v2.bin`、`rtl8852cu_fw.bin` 和 `rtl8852cu_config.bin`（上游是指向 `rtl8761bu_config.bin` 的 symlink）到 `/lib/firmware/rtl_bt/` 后，`btusb` 固件加载成功
  - `hci0` 为 `UP RUNNING`，HCI 5.3，固件版本 `0x040d7225`，BD_ADDR `AC:F2:3C:65:0C:08`；`bluetooth.service` 为 active
  - 重启后固件自动加载，验证通过
- **双千兆以太网**：
  - `end0`、`end1` 分别使用 RK3588 GMAC + RTL8211F PHY，当前协商为 1Gbps/Full；一根网线直连两口时两个口同时 link up
  - 测速时临时把两口分别放入两个 network namespace，避免同主机上的两个 IP 走本机 local 路由，使流量真正经过网线；iperf3 两个方向均约 941 Mbit/s（sender 942 Mbit/s），0 重传，接口错误/丢包计数器为 0
  - 测速后已恢复 NetworkManager 管理；当前两口仍是直连回环、没有 DHCP 服务器，所以显示 connecting (getting IP configuration) 属正常
- **NVMe**：
  - 1 TB Micron NVMe（`MTFDHBM1T0TDP`）已识别，PCIe 3.0 x4
  - 分区：16M Microsoft reserved + 约 954G NTFS（卷标“新加卷”）
  - 已用 `ntfsfix -d /dev/nvme0n1p2` 清除 NTFS dirty 标志；`ntfs3` **读写挂载成功**，测试文件写入、读取、删除均正常
  - PCIe 链路为 Gen3 x4（8 GT/s x4）；fio 文件级测速（NTFS3，`direct=1`，QD32）：4G 顺序写约 1720 MiB/s、顺序读约 1903 MiB/s；4K 随机读约 186k IOPS / 728 MiB/s，4K 随机写约 158k IOPS / 617 MiB/s
- **USB 接口 / 固态 U 盘**：
  - 两个 USB 3.0 口都识别到 SMI SM2320G 主控的 JHK TAS20-128GB，协商 SuperSpeed 5Gbps（5000M），使用 UAS 驱动
  - 第一个口（Bus 002，xhci-hcd.6）fio 文件级测速（ext4，8G 文件，1M block，QD32，`direct=1`）：顺序读约 **406 MiB/s（425 MB/s）**；顺序写平均约 **232 MiB/s**，写入前段约 390 MiB/s，约 3.5–4G 后 SLC cache 用尽降到约 175–185 MiB/s
  - 换到第二个 USB 3.0 口（Bus 004，xhci-hcd.7）复测：仍为 5000M/UAS；顺序读约 **399 MiB/s（418 MB/s）**，顺序写平均约 **230 MiB/s**，前段约 381–384 MiB/s、后段约 177–185 MiB/s，与第一个口基本一致
  - 两个口的顺序读已接近 USB 3.0 5Gbps/UAS 的实际接口上限；持续写入速度受 U 盘自身 SLC cache/主控限制
  - 换到 USB 2.0 口（Bus 007 的 7-1.3，480M，回退到 usb-storage 而非 UAS）复测（2G 文件）：顺序写约 30.3 MiB/s（31.8 MB/s），顺序读约 33.1 MiB/s（34.8 MB/s），符合 USB 2.0 High-Speed 的正常水平
  - 再换到同一 USB 2.0 Hub 的另一个口（7-1.4，480M/usb-storage）复测：顺序写约 31.7 MiB/s（33.2 MB/s），顺序读约 33.2 MiB/s（34.9 MB/s），与第一个 USB 2.0 口基本一致
  - 测试文件已删除，U 盘已卸载，恢复为测试前状态
- **串口**：已通过 CH340 USB-TTL（1500000 8N1）抓到切换 TSPI U-Boot 之前的通用 U-Boot 启动日志、修复前版本的 `download` 循环日志，以及最终 pcfg 修复版的完整 U-Boot→Linux 启动日志 `boot-serial-final-pcfgfix.log`；最终版中 RK860 I2C 电压读取、RK806 SPI2 ID、eMMC HS400ES、eth0/eth1 均正常，Linux 启动到登录提示。日志均未提交到仓库
- **原有 Android**：上板前板子运行 Android 14 userdebug；在烧录 Linux 前已在开发机备份 GPT、`boot`、`recovery`、`super`、`dtbo`、`vbmeta`、`uboot`、`trust`、`security`、`metadata` 等分区（`userdata` 未做完整 raw 备份）。备份不在本仓库中

尚未完整验证的外设：HDMI/DP/MIPI 显示、触摸、音频、MIPI 摄像头、CAN、风扇、NPU/GPU/VPU 的功能性测试；双网口外接交换机/路由器的 DHCP 和网络连通性也待验证。摄像头相关的 `rkcif` 日志中有 sensor 未连接的告警（当前未接摄像头）。

### 4.3 尚未完成

| 项目 | 状态 |
|---|---|
| 硬件上板验证 | ⏳ 已开始：Ubuntu 启动、ADB、WiFi 实际上网、NVMe 读写、双网口回环已通过；显示/触摸/摄像头/CAN/风扇/音频、双网口外接交换机/路由器仍待验证 |
| LCKFB 脚本 / Buildroot overlay | ⛔ 按 LCKFB 许可边界不随本仓库发布；需从 LCKFB 6.1 SDK 获取 |
| Ubuntu 桌面（gnome） | ⏳ 构建脚本/defconfig 已准备，尚未整编 |
| Debian | ⏳ 板级 defconfig 已准备，尚未整编 |
| Android | ❌ 不在本仓库当前范围；需要 RK3588 的 Android SDK（公开资料指向 Android 16 SSI + Android 14 SDK/GRF，或厂商 Android 16 SDK）；ATK RK3572 Android 16 归档不含 `rk/device/rockchip/rk3588` 项目 |
| 镜像重新打包 | ⏳ 最新 rtw89 驱动、回退后的 fw-2、蓝牙固件、网络配置和 `bcmdhd` 清理尚未打包进已有 `update.img` |

**完成度口径：** 按“Linux 6.12 内核 + Buildroot/Ubuntu 系统镜像”的编译打包链路计算已完成；硬件 bring-up 已开始但尚未完成，不能把“编译成功”或“能启动”当成所有外设已适配。

## 5. 已知技术要点

- 基础 BSP 用的是 6.12 Rockchip Linux；6.1 的板级 DTS 做了 PHY 节点/标签适配（如 `usbdp_phyN_dp` 子节点移除、HDPTX 标签变更）。
- 6.12 的 recovery 必须使用 `buildroot/configs/rockchip/ota/recovery.config`（updateEngine）。6.1 的 `base/recovery.config` 会启用 `RKUPDATE`，而 6.12 SDK 没有 `external/rkupdate`，会导致 recovery 构建失败。
- Ubuntu 构建系统来自 6.1 泰山派 SDK；开发过程中对 LCKFB 的 6.1 Ubuntu 脚本做了 6.12 适配（原生 aarch64 主机跳过 QEMU 注册、apt 下载缓存复用、内核模块和 linux-headers 安装进 Ubuntu rootfs、默认账号首次登录强制改密、6.12 构建钩子等）。**这些脚本不在本仓库内**，需要从 LCKFB 6.1 SDK 获取并参照上述改动自行适配。
- 6.12 SDK 缺少的 `base/recovery.config` 不要自行从 6.1 复制；另有 `external/rkupdate` 缺失时也不要启用 RKUPDATE。
- 默认账号（开发用）：Ubuntu `lckfb/lckfb`、`root/root`；首次交互登录强制改密。串口自动登录会绕过密码校验。镜像使用测试密钥、未做量产签名，**不要直接用于量产**。
- **U-Boot**：2025.04，`RK_UBOOT_CFG="tspi_4m"`；TSPI 控制 DTS/overlay 已加入 RK806（SPI2，完整 regulator 树）、RK8602/3 CPU big/NPU 电源、固定电源轨、eMMC/SD、双 RTL8211F GMAC、HYM8563 RTC 和 USB host/OTG。`CONFIG_DM_KERNEL_DTB` 已关闭，并关闭 `CONFIG_OF_DTB_PROPS_REMOVE`；U-Boot 直接使用自身 DTB。控制 DTB 的 pinctrl 组和全部 pinconf（`pcfg_*`）节点已加 `bootph-all`；`fdtgrep` 不会仅因 phandle 引用而保留被引用的 pcfg 节点，缺少这些节点会导致 I2C0/SPI2 引脚配置无效、RK806 读 ID 失败并触发 `download` 启动循环。6.1 SDK 的 U-Boot 本身没有 TSPI DTS。显示/音频/摄像头/PCIe/WiFi/BT/Type-C PD 仍由 Linux 内核 DTB 管理，不属于 U-Boot 引导初始化范围。
- **RTL8852CE WiFi**：
  - 板级内核配置启用 `CONFIG_RTW89=m`、`CONFIG_RTW89_8852CE=m`；需要生成 `rtw89_core`、`rtw89_pci`、`rtw89_8852c`、`rtw89_8852ce` 模块。
  - 固件文件包含 `rtw89/rtw8852c_fw-1.bin`、`rtw8852c_fw.bin` 和 linux-firmware **2026-10-19** 的 `rtw8852c_fw-2.bin`。但当前 `rtw89_8852c` 驱动的 `RTW8852C_FW_FORMAT_MAX=1`，实际只会加载 `rtw8852c_fw-1.bin`，不会加载 `fw-2.bin`；2026-12-17 复测在冷启动和热重启后都仍出现一次 `Polling FW err status fail` / `SER catches error: 0xffffff92`，随后 WiFi 恢复并能联网。此前“回退 fw-2 后 SER 计数为 0”的结论与实际情况不符，SER 仍未解决。Ubuntu 自带的 2024 版固件会出现 `parse fw header fail`。
  - 主线的 `rtw89` 驱动在当前板子上读到 hardware RFKILL blocked；而板级 DTS 的 `wireless-wlan` 节点只有 `wifi_chip_type`，没有 WiFi 电源/复位/射频 GPIO。当前采用 **板级 workaround**：应用 `extras/kernel/rtw89-ignore-hw-rfkill.patch`，并通过 `/etc/modprobe.d/rtw89.conf` 设置 `ignore_hw_rfkill=1`。这不是上游标准修复，后续应根据原理图确认 W_DISABLE/射频控制 GPIO，再改成正确的 DTS/GPIO 方案。
  - 板级配置中已移除 `CONFIG_BCMDHD_PCIE=y` 并显式 `# CONFIG_BCMDHD is not set`，后续内核构建不再选择 Broadcom `bcmdhd`。当前板子上运行的内核镜像仍是此前构建的版本；重新构建并更新内核/镜像后该清理才会完全生效。
  - 蓝牙侧（RTL8852CU）已安装 `rtl8852cu_fw_v2.bin`、`rtl8852cu_fw.bin`、`rtl8852cu_config.bin`；`hci0` 固件加载成功，状态 `UP RUNNING`，HCI 5.3，`bluetooth.service` active；重启后自动生效。
- **WiFi 接口命名与 NetworkManager**：
  - 系统会同时出现物理接口和 P2P 接口（`p2p0`），二者在 udev 可预测命名下可能竞争 `wlP2p33s0`（`wl` + PCI domain 2 + bus 33 + slot 0）名称，导致 NetworkManager 误用 P2P 接口。`extras/network/` 中的 `.link` 文件固定物理接口为 `wlan0`、P2P 接口为 `p2p0`。
  - NetworkManager 1.46 不支持 `wifi.p2p-disabled` 配置项；`extras/network/99-disable-wifi-p2p.conf` 使用 `[keyfile] unmanaged-devices=interface-name:p2p0`，让主接口 `wlan0` 正常连接。
  - 该方案在重启后验证通过：`wlan0` 自动连接，`p2p0` 为 unmanaged/down，Internet 访问正常。
- **双千兆以太网**：
  - `end0`/`end1` 都是 RTL8211F PHY + RK3588 GMAC，1Gbps Full。两口用网线直连时，如果只在同一 network namespace 里给两口配 IP，目的地址是本机地址，流量会走 local 路由；要真正测网线，需要把两口放进两个 network namespace（本次临时配置 10.10.10.1/24 和 10.10.10.2/24），测完再移回并恢复 NetworkManager。
- **NVMe**：
  - 最初读写挂载被 ntfs3 拒绝，提示 `volume is dirty and "force" flag is not set`；只读挂载正常。
  - 没有 `hiberfil.sys`，存在约 45G 的 `pagefile.sys`。
  - 在板子上安装 `ntfs-3g` 后执行 `ntfsfix -d /dev/nvme0n1p2`，再用 `mount -t ntfs3 -o rw /dev/nvme0n1p2 /mnt/nvme` 挂载成功；写入、读取、删除测试文件均通过，全程未使用 `force`。
  - `ntfsfix` 只清 dirty 标志，不等同于完整 `chkdsk`；如果 Windows 侧存在真实文件系统损坏，仍建议在 Windows 上检查。当前 `/mnt/nvme` 是手工挂载，重启后不会自动挂载。
- 已通过 CH340 USB-TTL 抓到切换 TSPI U-Boot 之前的通用 U-Boot 启动日志、修复前版本的启动循环日志，以及最终 pcfg 修复版的完整 U-Boot→Linux 启动日志（`boot-serial-final-pcfgfix.log`）；最终版中 RK860/RK806、eMMC、双网口初始化正常，Linux 启动到登录提示；切换前的日志保存在 `boot-serial.log`，均未提交到仓库。

## 6. 使用说明

> 以下流程需要在 **ATK DLRK3572 Linux 6.12 SDK** 基础树上应用本仓库的板级配置，并从 **LCKFB 泰山派 6.1 SDK** 获取未包含在本仓库中的构建脚本和 Buildroot overlay。本仓库的板级配置不是一份完整 SDK。

### 6.1 准备基础树和缺失的 LCKFB 内容

- 获取 ATK DLRK3572 Linux 6.12 SDK 并按 ATK/Rockchip 的说明解压、初始化源码树。
- 获取 LCKFB 泰山派 4M Linux 6.1 SDK，从中取得 `ubuntu/` 构建脚本、`buildroot/board/rockchip/rk3588/tspi-4m/` overlay 以及 SDK 必需的其他脚本。不要把这些 LCKFB 脚本复制到本项目仓库。
- 推荐在原生 aarch64 的 Ubuntu 22.04/24.04 上构建；x86_64 主机也可使用，但需要对应跨架构工具和 QEMU binfmt。

### 6.2 应用本仓库的板级配置

在仓库根目录执行（`SDK_ROOT` 指向 ATK 6.12 SDK）：

```bash
cp -a u-boot/. "$SDK_ROOT/u-boot/"
cp -a kernel/. "$SDK_ROOT/kernel/"
cp -a buildroot/. "$SDK_ROOT/buildroot/"
cp -a device/. "$SDK_ROOT/device/"
```

- 板级 defconfig 中已包含 `RK_UBOOT_CFG="tspi_4m"`；确认或更新该值后，可用 `./build.sh uboot` 构建新的 TSPI-4M U-Boot。`u-boot/configs/tspi_4m_defconfig` 已设置 `# CONFIG_DM_KERNEL_DTB is not set` 和 `# CONFIG_OF_DTB_PROPS_REMOVE is not set`，因此 U-Boot 使用自身板级 DTB 且保留 `clock-names`、`pinctrl-0` 等属性；若希望恢复 Rockchip 默认的运行时内核 DTB 接管机制，可改回 `CONFIG_DM_KERNEL_DTB=y`。详细流程和烧写注意事项见 [u-boot/README.md](u-boot/README.md)。
- `device/rockchip/rk3588/` 和 `device/rockchip/.chips/rk3588/` 下都包含板级 defconfig；后者用于 SDK 的 `.chip` 配置选择。若 SDK 的 `.chip` 没指向 RK3588，可执行：
  ```bash
  ln -sfn .chips/rk3588 "$SDK_ROOT/device/rockchip/.chip"
  ```
- 公开仓库的 `buildroot/configs/tspi_4m_defconfig` 已移除 `BR2_ROOTFS_OVERLAY` 行，Buildroot 默认构建不会引用缺失目录。如需摄像头预览、Weston 播放和 EC20 4G 功能，请从 LCKFB 6.1 SDK 获取 `buildroot/board/rockchip/rk3588/tspi-4m/`，再恢复该行；说明见 [docs/LCKFB_ROOTFS_OVERLAY.md](docs/LCKFB_ROOTFS_OVERLAY.md)。
- 在 `$SDK_ROOT/kernel`（源码根）应用两项补丁：
  ```bash
  patch -p1 < /path/to/repo/extras/kernel/0001-arm64-dts-rockchip-add-tspi-4m-dtb.patch
  patch -p1 < /path/to/repo/extras/kernel/rtw89-ignore-hw-rfkill.patch
  ```
- 若需要 RTL8852CE 的 udev/NetworkManager 配置和 WiFi/Bluetooth 固件，按 [extras/README.md](extras/README.md) 将 `extras/network/`、`extras/firmware/rtw89/` 和 `extras/firmware/rtl_bt/` 中的文件安装到 Ubuntu rootfs 或 SDK 的 Ubuntu overlay 中。
- Ubuntu 构建还需要 LCKFB 6.1 的 `ubuntu/` 脚本及其 6.12 适配（见第 5 节）；本仓库不包含这些脚本。

### 6.3 构建 Buildroot 镜像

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

### 6.4 用当前架构构建 Ubuntu 24.04 server

```bash
rk-board config rk3588-4m
rk-board build rk3588-4m
```

- “这次只要 Ubuntu”指主 rootfs 使用 Ubuntu 24.04 server，不构建 Buildroot
  主 rootfs；`recovery` 是生成完整 `update.img` 所需的轻量辅助镜像。
- 4M 的 U-Boot 通过 `bootflow` 启动且没有 FIT bootmeth，Ubuntu rootfs 需要
  `/boot/extlinux/extlinux.conf`、Image 和 DTB。项目里的
  `ubuntu/overlay-tspi_4m/` 和 `ubuntu/post-build-tspi_4m.sh` 负责装入这些
  文件。
- `rk-board` 自动处理板级 overlay、shared_edits、patch、共享下载缓存、导出和
  SHA256SUMS；退出时自动卸载 overlay/cache。

### 6.5 烧录

- 工具：RKDevTool（Windows）或 `upgrade_tool`（Linux）
- 板子进入 Loader/MaskROM 模式，选择“升级固件”，使用对应镜像集的 `update.img`。
- 串口：**1500000 8N1**（`ttyFIQ0`）。
- 内核/设备树：确认启动日志中的 Linux 版本为 6.12.81、model 与 `tspi-4m` 匹配。

### 6.6 当前 Ubuntu 上的 WiFi 验证

当前运行的 Ubuntu 系统已手工安装 RTL8852CE 驱动模块、较新固件、modprobe 配置和网络配置；主 WiFi 接口已固定为 `wlan0`，P2P 接口 `p2p0` 不再由 NetworkManager 管理。验证方式：

```bash
nmcli device status
nmcli device wifi list
```

## 7. Roadmap

1. 完成硬件 bring-up：显示/触摸/摄像头/音频/CAN/风扇、双网口外接交换机/路由器；NVMe 读写、双网口回环和 U-Boot/内核串口日志已完成。
2. 评估 U-Boot 对显示/音频/PCIe/Type-C PD 的初始化（引导级电源/存储/双网口/RTC/USB 已完成并烧写验证）。
3. 在 RTL8852CE 启动 SER `0xffffff92` 问题定位/修复后，用当前 fw-1、蓝牙固件、NetworkManager 配置和 `bcmdhd` 清理重新构建 Ubuntu/Buildroot 镜像，并重新烧录验证。
4. 补充 Ubuntu gnome 与 Debian 构建验证。
5. 评估 Android 侧板级配置（需 RK3588 Android SDK 或 Android 16 SSI + Android 14 SDK）。
6. 评估后续是否能在获得 LCKFB 进一步许可后发布 LCKFB 的 Ubuntu 构建脚本和 Buildroot overlay。
7. 逐步把 DTS/U-Boot/Buildroot 板级支持 upstream。

## 8. 许可证与第三方组件

- **本仓库原始贡献**（集成补丁、`extras/` 中由本项目新增的文件等）按 **GPL-2.0-or-later** 许可；根目录 [LICENSE](../../LICENSE) 和 [LICENSES/](../../LICENSES/) 下有许可证文本。
- **泰山派 4M DTS** 保留原有的 `SPDX-License-Identifier: (GPL-2.0+ OR MIT)` 和 Rockchip/LCKFB 版权声明。
- **LCKFB 板级配置文件**（内核 defconfig、Buildroot 配置、设备 defconfig）来自 LCKFB 泰山派 6.1 SDK；LCKFB 已确认可以公开板级配置，仓库保留其原有版权声明。LCKFB 的脚本和其他非板级文件没有包含，详见 [NOTICE](../../NOTICE)。
- **U-Boot 板级文件**（`u-boot/`）基于 U-Boot 2025.04 的 RK3588 EVB 支持和 TSPI-4M Linux 板级硬件配置（含 `rk3588-tspi-4m-rk806.dtsi`）；原文件的 SPDX/版权声明保留（GPL-2.0+ / MIT 等）。
- **`extras/kernel/rtw89-ignore-hw-rfkill.patch`** 修改的是文件头为 `GPL-2.0 OR BSD-3-Clause` 的 rtw89 驱动，补丁按同样的双许可提供。
- **RTL8852CE/RTL8852CU 固件**（`extras/firmware/rtw89/` 和 `extras/firmware/rtl_bt/`）来自 Linux firmware 上游的 Realtek 固件，不按本项目的 GPL 许可发布；使用和再分发遵循 [LICENSES/LICENCE.rtlwifi-firmware.txt](../../LICENSES/LICENCE.rtlwifi-firmware.txt)。本仓库不主张这些固件的版权。
- **文档**（README 和 Markdown 文件）按 **CC-BY-4.0** 许可；许可证文本见 [LICENSES/CC-BY-4.0.txt](../../LICENSES/CC-BY-4.0.txt)。
- ATK/Rockchip 的 SDK、工具、`rkbin`、libmali（ARM EULA）、rknpu2/rknn 等第三方组件不随本仓库发布，使用与再分发请遵守各自许可。ATK SDK 的 `docs/LICENSE` 是 Rockchip Copyright Statement，不是开源许可证。
- 使用测试密钥、默认开发凭据的镜像仅用于开发调试，不应作为量产固件分发。
- 这不是 ATK、LCKFB 或 Rockchip 的官方发布，也不代表其认可。

## 9. 参考

- Linux 6.12 板级适配记录（内部开发文档，后续整理为公开 docs）
- 构建结果：Ubuntu server 与 Buildroot 两套 update.img 已生成；Ubuntu 已烧录并启动，硬件验证仍在进行
- 上游：Rockchip Linux 6.12 BSP、ATK DLRK3572 Linux 6.12 SDK、TaishanPi-4M-Linux 6.1 SDK
- LCKFB 官方资料：<https://wiki.lckfb.com/>
