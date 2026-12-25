import 'package:disaster_mesh/main.dart' as app;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

/// On-device smoke test: the real app with the real database, key store and
/// Nearby transport starts and shows either onboarding or the dashboard.
///
/// Requires a connected Android device:
///   `flutter test integration_test/app_test.dart -d DEVICE_ID`
///
/// It has not been run as part of preparing this release (no device was
/// attached). It checks start-up only; device-to-device behaviour is covered
/// by the manual acceptance tests in docs/testing.md.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('application starts on a device', (tester) async {
    await app.main();
    await tester.pumpAndSettle(const Duration(seconds: 2));
    final onboarding = find.byKey(const Key('onboarding-continue'));
    final dashboard = find.byKey(const Key('mesh-status'));
    expect(
      onboarding.evaluate().isNotEmpty || dashboard.evaluate().isNotEmpty,
      isTrue,
      reason: 'expected the onboarding screen or the dashboard',
    );
  });
}
