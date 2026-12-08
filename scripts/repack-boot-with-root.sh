#!/usr/bin/env bash
#
# repack-boot-with-root.sh
#
# Rebuild a boot image that keeps the Magisk patch and adds this project's
# kernel plus its out-of-tree WiFi modules to the ramdisk.
#
# Why: root lives in the boot ramdisk (magiskinit -> magiskd), not in the
# kernel. Restoring a stock boot image to recover from a bad flash removes
# root even though /data/adb and the Magisk app stay installed, and any image
# built from that stock boot (stock + new kernel + modules) is rootless too.
# If you keep a copy of the *patched* boot before flashing, this script merges
# the new kernel and the modules into it, so a single flash gives you root and
# the drivers.
#
# Requirements
#   - magiskboot: set MAGISKBOOT=/path/to/magiskboot, or extract it from the
#     Magisk APK (lib/x86_64/libmagiskboot.so on an x86_64 host,
#     lib/arm64-v8a/libmagiskboot.so on arm64).
#   - kernel: Image.gz-dtb produced by this tree.
#   - modules: the .ko files built by the same tree (vermagic must match).
#
# Usage
#   scripts/repack-boot-with-root.sh \
#     --boot patched-boot.img \
#     --kernel out/arch/arm64/boot/Image.gz-dtb \
#     --modules out/drivers/net/wireless/realtek/rtl8812au/88XXau.ko \
#               out/drivers/net/wireless/realtek/rtl88x2bu/88x2bu.ko \
#               out/drivers/net/wireless/realtek/rtl8821cu/8821cu.ko \
#     --out boot-root.img
#
# Flash the result with fastboot (bootloader unlocked):
#   adb reboot bootloader && fastboot flash boot boot-root.img && fastboot reboot
# or with a recovery that accepts a raw boot image.
#
set -euo pipefail

die() { echo "error: $*" >&2; exit 1; }
say() { echo "==> $*"; }

BOOT="" KERNEL="" OUT="boot-root.img" MODULES=()
while [ $# -gt 0 ]; do
  case "$1" in
    --boot)    BOOT="$2"; shift 2 ;;
    --kernel)  KERNEL="$2"; shift 2 ;;
    --modules) shift; while [ $# -gt 0 ] && [ "${1#--}" = "$1" ]; do MODULES+=("$1"); shift; done ;;
    --out)     OUT="$2"; shift 2 ;;
    -h|--help) sed -n '2,40p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) die "unknown argument: $1" ;;
  esac
done

# Resolve every path before changing directory, so relative arguments keep
# working after the script moves into its temporary workspace.
BOOT="$(realpath "$BOOT" 2>/dev/null || echo "$BOOT")"
KERNEL="$(realpath "$KERNEL" 2>/dev/null || echo "$KERNEL")"
OUT="$(realpath -m "$OUT")"
_abs=()
for _ko in "${MODULES[@]}"; do _abs+=("$(realpath "$_ko" 2>/dev/null || echo "$_ko")"); done
MODULES=("${_abs[@]}")

[ -n "$BOOT" ]   || die "--boot is required (a Magisk-patched boot image)"
[ -n "$KERNEL" ] || die "--kernel is required (Image.gz-dtb)"
[ ${#MODULES[@]} -gt 0 ] || die "--modules needs at least one .ko"
[ -f "$BOOT" ]   || die "boot image not found: $BOOT"
[ -f "$KERNEL" ] || die "kernel not found: $KERNEL"

MB="${MAGISKBOOT:-}"
if [ -z "$MB" ]; then
  for c in ./magiskboot /tmp/magiskboot64 /tmp/magiskboot "$(command -v magiskboot || true)"; do
    [ -n "$c" ] && [ -x "$c" ] && { MB="$c"; break; }
  done
fi
[ -n "$MB" ] || die "magiskboot not found (set MAGISKBOOT=/path/to/magiskboot)"

# cpio inspection: magiskboot's own ls/extract do not list large entries, so
# parse the newc archive directly.
cpio_has() {  # $1 = cpio file, $2 = substring of an entry name
  python3 - "$1" "$2" <<'PY'
import sys
data = open(sys.argv[1], "rb").read()
needle = sys.argv[2].encode()
off = 0
while off + 110 <= len(data) and data[off:off + 6] == b"070701":
    f = [int(data[off + 6 + 8 * i: off + 14 + 8 * i], 16) for i in range(13)]
    nsize, fsize = f[11], f[6]
    name = data[off + 110: off + 110 + nsize - 1]
    if needle in name:
        sys.exit(0)
    off += 110 + nsize
    off = (off + 3) & ~3
    off += fsize
    off = (off + 3) & ~3
sys.exit(1)
PY
}

W="$(mktemp -d)"
trap 'rm -rf "$W"' EXIT
cp "$BOOT" "$W/boot.img"
cd "$W"

say "unpacking the boot image"
"$MB" unpack boot.img >/dev/null

say "checking that the base image carries the Magisk patch"
if cpio_has ramdisk.cpio "overlay.d/sbin/magisk"; then
  echo "    found overlay.d/sbin/magisk*"
elif cpio_has ramdisk.cpio ".backup/.magisk"; then
  echo "    found .backup/.magisk"
else
  die "this boot image has no Magisk patch: it would boot without root.
       Use a boot image patched by the Magisk app, or patch the result
       afterwards with the app."
fi

say "replacing the kernel"
cp "$KERNEL" kernel
REL="$(cat /proc/sys/kernel/osrelease 2>/dev/null || true)"

say "collecting the modules"
mkdir -p mods
: > modules.load
: > modules.dep
STRIP="$(command -v llvm-strip || command -v strip || true)"
for ko in "${MODULES[@]}"; do
  [ -f "$ko" ] || die "module not found: $ko"
  name="$(basename "$ko")"
  cp "$ko" "mods/$name"
  if [ -n "$STRIP" ]; then "$STRIP" --strip-debug "mods/$name" 2>/dev/null || true; fi
  printf '%s\n' "$name" >> modules.load
  printf '%s:\n' "$name" >> modules.dep
  vm="$(strings "mods/$name" | grep -oE 'vermagic=[^ ]+' | head -1 | cut -d= -f2 || true)"
  echo "    $name (${vm:-vermagic unknown})"
done

# All modules must share the kernel's vermagic, or insmod will refuse them.
KVER="$(strings kernel | grep -oE 'Linux version [^ ]+' | head -1 | awk '{print $3}' || true)"
if [ -n "$KVER" ]; then
  for ko in mods/*.ko; do
    vm="$(strings "$ko" | grep -oE 'vermagic=[^ ]+' | head -1 | cut -d= -f2 || true)"
    [ "$vm" = "$KVER" ] || say "WARNING: $(basename "$ko") vermagic '$vm' != kernel '$KVER'"
  done
fi

say "adding modules.load, modules.dep and the modules to the ramdisk"
"$MB" cpio ramdisk.cpio "mkdir 0755 lib" >/dev/null 2>&1 || true
"$MB" cpio ramdisk.cpio "mkdir 0755 lib/modules" >/dev/null 2>&1 || true
for ko in mods/*.ko; do
  "$MB" cpio ramdisk.cpio "add 0644 lib/modules/$(basename "$ko") $PWD/$ko" >/dev/null
done
"$MB" cpio ramdisk.cpio "add 0644 lib/modules/modules.load $PWD/modules.load" >/dev/null
"$MB" cpio ramdisk.cpio "add 0644 lib/modules/modules.dep $PWD/modules.dep" >/dev/null

say "verifying the resulting ramdisk"
missing=0
cpio_has ramdisk.cpio "lib/modules/modules.load" || { echo "    MISSING modules.load"; missing=1; }
cpio_has ramdisk.cpio "lib/modules/modules.dep"  || { echo "    MISSING modules.dep"; missing=1; }
for ko in mods/*.ko; do
  cpio_has ramdisk.cpio "lib/modules/$(basename "$ko")" || { echo "    MISSING $(basename "$ko")"; missing=1; }
done
[ "$missing" -eq 0 ] || die "the ramdisk is incomplete; refusing to write an image"

say "repacking"
"$MB" repack boot.img "$OUT" >/dev/null
echo
echo "boot image written to: $OUT"
echo "flash it with:"
echo "  adb reboot bootloader && fastboot flash boot $OUT && fastboot reboot"
echo
echo "after boot, check:"
echo "  adb shell /debug_ramdisk/su -c id                  # uid=0"
echo "  adb shell 'ls /sys/module | grep -iE \"^88|^8821\"'   # modules loaded"
