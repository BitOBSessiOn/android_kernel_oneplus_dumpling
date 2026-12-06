# Release manifest — nethunter-4.14.355-20261206

Build metadata for the binaries attached to this release. Everything here is
verifiable: the source is this repository at the tagged commit.

## Device / ROM

| Item | Value |
|---|---|
| Device | OnePlus 5T (`dumpling`), codename reported by recovery: not exposed |
| SoC | Qualcomm Snapdragon 835 (msm8998) |
| ROM | LineageOS 24.0 UNOFFICIAL — `24.0-20261125-UNOFFICIAL-dumpling` (Android 17, SDK 37) |
| ROM build id | `CP2A.260605.016 test-keys` |
| Root | Magisk 31.1 (`31.1:MAGISK:R`), SELinux enforcing |
| Recovery | recovery.img from the same ROM release |

## Kernel

| Item | Value |
|---|---|
| Source base | `OnePlus-5-T/4.14-kernel-oneplus-msm8998` @ `3719013ea210a7a84848027c71ed4146e1f56b7a` |
| Branch | `nethunter` |
| Tag | `nethunter-4.14.355-20261206` |
| Local version | `4.14.355-openela-g3719013ea210` (reported as `-dirty` on builds made from an uncommitted tree) |
| Toolchain | Android clang `r458507` (clang 15.0.1), `aarch64-linux-android-` binutils |
| Build date | 2026-12-06 10:33 CET |
| Config | `arch/arm64/configs/msm8998_oneplus_nh_defconfig` |
| Packaging | AnyKernel3, `do.devicecheck=0`, empty `supported.versions`, signed with LineageOS test keys |

## Binaries

| File | Size (bytes) | SHA-256 |
|---|---|---|
| `dumpling-nethunter-4.14.355-20261206.zip` | 17,631,206 | `deffcdbfd45ed5b4acf8d117e20181c687a61055e3c59a72ad4010dc2c11456e` |
| `dumpling-stock-boot-24.0-20261125.zip` | 15,191,519 | `c3aeaf0462db69a0056183333d3c7d673cbdcd5b0c4b2813023588a4f4ae30fe` |


> Naming: the kernel asset is built by zero-kernel as
> `zero-0.6.4-dumplinger-4.14.355-NH-v3-signed.zip` (builder version and
> internal iteration in the filename). It is published under a stable name
> that carries the device, the product, the kernel version and the release
> date. The checksum is unchanged.

## Verified on device

- Boots LineageOS 24 on `dumpling` (no bootloop), `uname -r` matches the value above.
- Monitor mode on the internal QCA6174 confirmed through the vendor path
  (`echo 4 > /sys/module/wlan/parameters/con_mode`): the interface reports
  `type monitor` and `airodump-ng` captures beacons, probe responses and
  associated stations, including WPA2 and WPA3 networks.
- Frame injection on the internal radio is **not** supported: `aireplay-ng
  --test` reports `0/30 (0%)`, consistent with qcacld-3 shipping injection
  disabled. A USB adapter is required for active attacks.
- `airmon-ng` / `airodump-ng` / `nmap` / `metasploit` run inside a Kali 2026.3
  chroot on the device.
- USB gadget: host enumerates `HID Keyboard` / `BadUSB Composite` and the
  CD-ROM (`File-CD Gadget`) mounts on Linux.

## Flashing

```sh
adb sideload dumpling-nethunter-4.14.355-20261206.zip   # kernel
adb sideload dumpling-stock-boot-24.0-20261125.zip                     # rollback
```

## Not included

- Rootfs / userspace: use the official Kali NetHunter rootfs and an installer
  of your choice; this release ships the kernel only.
- Any modification to the ROM partitions.
