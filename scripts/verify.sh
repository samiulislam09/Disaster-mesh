#!/usr/bin/env bash
# Runs every automated check in the repository. Stops at the first failure.
#
#   scripts/verify.sh            everything
#   scripts/verify.sh mobile     Flutter + Kotlin only
#   scripts/verify.sh simulator  simulator only
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
target="${1:-all}"

step() { printf '\n== %s\n' "$1"; }

if [[ "$target" == "all" || "$target" == "mobile" ]]; then
  cd "$root/mobile"
  step "flutter pub get"
  flutter pub get
  step "generate localisation and database code"
  flutter gen-l10n
  dart run build_runner build
  step "dart format (check)"
  # Generated files are excluded; they are not hand-formatted.
  dart format --output=none --set-exit-if-changed \
    $(find lib test integration_test -name '*.dart' ! -name '*.g.dart' ! -path 'lib/localization/generated/*')
  step "flutter analyze"
  flutter analyze
  step "flutter test"
  flutter test
  step "kotlin unit tests"
  (cd android && ./gradlew --quiet :app:testDebugUnitTest)
fi

if [[ "$target" == "all" || "$target" == "simulator" ]]; then
  cd "$root/simulator"
  step "npm ci"
  npm ci
  step "simulator lint, format, types"
  npm run lint
  npm run format:check
  npm run typecheck
  step "simulator tests"
  npm test
  step "simulator build"
  npm run build
fi

printf '\nAll checks passed.\n'
