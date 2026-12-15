#!/usr/bin/env bash
# Installs an Azan recording as the app's Azan alert sound for every platform.
#   tool/install_azan.sh path/to/azan.mp3
# Android gets the full recording (res/raw/azan_default.mp3). iOS and macOS only
# allow notification sounds up to 30 seconds, so they get the first 29 seconds
# with a 2 second fade-out (res: ios/Runner/azan_default.wav, macos/Runner).
# After installing, add the Xcode membership note in docs (iOS needs the file in
# the Runner target) and record the recording's source in docs/sources/registry.yaml.
set -euo pipefail
in="${1:?usage: tool/install_azan.sh <audio file>}"
root="$(cd "$(dirname "$0")/.." && pwd)"
ffmpeg -y -loglevel error -i "$in" -ac 2 -ar 44100 -b:a 128k "$root/android/app/src/main/res/raw/azan_default.mp3"
ffmpeg -y -loglevel error -i "$in" -t 29 -af "afade=t=out:st=27:d=2" -ac 1 -ar 22050 -c:a pcm_s16le "$root/ios/Runner/azan_default.wav"
cp "$root/ios/Runner/azan_default.wav" "$root/macos/Runner/azan_default.wav"
echo "Installed Azan from: $in"
