# Firmware for USB WiFi adapters

Files taken from the linux-firmware tree (https://git.kernel.org/pub/scm/linux/kernel/git/firmware/linux-firmware.git)
and redistributed under their original licences, which permit redistribution.

They are embedded into the kernel image through `CONFIG_EXTRA_FIRMWARE`, so the
AnyKernel3 package is self-contained and the device does not need writable
`/vendor` or a Magisk helper module.

| Files | Driver | Chipsets |
|---|---|---|
| `htc_7010.fw`, `htc_9271.fw` | ath9k_htc | AR7010, AR9271 |
| `rt2870.bin` | rt2800usb / rt2x00 | RT2870/3070/5370 family |
| `mt7601u.bin` | mt7601u | MT7601U |
| `rtlwifi/rtl8192cufw_*.bin` | rtl8xxxu / rtl8192cu | RTL8188CU, RTL8191CU, RTL8192CU |
| `rtlwifi/rtl8192eu_nic.bin` | rtl8xxxu | RTL8192EU |
| `rtlwifi/rtl8723bu_nic.bin`, `rtl8723aufw_B.bin` | rtl8xxxu | RTL8723BU, RTL8723AU |

`zd1211` firmware is not included: it was removed from linux-firmware for
licensing reasons and lives in a separate package.
