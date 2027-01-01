# Design

MMP3 is built from two layers that never mix: a phone-native shell, and the Winamp windows inside it.

## Tokens

Everything visual comes from `lib/theme/design_system.dart`. No widget carries its own padding, radius, text size or colour.

- `Space` - 2, 4, 8, 12, 16, 24, 32, 48
- `Radius` - 6, 10, 16, pill
- `Stroke` - hairline 1, strong 2
- `Control` - row height 64, button 48, icon 22, touch target 48, album art 48 / 300, app bar 56, nav bar 64
- `TypeScale` - display, title, section, body, caption in Sora, and mono in VT323 for the LCD only
- `Palette` - background `#111111`, surface `#1B1B1B`, raised `#242424`, divider `#2E2E2E`, text `#EDEDED` / `#9A9A9A`, accent `#00FF00`, accent dim `#00A000`
- `Motion` - quick 120ms, base 180ms, slow 260ms, curve easeOutCubic, press scale 0.94, tab shift 0.02, title shift 0.25

## Windows

`lib/theme/winamp_theme.dart` holds the skin itself: window face, bevel light and dark, title bar gradient, LCD background, LCD green, yellow and red for the spectrum, button face, glyph. Sizes are in the original skin's design units - the main window is 275 x 116 - and the windows are scaled to the screen width, so the proportions match the original at any phone size.

The windows are chrome only. Every button inside them is a real Flutter control wired to the playback service; nothing is painted decoration.

## Screens

- Library: search field, a four-tab bar (folders, songs, albums, artists), rows with artwork, title, second line and a trailing value.
- Player: album artwork, the main window, the track lines underneath.
- Queue: the current queue with the playing row marked.
- Settings and audio settings: plain lists, the equalizer owns its own screen.

## Selected rows and artwork

A playing row is marked with the raised surface, the accent on the title and a two pixel accent bar down its left edge. There is no separate selection colour in the palette, so a stock Material selection colour cannot appear anywhere.

Artwork comes from the file's embedded picture, then the media store album thumbnail, then a cover image in the same folder. A track with none of those gets a generated tile: the raised surface, a hairline border and the first letters of its title in the accent colour.

## Motion

Every duration and curve comes from `Motion`; no widget sets its own.

- Tabs: the incoming screen fades in over a short upward shift in 180 ms. Each screen stays alive off screen, so scroll position and the library survive a tab change.
- Press: a row lights up while a finger is down, before the tap completes, and controls give a little under the finger (scale 0.94 over 120 ms). A tap answers with a light haptic tick.
- Player: the artwork settles back and returns when playback stops and starts, in 260 ms, and the track lines slide into place when the song changes.
- The spectrum is the only thing that moves on its own, and it moves because audio is playing: sixteen bands from the device's audio output, rising fast and falling slowly. With no audio it is a flat line.
