# 0001 — Flutter application with a Kotlin transport

Status: accepted

## Context

The app needs a UI in two languages, a local database, and access to Nearby
Connections, foreground services and Android permission handling.

## Decision

Flutter and Dart for the UI, the protocol and the routing engine. Kotlin only
for what must be native: Nearby Connections, the foreground service, the boot
receiver and the permission matrix. The two sides talk over one
`MethodChannel` and one `EventChannel`.

The Flutter engine is owned by the process (`MeshRuntime`), not the activity,
so the Dart engine keeps running under the foreground service.

## Consequences

* The routing engine is plain Dart and is tested on a development machine
  with real cryptography and SQLite.
* The mesh depends on the Dart isolate staying alive in the background. If
  Android kills the process, the service restart has to boot the Flutter
  engine again before anything is relayed.
* Pure-Dart cryptography is slower than native code (see ADR 0004).
* An iOS port would need a different transport; the engine would carry over.
