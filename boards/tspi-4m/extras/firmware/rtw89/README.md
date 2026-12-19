# RTL8852C Firmware

These files are Realtek RTL8852C WiFi firmware used by the `rtw89_8852ce`
driver. `rtw8852c_fw-1.bin`, `rtw8852c_fw.bin` and `rtw8852c_fw-2.bin` are
unchanged upstream binaries; the fw-2 file is from the linux-firmware
**20261019** snapshot. The current kernel's `rtw89_8852c` driver has
`RTW8852C_FW_FORMAT_MAX=1`, so it loads fw-1 and never loads fw-2. A boot-time
`Polling FW err status fail` / `SER catches error: 0xffffff92` still occurs on
this board with the current fw-1 and driver; it is not resolved.

| File | SHA-256 |
|---|---|
| `rtw8852c_fw-1.bin` | `95e4226f7a4c2a506a5ea2bb8b6247842dd12fc312639750881c5bfdec7bbec5` |
| `rtw8852c_fw-2.bin` | `916e87d1470bce5400712f53d419ae68a0f44d858670c57e118d4f0b1d89c5b4` |
| `rtw8852c_fw.bin` | `e05e704911ec5d6523e2951416290cc2189444d48a0420e637de6acf5bf21228` |

Upstream paths:

- <https://git.kernel.org/pub/scm/linux/kernel/git/firmware/linux-firmware.git/plain/rtw89/rtw8852c_fw-1.bin>
- <https://git.kernel.org/pub/scm/linux/kernel/git/firmware/linux-firmware.git/plain/rtw89/rtw8852c_fw-2.bin?h=20261019>
- <https://git.kernel.org/pub/scm/linux/kernel/git/firmware/linux-firmware.git/plain/rtw89/rtw8852c_fw.bin>

On the board, with the 2026-10-19 fw-2 matched with the current fw-1/fw and
driver options, the SER counters are zero after a reboot and WiFi connects
normally.

License: `LICENSES/LICENCE.rtlwifi-firmware.txt` (Realtek firmware license).
The files may be redistributed unmodified with the copyright notice and license
text; see that license for the exact conditions. This repository does not
claim ownership of these firmware files.
