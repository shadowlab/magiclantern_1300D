# Canon 1300D (fw 1.1.0) in QEMU

Headless helper scripts for testing 1300D.110 builds in
[qemu-eos](https://github.com/reticulatedpines/qemu-eos) (branch `qemu-eos-v4.2.1`)
before putting them on a camera. Tested in a Linux container, with no FUSE or guestmount needed.

**No ROMs are included. Never commit ROM files to this repository.**
Dump them from your own camera with ML (Debug → Dump ROM and RAM).

## One-time setup

1. Build qemu-eos (arm-softmmu) and set `QEMU_BUILD` to its build directory.
   A configure that works without network submodules:
   `--target-list=arm-softmmu --enable-plugins --disable-docs --enable-vnc --disable-gtk --disable-sdl --disable-werror --disable-git-update --enable-capstone=system`.
   Then run `make GIT_SUBMODULES=`.
2. Run `prepare_roms.sh <folder with ROM0.BIN ROM1.BIN> <rom_dir>`.
   This copies the bootloader to the top of ROM1. It sits at offset 0x10000 in the dump, but the CPU starts at 0xFFFF0000.
3. Install `mtools`, `unzip`, `xz` and python3 with Pillow.

## Running

```
export QEMU_BUILD=... ROM_DIR=<rom_dir>
cd platform/1300D.110 && make
../../contrib/qemu-1300d/make_sd_image.sh build/magiclantern.zip build
KEYS="delete right" ../../contrib/qemu-1300d/run_1300d.sh --boot 30 /tmp/shots
```

- `--boot` runs autoexec.bin. Leave it out to run Canon firmware only.
- Screenshots `t*.png` are taken during the run, and `k*.png` after each key in `KEYS`.
  Keys use qemu `sendkey` names. `delete` is the Erase/Av button and opens the ML menu.
  The arrow keys, `ret` (SET) and `m` (MENU) also work.
- `qemu.log` has DryOS debug messages, MPU traffic and ASSERTs.
- Set `EXTRA="-s -S"` to attach `gdb-multiarch` (`set architecture armv5te`, `target remote :1234`).

## Known harmless log noise (also seen with Canon firmware only)

`ILLEGAL PARAM SIZE ID = 0x80010004`, `[SDIO] Error`, `[SD] ERROR UNEXPECTED ERROR`.
