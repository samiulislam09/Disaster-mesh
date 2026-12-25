#!/usr/bin/env bash
# Builds the Android APK. Usage: scripts/build-apk.sh [debug|release]
#
# A release build is signed with the key described by the environment
# variables DISASTERMESH_KEYSTORE, DISASTERMESH_KEYSTORE_PASSWORD,
# DISASTERMESH_KEY_ALIAS and DISASTERMESH_KEY_PASSWORD. Without them it is
# signed with the debug key and must not be distributed.
set -euo pipefail

mode="${1:-debug}"
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root/mobile"

flutter pub get
flutter gen-l10n
dart run build_runner build
flutter build apk "--$mode"

echo "APK: $root/mobile/build/app/outputs/flutter-apk/app-$mode.apk"
if [[ "$mode" == "release" && -z "${DISASTERMESH_KEYSTORE:-}" ]]; then
  echo "WARNING: signed with the debug key; not suitable for distribution." >&2
fi
