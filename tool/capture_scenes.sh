#!/usr/bin/env bash
# Captures real screenshots of the running Linux debug app, one scene at a time.
# Needs: flutter build linux --debug. The app renders its own window to a PNG
# (dev_scene.dart) and exits; nothing on the desktop is captured.
# Usage: tool/capture_scenes.sh OUTDIR [scene[:dark][:ar][:scroll=N] ...]
set -u
OUT="${1:-docs/screenshots/new2}"; shift || true
BIN=build/linux/x64/debug/bundle/muslim
mkdir -p "$OUT"
SCENES=("$@")
[ ${#SCENES[@]} -eq 0 ] && SCENES=(home-first home home:ar home:dark quran reader reader-fatiha:ar:dark study prayer library learn story story:scroll=700 story:scroll=1500 settings search qibla)
for spec in "${SCENES[@]}"; do
  IFS=':' read -ra parts <<<"$spec"
  scene="${parts[0]}"; dark=0; loc=""; scroll=""; name="$scene"
  for p in "${parts[@]:1}"; do
    case "$p" in dark) dark=1; name="$name-dark";; ar) loc=ar; name="$name-ar";; scroll=*) scroll="${p#scroll=}"; name="$name-scroll$scroll";; esac
  done
  rm -f "$OUT/$name.png"
  MUSLIM_WINDOW=390x844 MUSLIM_SCENE="$scene" MUSLIM_DARK="$dark" MUSLIM_LOCALE="$loc" MUSLIM_SCROLL="$scroll" MUSLIM_SHOT="$PWD/$OUT/$name.png" timeout 40 "$BIN" >/dev/null 2>&1
  [ -s "$OUT/$name.png" ] && echo "captured $name" || echo "FAILED $name"
done
