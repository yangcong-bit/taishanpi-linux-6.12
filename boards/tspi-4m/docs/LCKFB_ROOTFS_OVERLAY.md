# LCKFB TSPI-4M Rootfs Overlay 说明

## 状态

本仓库不包含从 LCKFB 泰山派 4M Linux 6.1 SDK 取得的以下 Buildroot rootfs overlay
和 Ubuntu overlay 文件。源包中未发现这些文件明确的版权、许可证或再分发授权声明，
因此本仓库不复制其内容；版权仍归 LCKFB 或各自作者所有。

如需使用，请从立创开发板/LCKFB 官方发布的 TaishanPi 4M Linux 6.1 SDK 获取，
并遵守该 SDK 的使用条款。

未包含的文件：

```text
buildroot/board/rockchip/rk3588/tspi-4m/etc/init.d/S46ec20
buildroot/board/rockchip/rk3588/tspi-4m/etc/ppp/ip-up
buildroot/board/rockchip/rk3588/tspi-4m/etc/ppp/peers/ec20
buildroot/board/rockchip/rk3588/tspi-4m/usr/bin/cam-preview
buildroot/board/rockchip/rk3588/tspi-4m/usr/bin/weston-player
ubuntu/overlay/etc/update-motd.d/00-tspi
```

## 作用与效果

以下是对原文件功能的独立描述，不包含其代码或原始注释：

- `S46ec20`：开机时在后台尝试启动 EC20 4G 模块的 PPP 拨号。脚本等待模块设备出现，
  超时后静默退出；设备就绪后调用 `pppd call ec20`，并在 `ppp0` 成为默认路由时
  同步 DNS 配置。
- `ip-up`：`pppd` 的 IP 上线钩子，负责把 PPP 分配的 `/etc/ppp/resolv.conf`
  复制到 `/etc/resolv.conf`，与 `S46ec20` 的 DNS 监视逻辑配合。
- `ppp/peers/ec20`：EC20 模块的 `pppd` 对端配置，包含串口、波特率、AT 拨号、
  默认路由、`usepeerdns` 和 `persist` 等参数。
- `cam-preview`：调用 `v4l2src` 从 ISP 输出节点读取 NV12 图像，并通过
  `waylandsink`/Weston 显示；设计目标是避免 CPU 软件渲染，降低预览时的 CPU 占用。
- `weston-player`：对真实 `weston-player` 的封装，用于补全摄像头设备、分辨率、
  `sync=false` 等参数，并替换已有的旧预览实例。
- `ubuntu/overlay/etc/update-motd.d/00-tspi`：登录 MOTD 脚本，显示系统/网络状态
  和泰山派 banner。

## 对构建的影响

- 默认的 TSPI-4M **Ubuntu 24.04 server** 目标不构建 Buildroot rootfs，也不使用
  上述 5 个 Buildroot overlay 文件，因此移除这些文件不会影响当前的 Ubuntu、
  recovery 和 update.img 构建。
- 公开仓库的 `buildroot/configs/tspi_4m_defconfig` 已移除
  `BR2_ROOTFS_OVERLAY+="board/rockchip/rk3588/tspi-4m"`。因此 Buildroot rootfs
  目标默认不再包含摄像头预览、Weston 播放和 EC20 4G 功能；这样也可以避免引用
  仓库中不存在的 overlay 目录。
- `00-tspi` 只影响 Ubuntu 登录 MOTD，不影响构建是否成功。
- 如需恢复上述 Buildroot 功能，请从官方 SDK 获取对应 overlay，并按源包条款
  使用后自行恢复 `BR2_ROOTFS_OVERLAY` 行；不要把这些 LCKFB 文件复制到本仓库。
