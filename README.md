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
- **Injection through USB adapters only** (`ath9k_htc`, `rtl8187`, `zd1211rw`,
  `rtl8xxxu` are built in): qcacld-3 ships no frame-injection support.
- **USB gadget fighting kit**: HID keyboard, mass storage / CD-ROM
  (BadUSB), ACM, RNDIS — via configfs.
- **AnyKernel3 friendly**: `CONFIG_INITRAMFS_IGNORE_SKIP_FLAG` keeps the
  ramdisk of the packaging zip, which is what makes the Magisk-patched boot
  image bootable after flashing.
- **Modern toolchain**: builds with the Android clang 15 (`r458507`) prebuilt.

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
adb sideload dumpling-nethunter-4.14.355-20261206.zip
```

Rollback to the stock boot image of the ROM:

```sh
adb sideload dumpling-stock-boot-24.0-20261125.zip
```

Always verify the checksums published with each release (`sha256sum.txt`).

## Published binaries

| File | SHA-256 |
|---|---|
| `dumpling-nethunter-4.14.355-20261206.zip` | `deffcdbfd45ed5b4acf8d117e20181c687a61055e3c59a72ad4010dc2c11456e` |
| `dumpling-stock-boot-24.0-20261125.zip` | `c3aeaf0462db69a0056183333d3c7d673cbdcd5b0c4b2813023588a4f4ae30fe` |

Kernel string: `4.14.355-openela-g3719013ea210`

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
