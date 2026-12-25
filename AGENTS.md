# Notes for automated coding agents

Read this before changing anything. Human contributors: see CONTRIBUTING.md.

## What this is

Offline emergency mesh messaging. Three parts share one protocol:
`protocol/` (specification and shared test data), `mobile/` (Flutter app with
a Kotlin transport), `simulator/` (TypeScript model). There is no backend.

## Commands

| Task | Command |
|---|---|
| Everything | `scripts/verify.sh` |
| Mobile tests | `cd mobile && flutter test` |
| One Dart test file | `cd mobile && flutter test test/mesh/routing_test.dart` |
| Analyze | `cd mobile && flutter analyze` |
| Regenerate Drift code after editing `lib/database/tables.dart` | `cd mobile && dart run build_runner build` |
| Regenerate localisation after editing `.arb` files | `cd mobile && flutter gen-l10n` |
| Kotlin tests | `cd mobile/android && ./gradlew :app:testDebugUnitTest` |
| Simulator checks | `cd simulator && npm run lint && npm run typecheck && npm test` |
| Regenerate shared vectors | `scripts/regenerate-vectors.sh` |

Flutter imports Material from `package:material_ui/material_ui.dart`, not
`package:flutter/material.dart` (deprecated in this Flutter version).

## Where things are

* Wire format: `mobile/lib/mesh/protocol/`, `simulator/src/protocol/`.
* Routing engine: `mobile/lib/mesh/routing/mesh_engine.dart`,
  `simulator/src/engine/sim.ts`.
* All SQL access for the engine: `mobile/lib/mesh/repositories/mesh_store.dart`.
* Native Android: `mobile/android/app/src/main/kotlin/org/disastermesh/app/`.
* Provider wiring: `mobile/lib/core/services/providers.dart`; production
  bindings in `mobile/lib/app/bootstrap.dart`.
* Test harnesses: `mobile/test/support/` (`TestMesh` for engines, `TestApp`
  for widgets).

## Invariants — do not break these

1. `protocol/specification.md` is normative. Changing behaviour means
   changing the specification, both implementations, the vectors and the
   scenarios together.
2. Never implement a cryptographic primitive. Never log, print or store in
   diagnostics any message content or key material.
3. `lib/mesh/routing` and `lib/mesh/protocol` must not import Flutter,
   platform channels or a concrete transport.
4. `simulated_transport.dart` is imported only from tests.
5. A message is marked DELIVERED only on an acknowledgement signed by its
   recipient. A transport confirmation is FORWARDED at most.
6. Only the author of an SOS can change its status. Responses from others
   never change it.
7. Never fabricate a location, a metric or a test result. Show
   "unavailable" instead.
8. No text may state or imply that rescue is on the way, that delivery is
   guaranteed, or that official services were notified.
9. Do not claim that anything works on physical devices unless
   `docs/testing.md` records a real run.
10. Every user-visible string exists in English and Bengali.

## Testing notes

* Engine tests use real crypto and SQLite and take about a minute in total.
* Inside `testWidgets`, awaiting certain futures directly deadlocks because
  time only moves when pumped. Use `TestApp.settle()`, and see
  `TestApp._drive` for shutdown.
* Widgets in long lists are built lazily; use `TestApp.reveal` or
  `TestApp.tap`, which scroll first.
* After editing `tables.dart`, bump `schemaVersion`, add a migration step and
  extend the migration test.
