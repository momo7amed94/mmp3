#!/bin/sh
# MMP3 layout guard.
#
# Checks the five areas STABLE.md names as what must not regress: the
# right-to-left layout and Arabic shaping, the home screen widget and its
# interaction, the spectrum, the transport controls, and the Winamp visual
# structure. It reads the source, so it runs in about a second and needs no
# Flutter, no Android SDK and no key.
#
# Run it from the repository root, after the source archives are unpacked the way
# .github/workflows/build.yml unpacks them:
#
#     sh tool/guard.sh
#
# Exit code 0 means every check passed. Anything else names what changed.

set -u

ok_count=0
bad_count=0

ok() {
    ok_count=$((ok_count + 1))
    printf 'ok    %s\n' "$1"
}

bad() {
    bad_count=$((bad_count + 1))
    printf 'FAIL  %s\n' "$1"
    [ -n "${2:-}" ] && printf '      %s\n' "$2"
}

# file_has <file> <fixed string> <label>
file_has() {
    if [ ! -f "$1" ]; then
        bad "$3" "missing file: $1"
        return
    fi
    if grep -Fq -- "$2" "$1"; then
        ok "$3"
    else
        bad "$3" "$1 no longer contains: $2"
    fi
}

# file_missing <file> <extended regex> <label>
file_missing() {
    if [ ! -f "$1" ]; then
        bad "$3" "missing file: $1"
        return
    fi
    if grep -Eq -- "$2" "$1"; then
        bad "$3" "$1 matches: $2"
    else
        ok "$3"
    fi
}

# file_present <file> <label>
file_present() {
    if [ -f "$1" ]; then
        ok "$2"
    else
        bad "$2" "missing file: $1"
    fi
}

if [ ! -d lib ]; then
    printf 'no lib/ in %s - unpack the source archives first, the way\n' "$(pwd)" >&2
    printf '.github/workflows/build.yml does. The app source lives in the\n' >&2
    printf 'mmp3-source (N).zip archives, not in the repository tree.\n' >&2
    exit 2
fi

printf '\n1. right-to-left layout and Arabic shaping\n'

file_present lib/l10n/strings.dart 'the string table is there'
file_present lib/l10n/language.dart 'the language controller is there'
file_has lib/l10n/strings.dart 'TextDirection get direction' \
    'the string table still answers with a text direction'
file_has lib/l10n/strings.dart 'TextDirection.rtl' \
    'Arabic still reads right to left'
file_has lib/l10n/strings.dart 'static const Strings ar' 'the Arabic table is there'
file_has lib/l10n/strings.dart 'static const Strings en' 'the English table is there'
file_has lib/l10n/strings.dart 'IBMPlexSansArabic' \
    'Arabic is still drawn in IBM Plex Sans Arabic'
file_has lib/l10n/strings.dart '_arabicCount' \
    'Arabic counts still change shape with the number'
file_has lib/l10n/language.dart 'appearance.language' \
    'the language choice is still remembered'
file_has lib/startup/bootstrap_app.dart 'textDirection: Strings.direction' \
    'every screen is still wrapped in the language direction'

if [ -f lib/l10n/strings.dart ] && LC_ALL=C grep -q '[^ -~]' lib/l10n/strings.dart; then
    ok 'the Arabic table still carries Arabic text'
else
    bad 'the Arabic table still carries Arabic text' \
        'lib/l10n/strings.dart has no non-ASCII text left in it'
fi

# The three places allowed to name a left-to-right direction on purpose.
ltr_bad=0
for file in $(find lib -name '*.dart' | LC_ALL=C sort); do
    case "$file" in
        lib/l10n/strings.dart|lib/main.dart|lib/widgets/marquee_text.dart) continue ;;
    esac
    if grep -Fq 'TextDirection.ltr' "$file"; then
        ltr_bad=$((ltr_bad + 1))
        bad 'no screen hardcodes a left-to-right direction' "$file sets TextDirection.ltr"
    fi
done
[ "$ltr_bad" -eq 0 ] && ok 'no screen hardcodes a left-to-right direction'

side_bad=0
for file in $(find lib/screens -name '*.dart' | LC_ALL=C sort); do
    if grep -Eq 'Alignment\.center(Left|Right)|TextAlign\.(left|right)|EdgeInsets\.only\((left|right):' "$file"; then
        side_bad=$((side_bad + 1))
        bad 'screens use start and end, not left and right' \
            "$file names a physical side"
    fi
done
[ "$side_bad" -eq 0 ] && ok 'screens use start and end, not left and right'

printf '\n2. the home screen widget and its interaction\n'

for size in compact bar full; do
    file_present "android/app/src/main/res/xml/widget_${size}_info.xml" \
        "the ${size} widget is still declared"
    file_has "android/app/src/main/res/xml/widget_${size}_info.xml" 'targetCellWidth' \
        "the ${size} widget still says what size it takes"
done

for size in compact bar full; do
    file_present "android/app/src/main/res/layout/widget_${size}.xml" \
        "the ${size} widget layout is there"
done

manifest=android/app/src/main/AndroidManifest.xml
for provider in Mmp3CompactWidget Mmp3BarWidget Mmp3FullWidget WidgetControlReceiver; do
    file_has "$manifest" "$provider" "the manifest still registers $provider"
done

for id in widget_title widget_progress widget_prev widget_play widget_next widget_shuffle widget_repeat widget_spectrum; do
    if grep -Fq "@+id/$id\"" android/app/src/main/res/layout/widget_full.xml 2>/dev/null; then
        ok "the 4x2 widget still has $id"
    else
        bad "the 4x2 widget still has $id" "widget_full.xml declares no @+id/$id"
    fi
done

for id in widget_title widget_play widget_beat; do
    if grep -Fq "@+id/$id\"" android/app/src/main/res/layout/widget_compact.xml 2>/dev/null; then
        ok "the 2x1 widget still has $id"
    else
        bad "the 2x1 widget still has $id" "widget_compact.xml declares no @+id/$id"
    fi
done

provider_file=android/app/src/main/kotlin/com/mb/winampclone/Mmp3WidgetProvider.kt
file_has "$provider_file" 'ACTION_CONTROL' 'widget presses still reach the app'
file_has "$provider_file" 'catch (error: RuntimeException)' \
    'a launcher that refuses an update still cannot crash the app'
file_present lib/services/widget_commands.dart 'the widget command channel is there'
file_has lib/services/widget_commands.dart 'com.mb.winampclone/widget' \
    'shuffle and repeat still come back over the widget channel'

printf '\n3. the spectrum\n'

file_has lib/audio/spectrum.dart 'bandCount = 16' 'the spectrum still has sixteen bands'
file_has lib/widgets/spectrum_display.dart 'SpectrumController.bandCount' \
    'the display still asks the analyser for its bands'
file_has android/app/src/main/kotlin/com/mb/winampclone/VisualizerChannel.kt 'Visualizer(sessionId)' \
    'the analyser still reads the player session, not the global mix'

printf '\n4. the transport controls\n'

for callback in onPrevious onNext onPlay onPause onSeek onToggleShuffle onCycleRepeat; do
    file_has lib/widgets/main_window.dart "$callback" \
        "the main window still carries $callback"
done

for call in 'controller.previous' 'controller.next' 'controller.toggleShuffle' 'controller.cycleRepeat'; do
    file_has lib/screens/now_playing_screen.dart "$call" \
        "the player screen still wires $call"
done

file_has lib/state/player_controller.dart 'toggleShuffle' 'shuffle still lives in the controller'
file_has lib/state/player_controller.dart 'cycleRepeat' 'repeat still lives in the controller'
file_has lib/widgets/sound_panel.dart 'keyCount = 12' 'the sound panel still has twelve keys'

printf '\n5. the Winamp visual structure\n'

file_has lib/theme/winamp_theme.dart 'windowWidth = 275' 'the main window is still 275 units wide'
file_has lib/theme/winamp_theme.dart 'mainWindowHeight = 116' 'the main window is still 116 units high'
file_has lib/theme/winamp_theme.dart 'equalizerWindowHeight = 116' 'the equaliser window is still 116 units high'
file_has lib/theme/winamp_theme.dart 'playlistRowHeight = 13' 'a playlist row is still 13 units high'
file_has lib/widgets/winamp_chrome.dart 'class WinampWindow' 'the window chrome is still one widget'
file_present lib/widgets/equalizer_panel.dart 'the equaliser panel is there'
file_has lib/screens/audio_settings_screen.dart 'EqualizerPanel' \
    'the equaliser is still reachable from audio settings'

for token in 'abstract final class Space' 'abstract final class Radius' 'abstract final class Motion' 'abstract final class Control' 'abstract final class TypeScale' 'abstract final class Palette'; do
    file_has lib/theme/design_system.dart "$token" "the design tokens still define ${token##* }"
done

printf '\nthe build stamp\n'

file_has lib/app_info.dart 'MMP3_VERSION' 'the build number is still stamped into the app'

printf '\n%d passed, %d failed\n' "$ok_count" "$bad_count"

if [ "$bad_count" -ne 0 ]; then
    printf '\nSomething above is part of what STABLE.md says must not regress.\n'
    printf 'Fix it, or say in the pull request why the check should change.\n'
    exit 1
fi

exit 0
