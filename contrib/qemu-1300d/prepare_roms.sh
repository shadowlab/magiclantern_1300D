#!/bin/bash
# Turn ML ROM dumps (ML/LOGS/ROM0.BIN, ROM1.BIN) into a qemu-eos ROM folder.
#
# usage: prepare_roms.sh <dir with ROM0.BIN + ROM1.BIN> <out_dir>
#   -> <out_dir>/1300D/ROM0.BIN, ROM1.BIN   (use <out_dir> as ROM_DIR)
#
# The 1300D's ML ROM1 dump has the bootloader at offset 0x10000, while the
# top 64K (0xFFFF0000, where DIGIC 4 starts executing) reads as 0xFF.
# Copy the bootloader to the top so the emulated CPU can boot.
# Never commit ROM files: they are Canon's copyrighted firmware.
set -euo pipefail
IN=$(realpath "$1"); OUT=$(realpath -m "$2")/1300D
mkdir -p "$OUT"
cp "$IN/ROM0.BIN" "$OUT/ROM0.BIN"
python3 - "$IN/ROM1.BIN" "$OUT/ROM1.BIN" <<'PY'
import sys
d = bytearray(open(sys.argv[1], 'rb').read())
assert len(d) == 0x2000000, "expected a 32 MB ROM1 dump"
top, boot = 0x1FF0000, 0x10000
if d[top:top+0x10000] == b'\xff' * 0x10000:
    d[top:top+0x10000] = d[boot:boot+0x10000]
    print("copied bootloader 0x10000 -> 0x1FF0000")
else:
    print("top 64K already populated, left as is")
open(sys.argv[2], 'wb').write(d)
PY
echo "ROM_DIR=$(dirname "$OUT")"
