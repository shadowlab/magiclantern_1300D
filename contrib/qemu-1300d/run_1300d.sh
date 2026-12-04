#!/bin/bash
# Headless qemu-eos run of the Canon 1300D with screenshots.
#
# usage: run_1300d.sh [--boot] [seconds] [shots_dir]
#   --boot      run autoexec.bin from the SD image (ML); otherwise Canon fw only
#   seconds     how long to run before final screenshot (default 30)
#
# env: QEMU_BUILD (qemu-eos-build dir), ROM_DIR (contains 1300D/ROM0.BIN,ROM1.BIN),
#      DISK_DIR (sd.qcow2/cf.qcow2), EXTRA (extra qemu args, e.g. "-d debugmsg")
#      KEYS  space-separated qemu sendkey names sent after the run, one
#            screenshot after each (k1.png, k2.png...), e.g. KEYS="delete down down"
#            (delete = Erase/Av = opens ML menu)
set -uo pipefail
BOOT=0; [ "${1:-}" = "--boot" ] && { BOOT=1; shift; }
SECS=${1:-30}; SHOTS=$(realpath -m "${2:-./shots}")
QEMU_BUILD=${QEMU_BUILD:?set QEMU_BUILD to your qemu-eos build dir}
ROM_DIR=${ROM_DIR:?set ROM_DIR to the folder holding 1300D/ROM0.BIN and ROM1.BIN}
ML_DIR=${ML_DIR:-$(realpath "$(dirname "$0")/../..")}
DISK_DIR=${DISK_DIR:-$ML_DIR/platform/1300D.110/build}
mkdir -p "$SHOTS"; MON=$(mktemp -u /tmp/qemu1300d.XXXX.sock)

if [ ! -f "$DISK_DIR/sd.qcow2" ]; then
  # Canon-only run: plain base image
  DISK_DIR=$(mktemp -d); xz -dc $ML_DIR/platform/sd.qcow2.xz > "$DISK_DIR/sd.qcow2"
  cp "$DISK_DIR/sd.qcow2" "$DISK_DIR/cf.qcow2"
fi

QEMU_EOS_WORKDIR="$ROM_DIR" "$QEMU_BUILD/arm-softmmu/qemu-system-arm" \
  -drive if=sd,file="$DISK_DIR/sd.qcow2" -drive if=ide,file="$DISK_DIR/cf.qcow2" \
  -chardev socket,server,nowait,path="$MON",id=monsock -mon chardev=monsock,mode=readline \
  -name 1300D -M 1300D,firmware=boot=$BOOT -display none ${EXTRA:-} \
  > "$SHOTS/qemu.log" 2>&1 &
PID=$!

mon() { python3 - "$MON" "$1" <<'EOF'
import socket,sys,time
s=socket.socket(socket.AF_UNIX); s.connect(sys.argv[1]); s.send((sys.argv[2]+"\n").encode()); time.sleep(0.5); s.close()
EOF
}
for i in $(seq 1 50); do [ -S "$MON" ] && break; sleep 0.2; done
step=$(( SECS / 3 )); [ $step -lt 1 ] && step=1
for t in $(seq $step $step $SECS); do
  sleep $step; kill -0 $PID 2>/dev/null || break
  mon "screendump $SHOTS/t${t}.ppm"
done
n=0; for k in ${KEYS:-}; do
  kill -0 $PID 2>/dev/null || break; n=$((n+1))
  mon "sendkey $k"; sleep ${KEY_DELAY:-2}; mon "screendump $SHOTS/k${n}.ppm"
done
mon "quit" 2>/dev/null; sleep 1; kill $PID 2>/dev/null; rm -f "$MON"
for f in "$SHOTS"/*.ppm; do [ -f "$f" ] && python3 -c "from PIL import Image;import sys;Image.open(sys.argv[1]).save(sys.argv[1][:-4]+'.png')" "$f" && rm "$f"; done
echo "screenshots + qemu.log in $SHOTS"
