# Changelog

MMP3 ships one APK per build. The build number is three things at once: the CI
run number, the Android `versionCode`, and the tag name. Build 57 is
`versionCode 57`, `versionName 1.0.57`, tag `build-57`.

**Stable release: build 57.** What it contains, and what a contribution must not
regress, is in [STABLE.md](STABLE.md).

## Where this history comes from

- The tags in this repository. Each tag points at the commit that produced that
  build, and the release carries the APK that was built from it.
- The per-build source archives committed here (`mmp3-source (N).zip`). Unpacking
  them in version order, the way the build workflow does, gives the source of
  each build; every "changed" line below comes from diffing one build's tree
  against the previous one.
- The Actions run history, which is what says whether a build shipped at all.
  A build whose run failed published no APK and is listed as not shipped.

Nothing here is written from memory. Where a build changed no application
source, this file says so instead of inventing a change.

## Builds 58 onwards

Builds 58 and later were built from the same app source as build 57. They came
from commits that changed documentation or the build configuration, not the app,
so their APKs differ from 57 only in the stamped version number. Build 57 stays
the stable release, and the build workflow no longer runs for a change that only
touches documentation, the guard script or the guard workflow.

---

## build 57 - 2027-01-02 02:29 UTC - versionCode 57, versionName 1.0.57

`b8a5a6e` Give every widget row its own line and send mode presses to the app

**The stable release.** Same source as the app described in STABLE.md.

- Changed: every widget row now gets its own line - title with the clock,
  progress, spectrum with the two mode buttons, then the transport. The 2x1
  widget is updated with only the views it declares and shows a beat that
  alternates with the playback clock instead of a static glyph. The play button
  swaps its glyph with the playing state. Shuffle and repeat presses now travel
  to the running app over `com.mb.winampclone/widget` (`lib/services/widget_commands.dart`)
  instead of the media session, so the widget and the in-app buttons set the
  same switch.
- Changed: the `androidx.media` dependency added in build 55 is gone again.
- Broke and fixed: nothing failed in CI; this build replaced the media-session
  route added in 55 within the same change.

## build 56 - 2027-01-02 02:09 UTC

`e924192` Add shuffle and repeat to the widget and drive them through the session

- No application source change from build 55. The APK was rebuilt and stamped
  `versionCode 56`; the only difference in the artifact is the build number.

## build 55 - 2027-01-02 02:05 UTC

`e924192` Add shuffle and repeat to the widget and drive them through the session

- Added: shuffle and repeat buttons in the widget's transport row, drawn grey
  when off and green when on, with the repeat glyph carrying its mode
  (off, all, one). New drawables `widget_shuffle_on/off`,
  `widget_repeat_off/all/one`.
- Changed: the widget writes the mode into the media session, so
  `androidx.media:media:1.7.0` is added to the Android build;
  `WidgetControlReceiver`, `WidgetState`, `playback_handler` and
  `player_controller` all learn about the two modes.

## build 54 - 2027-01-02 02:00 UTC

`22ae34d` Draw the widget spectrum from the analyser

- Added: `WidgetSpectrum.kt` draws the analyser's bands into a bitmap, so the
  widget shows a real spectrum.
- Changed: the ten-segment level bar added in 51 is removed and its ids go with
  it; `WidgetState` carries the bands, and the widget layouts are re-cut around
  the spectrum.

## build 53 - 2027-01-02 01:16 UTC

`7942f32` Send widget presses to the player and follow the audio session

- Changed: widget presses are routed to the running player instead of only
  sending media keys, and the widget follows the audio session so its state
  matches what is playing. Touches `VisualizerChannel`, `WidgetControlReceiver`,
  the bar and full layouts, and `lib/services/widget_bridge.dart`.

## build 52 - 2027-01-01 21:34 UTC

`4564a7f` Let the widget move with the music and sit on the wallpaper

- No application source change from build 51. Rebuilt and stamped
  `versionCode 52`.

## build 51 - 2027-01-01 21:31 UTC

`4564a7f` Let the widget move with the music and sit on the wallpaper

- Added: the widget shows the system level as ten segments (`widget_seg`,
  `widget_seg_dim`, `values/ids.xml`), and it redraws as playback moves.
- Fixed: a launcher that refuses one widget update no longer takes the app down
  with it. `updateAppWidget` is wrapped, so the refusal stays with the widget and
  the next update tries again.

## build 50 - 2027-01-01 20:56 UTC

`ec771f8` Show the screens and the poster in the readme

- No application source change. README and screenshots only.

## build 49 - 2027-01-01 20:56 UTC

`ec771f8` Show the screens and the poster in the readme

- No application source change. README and screenshots only.

## build 48 - 2027-01-01 20:46 UTC

`cca08e2` Restore the widget label string

- Fixed: the widget no longer lands on its initial layout with no track on it.
  Each layout is now updated with only the views it actually declares, because a
  `RemoteViews` action aimed at an id a layout does not have is rejected by the
  launcher and the whole update is dropped. The provider also stops choosing a
  layout from the space the launcher grants and uses the size the user picked,
  and the 4x2 card carries a clock instead of a second text line.
- Fixed: the widget label string that had gone missing is back in
  `values/strings_widget.xml`.
- Added: the golden test suite (`test/goldens/`), including the Arabic and light
  screens, and `test/failures/` with the diffs from the run that produced them.
- Not shipped: builds 45, 46 and 47 all failed in CI while this layout was being
  fixed, so no APK was published for them.

## build 44 - 2027-01-01 10:53 UTC

`4ca5501` Add files via upload

- No application source change from build 43. Rebuilt and stamped
  `versionCode 44`.

## build 43 - 2027-01-01 10:41 UTC

`4252611` Add files via upload

**Arabic and right-to-left.** This is the build the RTL rule in STABLE.md comes
from.

- Added: `lib/l10n/strings.dart` holds every word the app draws, in an English
  table and an Arabic one, and `lib/l10n/language.dart` remembers the choice.
  `Strings.direction` returns right-to-left for Arabic, and the app's
  `MaterialApp` wraps every screen in a `Directionality` that reads it.
- Added: IBM Plex Sans Arabic, three weights, with its licence file; the UI face
  switches with the language, while the LCD keeps VT323.
- Changed: every screen, the sound panel, the equaliser, the main window, the
  mini player and the spectrum moved onto the string table. Arabic counts change
  shape with the number (one, two, three to ten, eleven and up).

## build 42 - 2027-01-01 10:24 UTC

`987c031` Add files via upload

- Added: a light theme beside the dark one (`lib/theme/appearance.dart`), with
  its own designed palette rather than an inversion, threaded through the shell,
  the library and the settings screen, and a section in Settings to pick it. The
  choice is remembered.
- Changed: widgets that were built as constants are no longer constant, so a
  theme change rebuilds them with the new colours.

## build 41 - 2027-01-01 10:09 UTC

`e041369` Add files via upload

- Added: `WAKE_LOCK` permission, `android:stopWithTask="false"`, and
  `PowerChannel.kt`, so playback survives the screen going off, the app going to
  the background and the app being swiped off the recent list.
- Changed: the audio session is configured as music and its focus changes are
  recorded and printed, never obeyed by pausing - the decision to pause stays
  with the person holding the phone.

## build 40 - 2027-01-01 09:59 UTC

`377a235` Add files via upload

- Changed: the player screen's layout. The spectrum and the sound panel stop
  living inside a nested column, the sound panel appears only where the system
  reports a level the app can set, and the artwork and track lines are re-cut
  around the main window.

## build 36 - 2027-01-01 09:43 UTC

`df9bbbb` Add files via upload

- Added: release signing from the build's secrets, with a fallback to the debug
  key so a local release build still works, and `lib/app_info.dart`, which
  stamps the build number into the app so a screenshot says which build it came
  from.
- Fixed: the visualiser now attaches to the player's own audio session instead
  of session 0. The global output mix is silent on several devices, which is why
  the spectrum could sit at the floor while music played.
- Fixed: setting the system volume no longer throws where the phone refuses it;
  the channel reports `refused` and the panel says so.
- Changed: the twelve-key volume widget becomes the sound panel.

## build 35 - 2027-01-01 09:28 UTC

`6684d69` Add files via upload

- Added: the library (repository, cache, index), the song model, the queue, the
  player controller, the library, queue, settings and audio settings screens,
  the design tokens and the Winamp skin, the equaliser, the spectrum analyser and
  the display, the system volume channel, the widget bridge, the equaliser panel
  and the LED painter.
- Changed: the app stops being a single player screen and becomes the shell with
  five destinations that the README describes.

## build 32 - 2027-01-01 08:01 UTC

`e74ba8a` Add files via upload

- No application source change from build 30. Build 31 had failed in CI; this
  build shipped the same app source with the pipeline working again.

## build 30 - 2027-01-01 07:52 UTC

`25d9085` Add files via upload

- Added: `ErrorWidget.builder`, which draws the exception and its stack on the
  screen instead of the grey box a release build substitutes for a failed
  widget, and `test/shell_smoke_test.dart`, which draws the shell and walks every
  destination.
- Changed: the player screen is re-cut around the main window.

## build 29 - 2027-01-01 07:50 UTC

`2f5c235` Add files via upload

- No application source change from build 28.

## build 28 - 2027-01-01 07:39 UTC

`263f36f` Add files via upload

- No application source change from build 27.

## build 27 - 2027-01-01 07:39 UTC

`263f36f` Add files via upload

- Fixed: playback in the background. `MainActivity` now extends
  `AudioServiceActivity` instead of `FlutterActivity`, so the playback service
  runs in the app's own process and shares its engine; the audio service refuses
  to configure against an engine it cannot reach.
- Added: the widget is synced whenever the player changes, tab switches answer
  with a light haptic tick, and the four destinations stay alive off screen so
  scroll position and the library survive a tab change.

## build 26 - 2027-01-01 07:27 UTC

`a3cc1ed` Add files via upload

- No application source change from build 25.

## build 25 - 2027-01-01 07:24 UTC

`a3cc1ed` Add files via upload

- No application source change from build 24.

## build 24 - 2027-01-01 07:25 UTC

`a3cc1ed` Add files via upload

- No application source change from build 23.

## build 23 - 2027-01-01 07:21 UTC

`a3cc1ed` Add files via upload

- Added: the Sora typeface and its licence.
- Changed: album art lookup gained a fourth source - a cover image sitting in the
  track's own folder, looked up once per folder - behind the embedded picture,
  the media store thumbnail and the older album art provider. Folder listing is
  not granted on every Android release, so the lookup is best effort and never
  blocks a scan.

## build 22 - 2027-01-01 07:08 UTC

`5fe17f2` Add files via upload

- Added: the startup screen and the error screens. `main` no longer waits for the
  audio service before drawing: it draws a splash, boots on screen, and reports a
  failure with the exception and the stack instead of a black window.
- Added: ProGuard rules for the release build, and one APK for 32-bit, 64-bit and
  x64 phones in place of the arm64-only artifact.
- Not shipped: builds 20 and 21 failed in CI, 21 while the single multi-ABI APK
  was being set up.

## build 19 - 2027-01-01 06:54 UTC

`40fcfe0` Add files via upload

- Changed: the home screen widget's three layouts and its state, plus the beat
  drawables (`widget_beat_on`, `widget_beat_off`) it uses to show playback.

## build 18 - 2027-01-01 06:45 UTC

`ac93f56` Unpack archive names with spaces in version order

- The first build that shipped an APK. The workflow unpacks the source archives
  in version order, which is what makes the archives' names - with spaces and
  brackets - sort correctly.
- Not shipped: builds 1 to 17. Three were cancelled and the rest failed while the
  pipeline itself was being built: the source archive, the release asset, the
  memory the release build needs, and the unpack step.

---

## Builds that never shipped an APK

| Builds | What happened |
| --- | --- |
| 1-17 | Pipeline being built. Cancelled or failed; no release. |
| 20, 21 | Failed. 21 was the single multi-ABI APK; 22 shipped it. |
| 31 | Failed. 32 shipped the same app source as 30. |
| 33, 34 | Failed. 35 shipped the library and player build. |
| 37, 38, 39 | Failed. 40 shipped the player layout. |
| 45, 46, 47 | Failed while the widget layout was being fixed. 48 shipped the fix. |

A failed run publishes nothing, so a build number that is missing from the
releases page never reached a phone through the releases page.
