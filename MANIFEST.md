# Release manifest — nethunter-4.14.355-20261208.1

Build metadata for the binaries attached to this release. Everything here is
verifiable: the source is this repository at the tagged commit.

## Device / ROM

| Item | Value |
|---|---|
| Device | OnePlus 5T (`dumpling`), codename reported by recovery: not exposed |
| SoC | Qualcomm Snapdragon 835 (msm8998) |
| ROM | LineageOS 24.0 UNOFFICIAL — `24.0-20261125-UNOFFICIAL-dumpling` (Android 17) |
| Root | Magisk 31.1 (`31.1:MAGISK:R`), SELinux enforcing |

## Kernel

| Item | Value |
|---|---|
| Source base | `OnePlus-5-T/4.14-kernel-oneplus-msm8998` @ `3719013ea210a7a84848027c71ed4146e1f56b7a` |
| Branch | `nethunter` |
| Tag | `nethunter-4.14.355-20261208.1` |
| Commit | `e131750bad70` (`net: wireless: realtek: add the 88XXAU driver for 802.11ac adapters`) |
| Local version | `4.14.355-openela-00001-ge131750bad70` |
| Toolchain | Android clang `r458507` (clang 15.0.1), `LLVM=1 LLVM_IAS=1` |
| Config | `arch/arm64/configs/msm8998_oneplus_nh_defconfig` (`CONFIG_88XXAU=y`) |
| Packaging | AnyKernel3, `do.devicecheck=0`, empty `supported.versions`, signed with LineageOS test keys |

## Binaries

| File | Size (bytes) | SHA-256 |
|---|---|---|
| `dumpling-nethunter-4.14.355-20261208.1.zip` | 19,046,881 | `d82ff5eb265427d6176e0d9c54388055fe0c188035aa7f61fd548412b89757d1` |
| `dumpling-stock-boot-24.0-20261125.zip` | 15,191,519 | `c3aeaf0462db69a0056183333d3c7d673cbdcd5b0c4b2813023588a4f4ae30fe` |

`Image.gz-dtb` inside the package: 18,959,772 bytes.

## Verification on device

Flashed on the target OnePlus 5T with `magiskboot` (unpack the boot partition,
replace `kernel`, repack, write back) while running Android; the recovery
package above is the same image.

| Check | Result |
|---|---|
| Boot | `uname -r` = `4.14.355-openela-00001-ge131750bad70` |
| Root | Magisk survives the flash (`su -c id` = uid 0, magisk context) |
| Driver | `rtl88XXau` registered at boot; `0bda:0811` binds to it |
| Interface | `wlan2` created for the adapter `00:c0:ca:b3:b3:d3`, txpower 20 dBm |
| Monitor mode | `airmon-ng start wlan2` → `type monitor` |
| Frame injection | `aireplay-ng --test wlan2` → 29/30 (**96 %**), power −43 dBm |
| Internal radio | untouched, `wlan0` kept its 5 GHz association during the tests |

Adapter tested: Alfa Network 802.11ac (`0bda:0811`, RTL8811AU/RTL8821AU family).
Ralink RT5572 (`148f:5572`, `rt2800usb`) was verified on 20261208 with the same
drivers and firmware.

## Changes since 20261208

- `net: wireless: realtek: add the 88XXAU driver for 802.11ac adapters` —
  aircrack-ng/rtl8812au at `7344855` (v5.6.4.2) vendored into
  `drivers/net/wireless/realtek/rtl8812au` and built in with
  `CONFIG_88XXAU=y`. The driver carries its own firmware as C arrays, so no
  blob is added. Local change: `-Wno-stringop-overread` (unknown to clang 15)
  replaced with `-Wno-unknown-warning-option`.

> Naming: zero-kernel builds the 20261208 asset as
> `zero-0.6.5-dumplinger-aosp-4.14.zip`; this package was built directly from
> this repository with the documented `make` invocation and packed with
> AnyKernel3 (see `AGENTS.md`).
