#!/usr/bin/env bash
# Records the README GIFs from a booted iOS simulator.
#
#   cd example && tool/record_demo.sh <simulator id> [output folder]
#
# Makes three GIFs in ../screenshots:
#   demo.gif      the three scenes one after another
#   looks.gif     the three scenes side by side, swiped at once
#   adaptive.gif  the ticket in the Android and the iOS look
#
# Needs ffmpeg. The gestures come from integration_test/record_demo_test.dart.
set -euo pipefail

device="${1:?Pass the id of a booted simulator (xcrun simctl list devices booted)}"
out="${2:-../screenshots}"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
mkdir -p "$out"

background="0xF6F8FA"
font="/System/Library/Fonts/SFNS.ttf"

# A clean status bar, like in Apple's screenshots.
xcrun simctl status_bar "$device" override --time 9:41 \
  --batteryState charged --batteryLevel 100 --cellularBars 4 --wifiBars 3

# record <output.mp4> [--dart-define=...]...
# Runs the test and records the screen between RECORD_START and RECORD_END.
record() {
  local video="$1"
  shift
  local log="$work/test.log"
  echo "Recording $(basename "$video") $*"
  flutter test integration_test/record_demo_test.dart -d "$device" "$@" \
    >"$log" 2>&1 &
  local test_pid=$!

  until grep -q RECORD_START "$log"; do
    kill -0 "$test_pid" 2>/dev/null || { cat "$log"; exit 1; }
    sleep 0.2
  done
  xcrun simctl io "$device" recordVideo --codec=h264 --force "$video" \
    >/dev/null 2>&1 &
  local record_pid=$!

  until grep -qE 'RECORD_END|Some tests failed' "$log"; do sleep 0.2; done
  kill -INT "$record_pid"
  wait "$record_pid" || true
  wait "$test_pid" || { cat "$log"; exit 1; }
}

# to_gif <input.mp4> <output.gif> <filters>
# Two passes with one palette for the whole clip: smaller and cleaner.
to_gif() {
  ffmpeg -loglevel error -y -i "$1" \
    -vf "$3,palettegen=stats_mode=diff" "$work/palette.png"
  ffmpeg -loglevel error -y -i "$1" -i "$work/palette.png" \
    -lavfi "$3 [x]; [x][1:v] paletteuse=dither=sierra2_4a:diff_mode=rectangle" \
    "$2"
  echo "Saved $2 ($(du -h "$2" | cut -f1))"
}

# side_by_side <output.mp4> <width> <label or ""> <input.mp4>...
# Puts the clips in a row on a light background, with an optional caption
# under each one. Labels come in pairs: "label1|label2|...".
side_by_side() {
  local video="$1" width="$2" labels="$3"
  shift 3
  local inputs=() filter="" stack="" i=0
  IFS='|' read -r -a names <<<"$labels"
  for clip in "$@"; do
    inputs+=(-i "$clip")
    local caption=""
    if [[ -n "$labels" ]]; then
      caption=",pad=iw:ih+44:0:0:color=$background,drawtext=fontfile=$font:text='${names[$i]}':fontsize=22:fontcolor=0x57606A:x=(w-tw)/2:y=h-32"
    fi
    filter+="[$i:v]fps=20,scale=$width:-2:flags=lanczos${caption},pad=iw+24:ih+24:12:12:color=$background[v$i];"
    stack+="[v$i]"
    i=$((i + 1))
  done
  ffmpeg -loglevel error -y "${inputs[@]}" \
    -filter_complex "${filter}${stack}hstack=inputs=$#:shortest=1" "$video"
}

single=(--dart-define=demo=single)

# 1. The story: all three scenes, one after another.
record "$work/story.mp4"
to_gif "$work/story.mp4" "$out/demo.gif" "fps=20,scale=360:-1:flags=lanczos"

# 2. One widget, three looks.
for scene in 0 1 2; do
  record "$work/scene$scene.mp4" "${single[@]}" --dart-define=scene=$scene
done
side_by_side "$work/looks.mp4" 240 "" \
  "$work/scene0.mp4" "$work/scene1.mp4" "$work/scene2.mp4"
to_gif "$work/looks.mp4" "$out/looks.gif" "fps=20"

# 3. SwipeToConfirm.adaptive on Android and on iOS.
for platform in android ios; do
  record "$work/$platform.mp4" "${single[@]}" --dart-define=scene=0 \
    --dart-define=platform=$platform
done
side_by_side "$work/adaptive.mp4" 280 "Android|iOS" \
  "$work/android.mp4" "$work/ios.mp4"
to_gif "$work/adaptive.mp4" "$out/adaptive.gif" "fps=20"
