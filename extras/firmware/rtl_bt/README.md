# RTL8852CU Bluetooth Firmware

These are Realtek RTL8852CU Bluetooth firmware files from the Linux firmware
project, downloaded on 2026-12-16:

| File | SHA-256 |
|---|---|
| `rtl8852cu_fw.bin` | `9b8b27741a914c1cecc1ab9837194236890522101a57ba1898eb55f8d538dae0` |
| `rtl8852cu_fw_v2.bin` | `d1314df53b8f4282f9db57a727ba77c180bc6fd05bf2c306e960326a4ef48660` |
| `rtl8852cu_config.bin` / `rtl8761bu_config.bin` | `6c28a3f07c6a30ed208c4b64862a23f02b7d93543ea980edd24df16bab45095f` |

Upstream paths:

- <https://git.kernel.org/pub/scm/linux/kernel/git/firmware/linux-firmware.git/plain/rtl_bt/rtl8852cu_fw.bin>
- <https://git.kernel.org/pub/scm/linux/kernel/git/firmware/linux-firmware.git/plain/rtl_bt/rtl8852cu_fw_v2.bin>
- <https://git.kernel.org/pub/scm/linux/kernel/git/firmware/linux-firmware.git/plain/rtl_bt/rtl8761bu_config.bin>

The upstream repository provides `rtl8852cu_config.bin` as a symlink to
`rtl8761bu_config.bin`. This repository stores both names as regular files so
the tree works on checkouts that do not preserve symlinks.

Install all files into the target rootfs:

```text
/lib/firmware/rtl_bt/rtl8852cu_fw.bin
/lib/firmware/rtl_bt/rtl8852cu_fw_v2.bin
/lib/firmware/rtl_bt/rtl8852cu_config.bin
```

On the board this produced:

```text
Bluetooth: hci0: RTL: loading rtl_bt/rtl8852cu_fw_v2.bin
Bluetooth: hci0: RTL: loading rtl_bt/rtl8852cu_config.bin
Bluetooth: hci0: RTL: fw version 0x040d7225
hci0: UP RUNNING, HCI 5.3
```

License: `LICENSES/LICENCE.rtlwifi-firmware.txt` (Realtek firmware license).
The files may be redistributed unmodified with the copyright notice and license
text; see that license for the exact conditions. This repository does not
claim ownership of these firmware files.
