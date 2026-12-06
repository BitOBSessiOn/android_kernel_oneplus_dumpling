# Credits, provenance and authorship

This branch is an **integration** of existing patch sets on top of
[`OnePlus-5-T/4.14-kernel-oneplus-msm8998`](https://github.com/OnePlus-5-T/4.14-kernel-oneplus-msm8998)
(`main`, commit `3719013ea210`). It does not reimplement kernel code: it carries
the NetHunter/Kali patch sets forward so they apply and boot on LineageOS 24
(Android 17) with the clang 15 toolchain, and packages the result for the
OnePlus 5/5T (dumpling).

Commit authorship reflects the origin of each change. Where a patch set has no
recorded per-hunk author, the commit body names the exact patch file it came
from.

## Provenance by file

| Files | Origin | Author |
|---|---|---|
| `Makefile`, `scripts/extract-cert.c`, `scripts/sign-file.c`, `include/linux/typecheck.h`, `include/linux/tnum.h`, `include/uapi/linux/bpf.h`, `include/uapi/linux/fcntl.h`, `kernel/bpf/tnum.c`, `kernel/bpf/verifier.c`, `net/core/filter.c`, `lib/Makefile`, `usr/Kconfig`, `techpack/audio/asoc/codecs/wcd_cpe_services.c`, `techpack/audio/dsp/usf.c`, `Android.mk` | Kali NetHunter kernel patch set (`01-port-and-nh.patch`) | Re4son |
| `init/initramfs.c`, `fs/proc/cmdline.c` | Kali NetHunter kernel patch set (`01-port-and-nh.patch`) | Re4son |
| `mm/shmem.c` | Kali NetHunter kernel patch set (`01-port-and-nh.patch`) — backport of an upstream `F_SEAL_FUTURE_WRITE` fix | Re4son / upstream |
| `drivers/net/wireless/ath/ath9k/*` (6 files) | Kali NetHunter kernel patch set (`01-port-and-nh.patch`) | Re4son |
| `drivers/staging/qca-wifi-host-cmn/*`, `drivers/staging/qcacld-3.0/*` | Kali NetHunter kernel patch set (`01-port-and-nh.patch`) | Re4son |
| `drivers/net/wireless/realtek/rtl818x/rtl8187/dev.c`, `drivers/net/wireless/zydas/zd1211rw/zd_mac.c`, `net/mac80211/cfg.c`, `net/mac80211/tx.c`, `net/wireless/chan.c` | Kali `wifi-injection` patch set (`kali-wifi-injection-4.14.patch`); per-hunk author not recorded in the patch | Kali NetHunter / Re4son |
| `arch/arm64/configs/msm8998_oneplus_nh_defconfig` | Original: `msm8998_oneplus_android_defconfig` (878 lines) + 17 NetHunter configs (19 lines) | BitO BSessiOn |
| `README.md`, `MANIFEST.md`, `SHA256SUMS`, this file | Original | BitO BSessiOn |
| Build orchestration, `--defconfig` ordering fix, AnyKernel3 packaging, verification | Original | BitO BSessiOn |

## Upstream projects

- Kali NetHunter — <https://gitlab.com/kalilinux/nethunter>
- Linux kernel 4.14 (msm8998 OnePlus trees) — GPL-2.0
- `zero-kernel` build orchestrator — <https://github.com/seppzer0/zero-kernel>

## License

GPL-2.0, inherited from the Linux kernel (`COPYING`). Every file keeps its
original copyright headers; this branch adds no new licensing terms.
