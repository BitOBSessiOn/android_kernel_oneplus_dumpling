# Release manifest — nethunter-4.14.355-20261208

Build metadata for the binaries attached to this release. Everything here is
verifiable: the source is this repository at the tagged commit.

## Device / ROM

| Item | Value |
|---|---|
| Device | OnePlus 5T (`dumpling`), codename reported by recovery: not exposed |
| SoC | Qualcomm Snapdragon 835 (msm8998) |
| ROM | LineageOS 24.0 UNOFFICIAL — `24.0-20261125-UNOFFICIAL-dumpling` (Android 17, SDK 37) |
| Root | Magisk 31.1 (`31.1:MAGISK:R`), SELinux enforcing |
| Recovery | recovery.img from the same ROM release |

## Kernel

| Item | Value |
|---|---|
| Source base | `OnePlus-5-T/4.14-kernel-oneplus-msm8998` @ `3719013ea210a7a84848027c71ed4146e1f56b7a` |
| Branch | `nethunter` |
| Tag | `nethunter-4.14.355-20261208` |
| Commit | `bc90b2c8` (`arm64: configs: embed the USB WiFi firmware in the image`) |
| Local version | `4.14.355-openela-00002-gbc90b2c80035` |
| Toolchain | Android clang `r458507` (clang 15.0.1), `LLVM=1 LLVM_IAS=1` |
| Config | `arch/arm64/configs/msm8998_oneplus_nh_defconfig` + `CONFIG_EXTRA_FIRMWARE` |
| Embedded firmware | `htc_7010.fw htc_9271.fw mt7601u.bin rt2870.bin rtlwifi/rtl8192cufw_{TMSC,B,A}.bin rtlwifi/rtl8192eu_nic.bin rtlwifi/rtl8723bu_nic.bin rtlwifi/rtl8723aufw_B.bin` (from `firmware/`) |
| Packaging | AnyKernel3, `do.devicecheck=0`, empty `supported.versions`, signed with LineageOS test keys |

## Binaries

| File | Size (bytes) | SHA-256 |
|---|---|---|
| `dumpling-nethunter-4.14.355-20261208.zip` | 18,244,191 | `2bda5f101243a8d670b763d521197437464a550a119aac823d953f9ed928f6e3` |
| `dumpling-stock-boot-24.0-20261125.zip` | 15,191,519 | `c3aeaf0462db69a0056183333d3c7d673cbdcd5b0c4b2813023588a4f4ae30fe` |

`Image.gz-dtb` inside the package: 18,097,312 bytes.

## Verification on device

Flashed over the 20261206 image with `adb sideload` on the target OnePlus 5T.

| Check | Result |
|---|---|
| Boot | OK, `uname -r` = `4.14.355-openela-00002-gbc90b2c80035` |
| Root | Magisk survives the AnyKernel3 flash (`su -c id` = uid 0, magisk context) |
| Drivers registered at boot | `ath9k_htc`, `mt7601u`, `rtl8187`, `rtl8192cu`, `rt2800usb`, `rtl8xxxu`, `zd1211rw` |
| USB adapter (Ralink RT5572, `148f:5572`) | `wlan2` created by `rt2800usb`, firmware loaded from the embedded image |
| Monitor mode | `airmon-ng start wlan2` → `wlan2mon` (mac80211 monitor vif) |
| Frame injection | `aireplay-ng --test wlan2mon` → **Injection is working**, 27/30 (90 %), power -62 dBm |
| Internal radio untouched | `wlan0`/`wlan1` stayed in station mode during the tests |

Two 802.11ac dongles were tested and are **not** supported by in-tree
drivers: RTL8811AU (`0bda:0811`) and RTL8812BU (`2357:0138`). They enumerate
but no driver binds. Supporting them needs the out-of-tree `88XXAU` and
`88x2bu` modules.

## Changes since 20261206

- `arm64: configs: ...` — enable the missing `WLAN_VENDOR_*` gates and the
  `ATH9K_HTC`, `RT2800USB`, `MT7601U`, `ZD1211RW`, `RTL8XXXU` and
  `RTL8192CU` drivers, so USB adapters bind instead of enumerating with no
  driver.
- `arm64: configs: embed the USB WiFi firmware in the image` — ship the
  firmware in `Image.gz-dtb` through `CONFIG_EXTRA_FIRMWARE`, so a single
  flashable zip is enough.

> Naming: zero-kernel builds the asset as
> `zero-0.6.5-dumplinger-aosp-4.14.zip`; it is published under the stable name
> above, and the packaging steps (AnyKernel3 tweaks and signing) are described
> in `AGENTS.md`.
