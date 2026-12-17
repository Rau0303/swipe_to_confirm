#!/usr/bin/env bash
# Records the README GIF from a booted iOS simulator.
#
#   cd example && tool/record_demo.sh <simulator id> [output.gif]
#
# Needs ffmpeg. The gestures come from integration_test/record_demo_test.dart.
set -euo pipefail

device="${1:?Pass the id of a booted simulator (xcrun simctl list devices booted)}"
out="${2:-../screenshots/demo.gif}"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

# A clean status bar, like in Apple's screenshots.
xcrun simctl status_bar "$device" override --time 9:41 \
  --batteryState charged --batteryLevel 100 --cellularBars 4 --wifiBars 3

flutter test integration_test/record_demo_test.dart -d "$device" \
  >"$work/test.log" 2>&1 &
test_pid=$!

until grep -q RECORD_START "$work/test.log"; do
  kill -0 "$test_pid" 2>/dev/null || { cat "$work/test.log"; exit 1; }
  sleep 0.2
done
xcrun simctl io "$device" recordVideo --codec=h264 --force "$work/raw.mp4" \
  >/dev/null 2>&1 &
record_pid=$!

until grep -qE 'RECORD_END|Some tests failed' "$work/test.log"; do sleep 0.2; done
kill -INT "$record_pid"
wait "$record_pid" || true
wait "$test_pid" || { cat "$work/test.log"; exit 1; }

# 360 px wide, 20 fps, one palette for the whole clip.
filters="fps=20,scale=360:-1:flags=lanczos"
ffmpeg -loglevel error -y -i "$work/raw.mp4" \
  -vf "$filters,palettegen=stats_mode=diff" "$work/palette.png"
ffmpeg -loglevel error -y -i "$work/raw.mp4" -i "$work/palette.png" \
  -lavfi "$filters [x]; [x][1:v] paletteuse=dither=sierra2_4a:diff_mode=rectangle" \
  "$out"

echo "Saved $out ($(du -h "$out" | cut -f1))"
