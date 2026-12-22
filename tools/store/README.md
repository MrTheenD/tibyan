# Store screenshots

Real captures of the app, composed into each store's frames with a Changa headline.

## 1. Capture

`integration_test/store_shots_test.dart` sets the «مخطوطة» look, light mode, Surah Al-Kahf (page 293), Cairo for the prayer times and a reader with some history. It then prints each screen as base64 lines. `join_shots.py` turns those lines into PNG files named `<lang>-<NN-screen>.png`. `capture.sh` runs both, in Arabic and English:

```bash
tools/store/capture.sh <device> <out> [--dart-define=SHOTS_ONLY=09-qibla,...] \
  [--dart-define=SHOTS_SIZE=raw-desktop=2880x1800+0,raw-duo=2034x1398+48]
```

- **`SHOTS_SIZE`** draws the app off screen at 2 pixels per point, once per `<folder>=<w>x<h>+<status bar px>`. This makes tablet and desktop sizes from any device. An empty first entry is the device's own screen.
- **Run on a test install.** The test overwrites the app's own settings. On Android, change the applicationId to `app.tibyan.tibyan.test` in a copy of the tree, and grant it notifications, or the home card says that the adhan is blocked. On iOS, use a dedicated simulator.
- **Desktop shots come from the iPad simulator.** That run uses the same wide layout as the desktop. A real macOS run would overwrite the installed Mac app's sandboxed data.
- **The tafsir audio is off during the run.** Its credit line says «بلا إعلانات ولا ربح», which stores refuse in an image.

| Raw folder | Device | Size |
|---|---|---|
| `raw-iphone` | iPhone simulator | its own |
| `raw-android` | Android emulator | its own |
| `raw-tab7`, `raw-tab10` | Android emulator | `1200x1920+48`, `1600x2560+48` |
| `raw-ipad-land` | iPad simulator | `2752x2064+48` |
| `raw-desktop` | iPad simulator | `2880x1800+0` |
| `raw-mac` | iPad simulator | `2880x1738+0` (the part under the notch) |
| `raw-duo` | iPad simulator | `2034x1398+48` |

## 2. Compose

```bash
tools/store/compose_all.sh <shots>                       # every set, under <shots>/sets
python3 tools/store/compose_art.py <shots> <out>         # Play's banner, Microsoft's heroes
python3 tools/store/site_screens.py <shots>              # the site's and the README's screens
```

## Videos

`record.sh <device> <out> <ar|en> <width> [flags]` records the scenes of `integration_test/store_video_test.dart`; `compose_videos.py` cuts them into Apple's previews, the trailers and the site's transparent hero (see its header). They have no sound: no music, ever.

## App Store Connect

`asc_media.py <sets> <videos>` replaces the images and previews of the version being prepared. Apple only takes new images with a new version.

## 3. Upload to Google Play

```bash
python3 tools/store/play_screenshots.py --check
python3 tools/store/play_screenshots.py --sets <shots>/sets --art <shots>/art   # everything, one edit
python3 tools/store/play_screenshots.py --type phoneScreenshots \
  --dir ar=<shots>/play-phone-8/ar --dir en-US=<shots>/play-phone-8/en \
  --pick 01,02,03,04,05,06,07,08
```

Use `sevenInchScreenshots` and `tenInchScreenshots` for the tablet sets, and `wearScreenshots --ext png` for the watch (see `docs/WATCH.md`). The script replaces every image of that type in each language you list, then commits the edit.

## In the repo

Only these sets are kept in the repo:

- `docs/brand/store/templates/<device>/<size>/NN.jpg` for iPhone 1206×2622, the foldable 1398×2034, iPad 2752×2064 and Mac 2880×1800 (Arabic).
- `docs/brand/store/microsoft/screenshots/` for the Microsoft Store (Arabic and English PNG).

The other sets stay outside the repo, in the `<shots>` folder.
