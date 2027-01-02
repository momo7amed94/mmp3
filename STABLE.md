# STABLE.md - what a contribution must not break

## The pinned build

| | |
| --- | --- |
| Build | **57** |
| versionCode / versionName | 57 / 1.0.57 |
| Tag | `build-57` |
| Commit | `b8a5a6e` |
| Release | https://github.com/momo7amed94/mmp3/releases/tag/build-57 |
| APK | `mmp3-release.apk` on that release (57,087,916 bytes) |

This is the build that shipped and is called stable. It is marked as the latest
release, so `releases/latest` resolves to it and anything that links to the
latest APK gets this one. Build 57 is not the last build that will ever be made;
it is the one a new contribution is measured against. A later build becomes
stable by being proven and then marked as the latest release - never by being
newer.

The full history up to this build, including the builds that failed, is in
[CHANGELOG.md](CHANGELOG.md).

## What must not regress

Five things, in priority order. Each one is checkable, and each one has a check
in `tool/guard.sh` that runs on every pull request.

### 1. Right-to-left layout and Arabic shaping

The app reads right to left in Arabic and left to right in English, and the two
are the same layout, not two layouts.

- `lib/l10n/strings.dart` owns every word the app draws, in both languages, and
  `Strings.direction` returns `TextDirection.rtl` for Arabic. The `MaterialApp`
  in `lib/startup/bootstrap_app.dart` wraps every screen in a `Directionality`
  that reads it - no screen sets its own direction.
- Rows, tabs, the navigation bar, the search field and its icon, the volume keys
  and the preset row all run from the right in Arabic, and their leading and
  trailing edges follow the language. Screens use `start`/`end`, never
  `left`/`right`, and never `Alignment.centerLeft` or `TextAlign.left`.
- Numbers, times and the track position stay left to right inside an Arabic
  sentence.
- Arabic is drawn in IBM Plex Sans Arabic (three weights declared in
  `pubspec.yaml`), not in Sora with fallback glyphs. The LCD keeps VT323.
- Arabic counts change shape with the number: one, two, three to ten, eleven and
  up.
- The language choice survives a restart (`appearance.language`).

The only three places allowed to name `TextDirection.ltr` are the string table's
non-Arabic branch, the build-failure screen in `lib/main.dart`, and the LCD
marquee in `lib/widgets/marquee_text.dart`.

**Check it:** switch to Arabic in Settings and open all five destinations, plus
the equaliser screen and a track with an Arabic title. Run `sh tool/guard.sh`.
The Arabic goldens (`test/goldens/*_ar.png`) must match.

### 2. The home-screen widget and its interaction

Three sizes, each its own provider, all registered in `AndroidManifest.xml` with
its own `res/xml/*_info.xml`: 2x1 compact, 4x1 bar, 4x2 full.

- The 2x1 shows the track, a beat that follows the playback clock and the play
  button. The bar shows art, two lines and the transport. The full card shows
  art, title with the clock, progress, spectrum, the two mode buttons and the
  transport.
- Each layout is updated with **only the views it declares**. A `RemoteViews`
  action aimed at an id a layout does not have makes the launcher reject the
  whole update, which is how the widget ended up stuck on its initial layout
  before build 48.
- Buttons act on playback without opening the app. Shuffle and repeat come back
  into the running app over `com.mb.winampclone/widget`
  (`lib/services/widget_commands.dart`), not through a second copy of the state.
- The play button's glyph follows the playing state; shuffle and repeat read grey
  when off, green when on, with the repeat glyph carrying its mode.
- A launcher that refuses an update must not crash the app: `updateAppWidget` is
  wrapped, and the next update tries again.

**Check it:** add all three sizes to the home screen, play, pause, skip, toggle
shuffle and repeat from the widget, then change the track from the app and watch
the widget follow.

### 3. The spectrum animation

- Sixteen bands (`SpectrumController.bandCount`), driven by the player's own
  audio session, not session 0 - the global output mix is silent on several
  devices.
- Bands rise fast and fall slowly; with no audio they rest at the floor.
- When the analyser is not receiving anything, the panel says why instead of
  leaving an empty box.
- The spectrum is the only thing that moves on its own, and it moves because
  audio is playing.

**Check it:** play a track and watch the bars rise and settle; pause and watch
them fall to the floor; deny the microphone permission and confirm the panel
explains itself.

### 4. The transport controls

- The main window carries previous, play, pause, stop, next, eject and the seek
  bar, and every one of them is wired to the playback service.
- Shuffle and repeat live on the main window, with the repeat glyph carrying its
  mode.
- The level lives on the sound panel and nowhere else: twelve keys, one press to
  a level, drag continuous, plus and minus, and the percentage beside them. It
  drives the phone's own volume, and the phone's volume keys move the keys in
  both directions. There is no volume slider in the window.
- The mini player belongs to the library, queue and settings tabs only.

**Check it:** every button on the player tab, the phone's volume keys in both
directions while the app is open, and a seek by dragging the progress bar.

### 5. The Winamp visual structure

- Three windows: the main window, the equaliser and the playlist, laid out in the
  skin's own design units - main window 275 x 116, equaliser 116 high, playlist
  header 18, row 13, footer 20 - and scaled to the screen width so the
  proportions hold at any phone size.
- Every button inside a window is a real control wired to the playback service;
  nothing inside the chrome is painted decoration.
- The LCD keeps its own dark colours in both themes, because that is what an LCD
  is.
- Colour, spacing, radius, stroke, type and motion come from
  `lib/theme/design_system.dart` and `lib/theme/winamp_theme.dart`. No widget
  carries its own padding, radius, text size or colour.

**Check it:** open the player and the equaliser at two screen widths and compare
the proportions, and confirm a control inside each window still works.

## How to check a change before opening a pull request

```
sh tool/guard.sh     # the five areas above, from the source, in a second
flutter analyze
flutter test
```

`tool/guard.sh` needs the sources unpacked the way the build does it: the app
source lives in the `mmp3-source (N).zip` archives, and `flutter pub get` needs
the result. The guard workflow does the unpacking for you on every pull request,
and also builds the APK once, without the release key, so a build break is caught
before it lands rather than after.

If a golden changes on purpose, say so in the pull request and commit the new
image. A golden that changed and nobody looked at it is how a layout regression
gets in.

## Not in scope

No money and no ads anywhere in the app. A change that adds either is not a
change to review, it is a different product decision.
