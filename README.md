Magic Lantern for the Canon EOS 1300D (Rebel T6)
================================================

This is a port of [Magic Lantern](https://www.magiclantern.fm/) (ML) to the
Canon EOS 1300D / Rebel T6, running on **Canon firmware 1.1.0**.

Magic Lantern is not a modified firmware. It is an independent program that
loads from the memory card each time the camera starts and runs alongside
Canon's own software. Remove the card, and the camera behaves exactly as before.

> **Use at your own risk.** This is a development port, tested on a single camera.

Download
--------

The newest build of `1300D_1.1.0` is always available at:

https://github.com/shadowlab/magiclantern_1300D/releases/latest/download/magiclantern-1300D.110.zip

Every change merged into `1300D_1.1.0` is built automatically and published on
the [Releases](https://github.com/shadowlab/magiclantern_1300D/releases) page.

Before you install:

- **Firmware 1.1.0 only.** Check your firmware version in the Canon menu.
  Firmware 1.2.0 is not supported yet. It has not been tested, so no 1.2.0 build
  is published.
- **Prepared card.** You need a card prepared for Magic Lantern (the camera's
  boot flag enabled and the card made bootable). Unzip the release onto it.

Confirmed working
-----------------

Everything below has been checked on a 1300D running firmware 1.1.0.

### Startup and menus

- The camera boots with ML in photo and movie mode, including from a freshly
  prepared card.
- Settings are kept across restarts, and shutdown is clean.
- Opening the ML menu: press **Av** in photo or movie mode.
- Arrow and SET shortcuts work. Press **DISP** to toggle them.
- ISO menu: when Highlight Tone Priority is on, ISO 200 is the lowest setting,
  and HTP shows in the LiveView info bar.
- The Free Memory screen works.

### Overlays and focus

- Zebras and the histogram, both the normal one and the RAW-based one.
- Trap focus and focus patterns.
- Follow Focus, Rack Focus and Focus Stacking.
- Focus box options: fast movement and snap points.

### Shooting

- Intervalometer, Advanced Bracket and Bulb Timer.
- Expo Override.
- Movie REC key and Bit Rate.
- Quick Zoom and the playback-mode actions.
- The `ettr` and `autoexpo` modules: LiveView, movie recording and image review
  all work with them loaded.

### Silent pictures (`silent` module)

- Silent DNG pictures in photo LiveView, movie LiveView and 5x zoom.
- Colour, black level and image framing are correct.

### RAW video (`mlv_lite` module)

- **960×408, 10-bit, 29.97 fps records continuously.**
- 14-bit, or anything 1280 wide, records only a few seconds before the buffer
  fills. The camera's card interface writes about 17 MB/s, which is not enough
  for those modes.
- With RAW video enabled, there is no BUSY screen while idle, and the ML menu
  still opens.
- Canon shows its BUSY message while a clip is being saved. This is normal.

### MLV playback (`mlv_play` module)

- Play MLV clips in the camera from **Debug → File Manager**: open
  `DCIM/100CANON`, select a clip and choose **View**.
- 10-bit clips play in colour.
- Playback is slow, because every frame is converted and drawn in software. The
  **half** quality setting, the default, draws every second line and is
  noticeably faster.

### Troubleshooting

- **Debug → Save console log** writes the last part of ML's console output to
  `ML/CONSOLE.LOG`. Include this file when you report a problem.
- **Debug → Dump ROM** still works if a ROM backup is needed. The automatic
  backup at startup is turned off on this camera.

Experimental
------------

- **`crop_rec` (3x3 720p):** in the 720p 50/60 fps modes, this reads every
  3rd sensor line instead of every 5th, so RAW pixels are square.
  - The full sensor height doesn't fit in a 60 fps frame, so this mode runs
    at **40 fps**. The frame rate is set automatically.
  - Tested on the camera: LiveView, H.264 and RAW (960×408 10-bit, mlv_lite)
    record cleanly at 40 fps.
  - By default, RAW covers the upper part of the frame (up to 1728×692).
    In the crop_rec submenu, turn on the advanced entries and set
    **1300D RAW height** to 1150 to get the full frame. It was tested on the
    camera at 800, 900, 1000 and 1150 lines. Frames that tall need more
    than the card can write, so continuous recording needs a smaller size,
    such as 960 wide.
  - While it is active, it logs extra sensor information to the console for
    tuning.

Not available or not yet tried
------------------------------

- **Mirror lockup:** not available, because the 1300D has no mirror lockup
  setting.
- **Audio controls:** not available, because the camera has no microphone or
  headphone jacks.
- **`dual_iso`:** not yet ported.
- **Firmware 1.2.0:** not yet supported.

Technical details
-----------------

The firmware addresses, memory changes and per-feature details are in the
original port pull request:
[shadowlab/magiclantern_1300D#1](https://github.com/shadowlab/magiclantern_1300D/pull/1).

`contrib/qemu-1300d/` has scripts to run this port in the
[qemu-eos](https://github.com/reticulatedpines/qemu-eos) emulator. You need
your own ROM dump. ROM dumps are Canon's copyrighted firmware and are never
included in this repository.

Credits
-------

This port is built on the [Magic Lantern](https://www.magiclantern.fm/) project
and its contributors, and on critix's earlier 1300D port.
