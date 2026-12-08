# android_kernel_oneplus_dumpling

NetHunter-enabled Linux 4.14 kernel for the **OnePlus 5 / 5T (`dumpling`)** running
**LineageOS 24 (Android 17)**.

The goal of this branch is to make a 2017 device usable as a full NetHunter
platform on a modern ROM: monitor mode on the internal QCA6174 radio (capture
only), packet injection through USB adapters, USB HID / BadUSB gadgets, and a
boot image that survives AnyKernel3 packaging.

## Branches

| Branch | Contents |
|---|---|
| `main` | Pristine base, unmodified: `OnePlus-5-T/4.14-kernel-oneplus-msm8998` @ `3719013ea210` |
| `nethunter` *(default)* | `main` + the commits below |

```
nethunter
├── arm64: configs: add msm8998_oneplus_nh_defconfig
├── initramfs: add CONFIG_INITRAMFS_IGNORE_SKIP_FLAG support
├── net: wireless: enable monitor mode and packet injection
├── mm/shmem: block writable shared mappings after F_SEAL_FUTURE_WRITE
└── build: support the clang 15 toolchain and LineageOS module discovery
```

Keeping `main` pristine means `git diff main..nethunter` is exactly the
contribution of this project, and rebasing onto a newer base stays cheap.

## Features

- **Monitor mode on the internal QCA6174** through the qcacld vendor path
  (`con_mode`), for capture: beacons, probe responses, associated stations and
  PMKID/handshake collection.
- **Injection through USB adapters only**: qcacld-3 ships no frame-injection
  support. `ath9k_htc`, `rt2800usb`, `rtl8187`, `rtl8xxxu`, `rtl8192cu`,
  `mt7601u`, `zd1211rw` and the out-of-tree `88XXAU` (RTL8811AU/RTL8821AU/
  RTL8812AU/RTL8814AU) are built in, and the firmware they load is embedded
  into `Image.gz-dtb` with `CONFIG_EXTRA_FIRMWARE` (see `firmware/README.md`):
  no helper module and no writable `/vendor` needed.
- **USB gadget fighting kit**: HID keyboard, mass storage / CD-ROM
  (BadUSB), ACM, RNDIS — via configfs.
- **AnyKernel3 friendly**: `CONFIG_INITRAMFS_IGNORE_SKIP_FLAG` keeps the
  ramdisk of the packaging zip, which is what makes the Magisk-patched boot
  image bootable after flashing.
- **Modern toolchain**: builds with the Android clang 15 (`r458507`) prebuilt.

## USB WiFi adapters

| Chipset | USB ID | Driver | Status |
|---|---|---|---|
| Ralink RT5572 | `148f:5572` | `rt2800usb` | **Monitor + injection verified** (90 %, dual band) |
| Atheros AR9271 / AR7010 | `0cf3:9271`, `0cf3:7015` | `ath9k_htc` | Built in, firmware embedded |
| Ralink RT2870 / RT3070 / RT5370 | `148f:3070`, `148f:5370` | `rt2800usb` | Built in, firmware embedded |
| MediaTek MT7601U | `0e8d:7601` | `mt7601u` | Built in, firmware embedded |
| Realtek RTL8188EU / RTL8192EU / RTL8192CU | `0bda:8179`, `0bda:818b` | `rtl8xxxu`, `rtl8192cu` | Built in, firmware embedded |
| Realtek RTL8723AU / RTL8723BU | `0bda:8723`, `0bda:b720` | `rtl8xxxu` | Built in, firmware embedded |
| ZyDAS ZD1211 | `0586:3401` | `zd1211rw` | Built in, firmware not shipped (removed from linux-firmware for licensing) |
| Realtek RTL8811AU / RTL8821AU | `0bda:0811`, `0bda:0821`, `0bda:8822` | `88XXAU` | **Monitor + injection verified** (96 %) |
| Realtek RTL8812AU / RTL8814AU | `0bda:8812`, `0bda:8813` | `88XXAU` | Same driver, HALs compiled in; not exercised on this device |
| Realtek RTL8812BU / RTL8821BU | `2357:0138`, `0bda:b812` | `88x2bu` | **Monitor + injection verified** (100 %) |
| Realtek RTL8811CU / RTL8821CU | `0bda:c811`, `0bda:c820` | `8821cu` | Loaded, not exercised on this device |

### Modules

The three out-of-tree drivers — `88XXAU` (AU family: 8811/8812/8821/8814),
`88x2bu` (BU family: 8812BU/8821BU/8822BU) and `8821cu` (CU family:
8811CU/8821CU) — are shipped **inside the boot ramdisk** as
`lib/modules/*.ko` together with `modules.load` and `modules.dep`. Android's
first-stage `init` loads them with `modprobe` at boot, so **no root and no
Magisk are needed for the WiFi drivers**.

`modules.dep` is mandatory: with only `modules.load` the load fails and the
device does not reach the system (verified). Firmware for all three drivers is
compiled into the modules themselves, so the package stays self-contained, and
the modules are replaced together with the kernel every time this zip is
flashed.

`scripts/50-nethunter-wifi.sh` is kept as a fallback for setups where the
ramdisk path is not available; installed under `/data/adb/service.d` it
`insmod`s any `.ko` found in `/data/local/nhsystem/modules`.

### Root and the boot image

`su` comes from the Magisk patch **inside the boot ramdisk** (`magiskinit`
starts `magiskd`), not from the kernel. Two consequences:

- Flashing this package over a boot image that Magisk already patched keeps
  root: AnyKernel3 repacks the existing ramdisk and only swaps the kernel.
- Flashing it over a stock boot image — for example after restoring the stock
  boot to recover from a bad flash — leaves the device **without root**, even
  though the Magisk app and `/data/adb` are still installed.

Keep a copy of the working, patched boot before you flash anything:

```sh
adb shell "su -c 'dd if=/dev/block/by-name/boot of=/data/local/tmp/boot-backup.img bs=1M'"
adb pull /data/local/tmp/boot-backup.img
```

`scripts/repack-boot-with-root.sh` merges the new kernel and the modules back
into that patched image. It refuses to run on an image without the Magisk
patch, checks that every module matches the kernel's `vermagic`, and verifies
the resulting ramdisk before writing anything:

```sh
scripts/repack-boot-with-root.sh \
  --boot boot-backup.img \
  --kernel out/arch/arm64/boot/Image.gz-dtb \
  --modules out/drivers/net/wireless/realtek/rtl8812au/88XXau.ko \
            out/drivers/net/wireless/realtek/rtl88x2bu/88x2bu.ko \
            out/drivers/net/wireless/realtek/rtl8821cu/8821cu.ko \
  --out boot-root.img
adb reboot bootloader && fastboot flash boot boot-root.img && fastboot reboot
```

No pre-patched boot image is published: a Magisk patch is tied to the Magisk
version and to each install, so every device should build its own with the
script above.

## Requirements

- Bootloader unlocked, LineageOS 24 `dumpling` build flashed.
- Magisk 31.x (or any root) if you want the NetHunter userspace.
- AnyKernel3 zip signed with the LineageOS test keys, or flash the released
  image with `fastboot`.

## Monitor mode on the internal radio

qcacld does not implement the cfg80211 interface-type switch, so
`iw dev wlan0 set type monitor` fails with `Operation not supported (-95)`.
The vendor path does work:

```sh
su -c "ip link set wlan0 down"
su -c "echo 4 > /sys/module/wlan/parameters/con_mode"   # 4 = monitor
su -c "ip link set wlan0 up"
iw dev wlan0 info          # -> type monitor
airodump-ng wlan0          # frames arrive
```

Back to a normal station interface:

```sh
su -c "ip link set wlan0 down"
su -c "echo 0 > /sys/module/wlan/parameters/con_mode"
su -c "ip link set wlan0 up"
su -c "svc wifi disable; sleep 2; svc wifi enable"
```

If the supplicant does not reassociate afterwards, reboot the device: the
interface type is reset on boot.

## Build

```sh
export ARCH=arm64
export CROSS_COMPILE=aarch64-linux-gnu-
export CLANG_TRIPLE=aarch64-linux-gnu-
make O=out msm8998_oneplus_nh_defconfig
make O=out -j$(nproc) Image.gz-dtb
```

Toolchain used for the published binaries: Android clang `r458507`
(clang 15.0.1) with the matching `aarch64-linux-android-` binutils. The
resulting `Image.gz-dtb` is packaged with AnyKernel3
(`do.devicecheck=0`, empty `supported.versions`, because the community
recovery does not report `dumpling`).

## Flash

```sh
# recovery -> Apply update from ADB
adb sideload dumpling-nethunter-4.14.355-20261208.1.zip
```

Rollback to the stock boot image of the ROM:

```sh
adb sideload dumpling-stock-boot-24.0-20261125.zip
```

Always verify the checksums published with each release (`sha256sum.txt`).

## Published binaries

| File | SHA-256 |
|---|---|
| `dumpling-nethunter-4.14.355-20261208.3.zip` | `c79acb30cd4f5e0ed6fa7f60c929465e5bcf81006187ce136399f28d7f428147` |
| `dumpling-nethunter-4.14.355-20261208.2.zip` *(superseded)* | `772b7044a01651fb3ca21a0acc8e91c69b226378471ee4a83a8954f94f6bc370` |
| `dumpling-nethunter-4.14.355-20261208.1.zip` *(superseded)* | `d82ff5eb265427d6176e0d9c54388055fe0c188035aa7f61fd548412b89757d1` |
| `dumpling-nethunter-4.14.355-20261208.zip` *(superseded)* | `2bda5f101243a8d670b763d521197437464a550a119aac823d953f9ed928f6e3` |
| `dumpling-nethunter-4.14.355-20261206.zip` *(superseded)* | `deffcdbfd45ed5b4acf8d117e20181c687a61055e3c59a72ad4010dc2c11456e` |
| `dumpling-stock-boot-24.0-20261125.zip` | `c3aeaf0462db69a0056183333d3c7d673cbdcd5b0c4b2813023588a4f4ae30fe` |

Kernel string: `4.14.355-openela-00003-g57376e53fe33`

20261206 had the WiFi drivers gated out by a missing vendor config and shipped
no dongle firmware; 20261208 fixed the in-tree drivers and the firmware but
still left the 802.11ac adapters without a driver. Use 20261208.1.

## Known limitations

- The internal QCA6174 supports monitor mode but **not** frame injection:
  `aireplay-ng --test` answers `0/30 (0%)` on it, because qcacld-3 has
  injection disabled by Qualcomm (it existed in qcacld-2). Anything active
  (deauth, injection, fake APs) needs a USB adapter.
- The vendor recovery used to flash this device does not expose the device
  codename, hence `do.devicecheck=0` in the AnyKernel3 package.
- BadUSB mass-storage needs an SELinux rule allowing the `file-storage`
  kernel thread to read the backing image (see `docs/`).

## Credits

- Base tree: [OnePlus-5-T/4.14-kernel-oneplus-msm8998](https://github.com/OnePlus-5-T/4.14-kernel-oneplus-msm8998)
- Wireless injection patches: Kali NetHunter and the wider msm8998 community
- Build orchestration: [zero-kernel](https://github.com/seppzer0/zero-kernel)

## License

GPL-2.0, as inherited from the Linux kernel (`COPYING`). Any redistribution of
the binaries above must ship the corresponding source, which is this
repository at the tagged commit.
