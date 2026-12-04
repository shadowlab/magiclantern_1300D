#!/bin/bash
# Build an SD card image for qemu-eos from an ML build zip, without
# guestmount/FUSE (works in containers).
#
# usage: make_sd_image.sh <magiclantern.zip> <out_dir>
#   -> <out_dir>/sd.qcow2 and <out_dir>/cf.qcow2
#
# Starts from ML's base image (platform/sd.qcow2.xz, already has the
# EOS_DEVELOP / BOOTDISK markers), copies the zip contents into its first
# FAT partition with mtools, and converts back to qcow2.
set -euo pipefail
ZIP=$(realpath "$1"); OUT=$(realpath -m "$2")
ML=${ML_DIR:-$(realpath "$(dirname "$0")/../..")}
QEMU_IMG=${QEMU_IMG:-${QEMU_BUILD:?set QEMU_BUILD to your qemu-eos build dir}/qemu-img}
mkdir -p "$OUT"; T=$(mktemp -d); trap 'rm -rf "$T"' EXIT

xz -dc "$ML/platform/sd.qcow2.xz" > "$T/base.qcow2"
"$QEMU_IMG" convert -O raw "$T/base.qcow2" "$T/sd.raw"

# offset of partition 1 from the MBR (LBA at 0x1C6, 512-byte sectors)
LBA=$(python3 -c "import struct,sys;d=open(sys.argv[1],'rb').read(512);print(struct.unpack_from('<I',d,0x1C6)[0])" "$T/sd.raw")
export MTOOLS_SKIP_CHECK=1
IMG="$T/sd.raw@@$((LBA*512))"

mdel -i "$IMG" ::/autoexec.bin 2>/dev/null || true
mdeltree -i "$IMG" ::/ML 2>/dev/null || true
mkdir "$T/zip" && (cd "$T/zip" && unzip -q "$ZIP")
mcopy -s -o -i "$IMG" "$T/zip/"* ::/
mdir -i "$IMG" ::/ | grep -iE "autoexec|ML " || true

"$QEMU_IMG" convert -O qcow2 "$T/sd.raw" "$OUT/sd.qcow2"
cp "$OUT/sd.qcow2" "$OUT/cf.qcow2"
echo "wrote $OUT/sd.qcow2 and $OUT/cf.qcow2"
