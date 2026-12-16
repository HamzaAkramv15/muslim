#!/usr/bin/env bash
# Installs an Azan recording as one of the app's two Azan alert voices.
#   tool/install_azan.sh path/to/azan.(mp3|webm|wav) [voice: 1, 2 or 3]
# Voice 1 is stored as azan_default, voice 2 as azan_2, voice 3 as azan_refaat.
# Android gets the full recording (android/app/src/main/res/raw). iOS and macOS
# only allow notification sounds up to 30 seconds, so they get the first 29
# seconds with a 2 second fade-out (ios/Runner and macos/Runner, .wav).
# After installing: add the iOS file to the Xcode Runner target, and record the
# recording's source in docs/sources/registry.yaml.
set -euo pipefail
in="${1:?usage: tool/install_azan.sh <audio file> [voice: 1, 2 or 3]}"
voice="${2:-1}"
name="azan_default"
if [ "$voice" = "2" ]; then name="azan_2"; fi
if [ "$voice" = "3" ]; then name="azan_refaat"; fi
root="$(cd "$(dirname "$0")/.." && pwd)"
ffmpeg -y -loglevel error -i "$in" -vn -af "afade=t=in:st=0:d=0.25" -ac 2 -ar 44100 -b:a 128k "$root/android/app/src/main/res/raw/$name.mp3"
ffmpeg -y -loglevel error -i "$in" -vn -t 29 -af "afade=t=in:st=0:d=0.25,afade=t=out:st=27:d=2" -ac 1 -ar 22050 -c:a pcm_s16le "$root/ios/Runner/$name.wav"
cp "$root/ios/Runner/$name.wav" "$root/macos/Runner/$name.wav"
echo "Installed Azan voice $voice ($name) from: $in"
