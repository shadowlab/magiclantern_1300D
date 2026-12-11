Magic Lantern for the Canon EOS 1300D (Rebel T6)
================================================

This is a port of [Magic Lantern](https://www.magiclantern.fm/) (ML) to the
Canon EOS 1300D / Rebel T6, running on **Canon firmware 1.1.0**.

Magic Lantern is not a modified firmware. It is an independent program that
loads from the memory card each time the camera starts and runs alongside
Canon's own software. Remove the card, and the camera behaves exactly as before.

> **Use at your own risk.** This is a development port, tested on a single camera.

What this port brings
---------------------

- **Magic Lantern on the 1300D:** the ML menu, overlays (zebras, histograms),
  focus tools, intervalometer, bracketing and more.
- **Silent pictures:** DNG photos taken from LiveView, with no
  shutter movement.
- **RAW video:** 10-bit RAW recording with `mlv_lite`, continuous at 960×408,
  and in-camera playback with `mlv_play`.
- **SD card benchmark:** on first start, opening the ML menu offers to measure your
  card and then marks any RAW video settings the card is too slow for with yellow text.
- **3x3 720p:** a `crop_rec` mode with square RAW pixels at
  40 fps, set up automatically.
- **Automatic builds:** every merged change is built and published as a
  ready-to-install zip.

Everything listed under [Confirmed working](#confirmed-working) has been tried
on a real 1300D. For the technical details behind each feature, see the
[pull request history](#pull-request-history).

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
  fills. Cards tested in this camera write 17 to 22 MB/s, which is not enough
  for those modes. See [SD card benchmark](#sd-card-benchmark) to find your
  card's limit.
- With RAW video enabled, there is no BUSY screen while idle, and the ML menu
  still opens.
- Canon shows its BUSY message while a clip is being saved. This is normal.

### Dual ISO (`dual_iso` module)

- Half of the sensor lines are read at a second ISO, for more dynamic range.
  Turn it on in the **Expo** menu.
- Works for photos and for RAW video (`mlv_lite`) in 1080p and 720p. Tested on
  the camera with base ISO 100 and recovery ISO 1600.
- Photos must be set to **RAW** image quality, and video needs RAW video turned
  on. It does nothing for JPEG or H.264.
- The base ISO (Canon's) and the recovery ISO must be different. ISO 100 is only
  available when Highlight Tone Priority is off.
- The files need converting afterwards, for example with `cr2hdr` for photos or
  MLV App for clips.
- Details: [#9](https://github.com/shadowlab/magiclantern_1300D/pull/9).

### Automatic SD card benchmark

This is new in this port; standard Magic Lantern doesn't do it. RAW video
writes every frame uncompressed, so the card's write speed decides which sizes
and bit depths can record without stopping. This port measures your card and
uses the result in the RAW video menu.

- **The first time you open the ML menu**, a full-screen question asks
  *"Benchmark your SD card to determine max video quality?"* Choose YES or NO
  with LEFT/RIGHT and press SET.
  - **YES** runs a one-minute read and write test. It writes a temporary file
    in `DCIM`, deletes it afterwards, and saves a screenshot of the result
    (`BENCH*.BMP`). A message then shows the card's write speed.
  - **NO** skips the test.
  - Either way, the question is not asked again.
- **To measure again**, for example after changing cards, run
  **Debug → Benchmarks → Card Benchmarks → Quick R/W benchmark**. The new
  result replaces the old one. The limits apply to the last card measured.
- **In Movie → RAW video**, any setting that needs more than the card can write
  is greyed, and the status line shows the speed it needs next to the card's
  speed. You can still choose it and try. Settings close to the limit get a
  yellow note: they may record for a while and then stop.
- Speeds are shown as ML's RAW video menu counts them (1 MB = 1,048,576
  bytes). The benchmark screen counts 1 MB as 1,000,000 bytes, so its number is
  about 5% higher.
- Measured so far: a Samsung 32 GB Class 6 card writes about 17 MB/s, and a
  PNY 32 GB Class 10 U1 card about 21 MB/s. With the PNY card, 10-bit RAW at
  23.976 fps should record continuously up to about 1216×544 (estimated from
  its speed, not yet recorded).
- The `bench`, `mlv_lite` and `mlv_play` modules are enabled in a fresh
  install, so the question and the RAW video menus are there from the first
  start.

### MLV playback (`mlv_play` module)

- Press **Play** to review: MLV clips on the card show up and play like
  Canon's own files. `mlv_play` is enabled by default; the File Manager isn't
  needed.
- 10-bit clips play in colour.
- Playback is slow, because every frame is converted and drawn in software. The
  **half** quality setting, the default, draws every second line and is
  noticeably faster.

### 3x3 720p (`crop_rec` module)

In the 720p 50/60 fps modes, the camera normally reads only every 5th sensor
line, which makes RAW pixels squashed. This mode reads every 3rd line instead,
so RAW pixels are square.

- It runs at **40 fps**, because the taller frame doesn't fit at 60 fps. The
  frame rate is set for you.
- Tested on the camera: LiveView, H.264 and RAW (960×408 10-bit, mlv_lite)
  all record cleanly at 40 fps.
- By default, RAW covers the upper part of the frame (up to 1728×692). To
  get the full frame, turn on the advanced entries in the crop_rec submenu
  and set **1300D RAW height** to 1150. Heights of 800, 900, 1000 and 1150
  lines were tested on the camera. The card can't keep up with frames that
  tall at full width, so use a smaller width, such as 960, for continuous
  recording. The SD card benchmark greys out sizes your card can't write.
- Details: [#4](https://github.com/shadowlab/magiclantern_1300D/pull/4),
  [#5](https://github.com/shadowlab/magiclantern_1300D/pull/5),
  [#6](https://github.com/shadowlab/magiclantern_1300D/pull/6),
  [#7](https://github.com/shadowlab/magiclantern_1300D/pull/7).

### Troubleshooting

- **Debug → Save console log** writes the last part of ML's console output to
  `ML/CONSOLE.LOG`. Include this file when you report a problem.
- **Debug → Dump ROM** still works if a ROM backup is needed. The automatic
  backup at startup is turned off on this camera.

Not available or not yet tried
------------------------------

- **Mirror lockup:** not available, because the 1300D has no mirror lockup
  setting.
- **Audio controls:** not available, because the camera has no microphone or
  headphone jacks.
- **Firmware 1.2.0:** not yet supported.

Pull request history
--------------------

Each pull request describes what changed and how it was tested, including
firmware addresses, register values and camera test results. The full list is
on the [pull requests page](https://github.com/shadowlab/magiclantern_1300D/pulls?q=is%3Apr).

| PR | What it brought |
| --- | --- |
| [#1](https://github.com/shadowlab/magiclantern_1300D/pull/1) | The original port: firmware 1.1.0 support, silent pictures, RAW video and the movie-mode boot fix |
| [#2](https://github.com/shadowlab/magiclantern_1300D/pull/2) | Automatic builds and releases |
| [#3](https://github.com/shadowlab/magiclantern_1300D/pull/3) | This README's list of confirmed features |
| [#4](https://github.com/shadowlab/magiclantern_1300D/pull/4) | Lets ML hook Canon's code on the 1300D, which `crop_rec` needs, and faster builds |
| [#5](https://github.com/shadowlab/magiclantern_1300D/pull/5) | First working 3x3 720p, with the sensor experiments behind it |
| [#6](https://github.com/shadowlab/magiclantern_1300D/pull/6) | Automatic 40 fps in 3x3 720p and the RAW height option |
| [#7](https://github.com/shadowlab/magiclantern_1300D/pull/7) | Removes the temporary tuning tools from `crop_rec` |
| [#8](https://github.com/shadowlab/magiclantern_1300D/pull/8) | This README's summary and pull request history |
| [#9](https://github.com/shadowlab/magiclantern_1300D/pull/9) | `dual_iso` for the 1300D, photos and RAW video |
| [#10](https://github.com/shadowlab/magiclantern_1300D/pull/10) | SD card benchmark on first start; RAW video settings too fast for the card are greyed out; `bench`, `mlv_lite` and `mlv_play` enabled by default |
| [#11](https://github.com/shadowlab/magiclantern_1300D/pull/11) | This README's SD card benchmark section, and MLV playback from the Play button |
| [#12](https://github.com/shadowlab/magiclantern_1300D/pull/12) | `crop_rec` 3x3 720p moves from Experimental to Confirmed working |
| [#13](https://github.com/shadowlab/magiclantern_1300D/pull/13) | SD card benchmark section: how to measure again now follows the first-run question |

Emulator
--------

`contrib/qemu-1300d/` has scripts to run this port in the
[qemu-eos](https://github.com/reticulatedpines/qemu-eos) emulator. You need
your own ROM dump. ROM dumps are Canon's copyrighted firmware and are never
included in this repository.

Credits
-------

This port is built on the [Magic Lantern](https://www.magiclantern.fm/) project
and its contributors, and on critix's earlier 1300D port.
