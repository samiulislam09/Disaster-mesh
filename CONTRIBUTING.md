# Contributing

Thank you for considering it. This is safety-related software, so the bar is
correctness and honesty about what works, rather than feature count.

## Most useful right now

1. **Run the device acceptance tests** in [docs/testing.md](docs/testing.md)
   with three Android phones and file a "Device test report" issue, pass or
   fail.
2. Review the protocol and the threat model and tell us what is wrong.
3. Improve the Bengali text.

## Setup

```bash
# mobile
cd mobile && flutter pub get && flutter gen-l10n && dart run build_runner build
# simulator
cd simulator && npm ci
```

Before opening a pull request:

```bash
scripts/verify.sh
```

## Rules

* **Protocol changes move together.** A change to the wire format or to node
  behaviour updates `protocol/specification.md`, the shared vectors
  (`scripts/regenerate-vectors.sh`), the Dart implementation and the
  simulator in one pull request. If the two implementations disagree, the
  specification decides; if the specification is unclear, fix it first.
* **No hand-written cryptography.** Use the wrapped library calls in
  `CryptoSuite` (Dart) and `src/protocol/crypto.ts` (simulator).
* **Tests use the real engine.** Routing and security tests run
  `MeshEngine` on `SimulatedMedium`; do not replace the engine with mocks.
* **The simulated transport stays out of production code.** Nothing under
  `lib/app` or `lib/main.dart` may import it.
* **No message content in logs or diagnostics.**
* **Every user-visible string** goes into both `app_en.arb` and `app_bn.arb`.
* **No overstated claims.** Do not write that something works on devices, is
  secure, anonymous or guaranteed unless it is implemented and there is
  recorded evidence. Never add text that tells a user help is coming.
* **Emergency red** is for emergency actions and critical warnings only.
* Keep dependencies few and pinned through the lockfiles.

## Style

* Dart: `dart format` with the page width in `analysis_options.yaml`;
  `flutter analyze` must report nothing.
* Kotlin: standard Kotlin style, no wildcard imports.
* TypeScript: ESLint and Prettier as configured.
* Comments explain why, or a constraint the code cannot show.

## Commits and pull requests

One logical change per commit, with a message that says what changed.
Describe how you tested. Screenshots help for UI changes.

## Licence

By contributing you agree that your contribution is licensed under the
Apache License 2.0.
