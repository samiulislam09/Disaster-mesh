#!/usr/bin/env bash
# Regenerates the shared protocol test vectors from the TypeScript
# implementation and then checks that the Dart implementation still agrees.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
(cd "$root/simulator" && npm run vectors)
(cd "$root/mobile" && flutter test test/conformance)
