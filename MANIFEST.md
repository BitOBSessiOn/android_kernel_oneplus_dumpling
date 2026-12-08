# Release manifest — nethunter-4.14.355-20261208.3

Build metadata for the binaries attached to this release. Everything here is
verifiable: the source is this repository at the tagged commit.

## Device / ROM

| Item | Value |
|---|---|
| Device | OnePlus 5T (`dumpling`), codename reported by recovery: not exposed |
| SoC | Qualcomm Snapdragon 835 (msm8998) |
| ROM | LineageOS 24.0 UNOFFICIAL — `24.0-20261125-UNOFFICIAL-dumpling` (Android 17) |
| Root | Not required for the WiFi drivers: they load from the boot ramdisk |

## Kernel

| Item | Value |
|---|---|
| Source base | `OnePlus-5-T/4.14-kernel-oneplus-msm8998` @ `3719013ea210a7a84848027c71ed4146e1f56b7a` |
| Branch | `nethunter` |
| Tag | `nethunter-4.14.355-20261208.3` |
| Commit | `57376e53fe33` (`net: wireless: realtek: add the 8821cu driver for 802.11ac CU adapters`) |
| Local version | `4.14.355-openela-00003-g57376e53fe33` |
| Toolchain | Android clang `r458507` (clang 15.0.1), `LLVM=1 LLVM_IAS=1` |
| Modules | `CONFIG_88XXAU=m`, `CONFIG_RTL8822BU=m`, `CONFIG_RTL8821CU=m` |

## Binaries

| File | Size (bytes) | SHA-256 |
|---|---|---|
| `dumpling-nethunter-4.14.355-20261208.3.zip` | 22,215,975 | `c79acb30cd4f5e0ed6fa7f60c929465e5bcf81006187ce136399f28d7f428147` |
| `dumpling-stock-boot-24.0-20261125.zip` | 15,191,519 | `c3aeaf0462db69a0056183333d3c7d673cbdcd5b0c4b2813023588a4f4ae30fe` |

`Image.gz-dtb` inside the package: 18,097,794 bytes. Ramdisk additions:
`lib/modules/{88XXau,88x2bu,8821cu}.ko` (4,725,200 / 7,188,576 / 5,001,824 B),
`modules.load`, `modules.dep`.

## Verification on device

| Check | Result |
|---|---|
| Boot | `4.14.355-openela-00003-g57376e53fe33`, `sys.boot_completed=1` |
| Modules loaded by `init` | `88XXau`, `88x2bu`, `8821cu` present in `/sys/module` |
| Drivers registered | `rtl88XXau`, `rtl88x2bu`, `rtl8821cu` in `/sys/bus/usb/drivers` |
| Root | **none installed** at the time of the check (`/data/adb/magisk` absent): the modules load without root |
| Adapters (kernel 00002, same drivers) | Ralink RT5572 96 %, RTL8811AU 96 %, RTL8812BU 100 % injection |

The CU family (RTL8811CU/RTL8821CU) is built and loaded but no adapter of that
family was available to exercise it on hardware.

## Notes on the ramdisk path

Android's first-stage `init` loads `/lib/modules/modules.load` with `modprobe`
when the files are present in the boot ramdisk. `modules.dep` must be shipped as
well: without it `modprobe` fails and the device does not boot (verified: the
image with only `modules.load` never reached the system). The stock ramdisk is
1.3 MB; with the three modules the boot image is 25.8 MiB and the bootloader
accepts it (an image of 35.8 MiB also loaded, so the earlier failures were the
missing `modules.dep`, not the size).

## Changes since 20261208.2

- `net: wireless: realtek: add the 8821cu driver for 802.11ac CU adapters`
  (morrownr/8821cu @ `bda65aa`, `CONFIG_RTL8821CU=m`).
- Modules moved into the boot ramdisk with `modules.load` + `modules.dep`, so
  the drivers load without root or Magisk.
- `scripts/50-nethunter-wifi.sh` stays in the tree as an optional fallback for
  setups where the ramdisk path is not available (it `insmod`s any `.ko` in
  `/data/local/nhsystem/modules`).

## Root and the boot image

The kernel package does not carry Magisk: `su` lives in the boot ramdisk, so
flashing this zip over an image that Magisk already patched keeps root, while
flashing it over a stock boot does not. After restoring a stock boot, rebuild
root from a copy of the patched image with `scripts/repack-boot-with-root.sh`
(it refuses images without the Magisk patch and verifies the resulting
ramdisk). No pre-patched boot image is published on purpose.
