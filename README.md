# Monochrome Essential

Garmin vivoactive 6 向けの Connect IQ ウォッチフェイスです。黒背景に大きい時刻、日付、6つのメトリクス、バッテリー残量、GARMINロゴを表示します。

## Target

- Device: vivoactive 6
- Type: Watch Face
- Minimum API: 4.2.0
- Languages: Japanese, English

## Display

- Top: date and day of week
- Center: 12-hour time, AM/PM, seconds
- Metrics:
  - Heart rate
  - Body Battery
  - Calories
  - Steps
  - Weather temperature with condition icon
  - Active minutes
- Bottom:
  - Battery gauge and percentage
  - Charging state uses a lightning-style icon inside the battery gauge
  - GARMIN logo

Metric values use compact notation for large numbers, for example `1.0K`.

## Data Sources

- Time/date: `Toybox.System`, `Toybox.Time.Gregorian`
- Steps, calories, active minutes: `Toybox.ActivityMonitor`
- Heart rate, Body Battery: `Toybox.SensorHistory`
- Weather temperature and condition: `Toybox.Weather`
- Battery and charging state: `Toybox.System.getSystemStats()`

If a sensor or weather value cannot be read, the watch face displays `--` or `0` depending on the field.

## Assets

Icons are PNG bitmap resources under `resources/drawables`.

- Metric icons: `icon_*.png`
- Weather icons: `weather_00.png` through `weather_53.png`
- GARMIN logo: `garmin_logo.svg`
- Drawable registration: `resources/drawables/drawables.xml`

Bitmap resources are configured with `dithering="none"` to reduce noisy rendering on device.

## Build

This project expects a Garmin developer key at:

```text
developer_key
```

The key is intentionally ignored by Git.

Build for vivoactive 6:

```powershell
& "$env:APPDATA\Garmin\ConnectIQ\Sdks\connectiq-sdk-win-9.1.0-2026-03-09-6a872a80b\bin\monkeyc.bat" -f monkey.jungle -o bin\watchface02.prg -y developer_key -d vivoactive6 -w -l 3
```

For simulator builds, use `vivoactive6_sim` as the device id.

## Install On Device

1. Build the `.prg` file.
2. Connect the watch by USB.
3. Copy `bin/watchface02.prg` to the watch's `GARMIN/APPS` directory.
4. Disconnect the watch safely.
5. Select the watch face from the device.

If the watch face does not appear, rebuild for `vivoactive6` rather than `vivoactive6_sim`.

## Files Not To Commit

The following are local or generated files and are excluded by `.gitignore`:

- `bin/`
- `developer_key`
- `.vscode/settings.json`
- `.vscode/launch.json`
- `*.prg`
- `*.iq`
- `*.mir`
- `*.mbc`

Do not share `developer_key`; it is the private signing key for Connect IQ builds.

## Notes

- `drawGrid()` remains in the source, but the call is commented out.
- The manifest currently uses a placeholder application id. Replace it with a unique UUID before publishing.
