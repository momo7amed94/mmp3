# Design

MMP3 is built from two layers that never mix: a phone-native shell, and the Winamp windows inside it.

## Tokens

Everything visual comes from `lib/theme/design_system.dart`. No widget carries its own padding, radius, text size or colour.

- `Space` - 2, 4, 8, 12, 16, 24, 32, 48
- `Radius` - 6, 10, 16, pill
- `Stroke` - hairline 1, strong 2
- `Control` - row height 64, button 48, icon 22, touch target 48, album art 48 / 300, app bar 56, nav bar 64
- `TypeScale` - display, title, section, body, caption, drawn in Sora in English and in IBM Plex Sans Arabic in Arabic, with mono VT323 kept for the LCD only
- `Palette` - two palettes, dark and light, each with background, surface, raised surface, divider, two text tones, accent, accent dim and warning
- `Motion` - quick 120ms, base 180ms, slow 260ms, curve easeOutCubic, press scale 0.94, tab shift 0.02, title shift 0.25

The dark palette is `#111111` ground, `#1B1B1B` surface, `#242424` raised, `#2E2E2E` divider, `#EDEDED` and `#9A9A9A` text, `#00FF00` accent, `#00A000` accent dim.

The light palette is designed rather than inverted: `#F6F7F4` ground, `#FFFFFF` surface, `#EDEFEA` raised, `#D3D8D0` divider, `#14180F` and `#4C5548` text, `#0B7A33` accent, `#0A5F2A` accent dim, `#B3261E` warning. Borders carry the separation that shadows carry in the dark, and every text pair measures above 4.5:1 against its own background.

## Windows

`lib/theme/winamp_theme.dart` holds the skin itself: window face, bevel light and dark, title bar gradient, LCD background, LCD green, yellow and red for the spectrum, button face, glyph. Sizes are in the original skin's design units - the main window is 275 x 116 - and the windows are scaled to the screen width, so the proportions match the original at any phone size.

The windows are chrome only. Every button inside them is a real Flutter control wired to the playback service; nothing is painted decoration. The LCD surfaces keep their own dark colours in both themes, because that is what an LCD is.

## Screens

- Library: search field, a four-tab bar (folders, songs, albums, artists), rows with artwork, title, second line and a trailing value.
- Player: three parts and nothing else. The beat display on top, the main window in the middle, the sound panel at the bottom.
- Queue: the current queue with the playing row marked.
- Settings and audio settings: plain lists, the equalizer owns its own screen.

The sound panel is one control in one place: twelve level keys with their percentage and the sound types, which are the equalizer presets. The level lives there and nowhere else, so the window carries no volume slider, and the player tab carries no mini player because its window is already the transport. The mini player belongs to the library, queue and settings tabs, where it is the only transport visible.

## Selected rows and artwork

A playing row is marked with the raised surface, the accent on the title and a two pixel accent bar down its left edge. There is no separate selection colour in the palette, so a stock Material selection colour cannot appear anywhere.

Artwork comes from the file's embedded picture, then the media store album thumbnail, then a cover image in the same folder. A track with none of those gets a generated tile: the raised surface, a hairline border and the first letters of its title in the accent colour.

## Language

`lib/l10n/strings.dart` holds every word the app draws, in English and Arabic, and `lib/l10n/language.dart` remembers the choice. The app takes its text direction from the language, so rows, tabs, the navigation bar, the search field and its icon, the volume keys and the preset row all run from the right in Arabic. Numbers and times stay left to right inside Arabic sentences, the Arabic face is IBM Plex Sans Arabic, and Arabic counts change shape with the number rather than being pasted in.

## Motion

Every duration and curve comes from `Motion`; no widget sets its own.

- Tabs: the incoming screen fades in over a short upward shift in 180 ms. Each screen stays alive off screen, so scroll position and the library survive a tab change.
- Press: a row lights up while a finger is down, before the tap completes, and controls give a little under the finger (scale 0.94 over 120 ms). A tap answers with a light haptic tick.
- Player: the window and the display settle when playback starts and stops, in 260 ms, and the track lines slide into place when the song changes.
- The spectrum is the only thing that moves on its own, and it moves because audio is playing: sixteen bands from the player's own audio session, rising fast and falling slowly. With no audio it rests at the floor, and when the analyser is not receiving anything the panel says so.
