import 'package:disaster_mesh/core/services/contact_actions.dart';
import 'package:disaster_mesh/core/services/platform_services.dart';
import 'package:disaster_mesh/core/services/providers.dart';
import 'package:disaster_mesh/mesh/models/delivery_state.dart';
import 'package:disaster_mesh/mesh/protocol/constants.dart';
import 'package:disaster_mesh/mesh/transport/simulated_transport.dart';
import 'package:disaster_mesh/security/crypto_suite.dart';
import 'package:disaster_mesh/security/identity.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/test_app.dart';
import '../support/test_mesh.dart';

void main() {
  Future<IdentityCard> cardOf(String name) async {
    final crypto = CryptoSuite();
    final id = await LocalIdentity.fromSeeds(
      crypto,
      edSeed: TestMesh.seed(name, 1),
      xSeed: TestMesh.seed(name, 2),
    );
    return id.card(crypto, name);
  }

  testWidgets('onboarding creates an identity and leads to permissions', (tester) async {
    final app = TestApp(tester);
    await app.start();

    expect(find.text('Communicate when networks are down'), findsOneWidget);
    await app.tap(find.byKey(const Key('onboarding-continue')));
    expect(find.text('Create your identity'), findsOneWidget);

    // An empty name is refused and nothing is generated.
    await app.tap(find.byKey(const Key('identity-create')));
    expect(find.text('Enter a name'), findsOneWidget);
    expect(app.container.read(identityProvider), isNull);
    expect(await app.keyStore.read(), isNull);

    await tester.enterText(find.byKey(const Key('identity-name')), 'Rahim');
    await app.tap(find.byKey(const Key('identity-create')));
    await app.settle(20);

    final profile = app.container.read(identityProvider)!;
    expect(profile.displayName, 'Rahim');
    expect(find.text('Identity created'), findsOneWidget);
    expect(find.text(profile.deviceId), findsOneWidget);
    // Private seeds went to the key store, not to SQLite.
    expect(await app.keyStore.read(), isNotNull);
    final meta = await app.db.select(app.db.identityMeta).getSingle();
    expect(meta.deviceId, profile.deviceId);

    await app.tap(find.byKey(const Key('identity-continue')));
    expect(find.text('Permissions'), findsOneWidget);
    await app.dispose();
  });

  testWidgets('permissions: denial is explained, grant allows starting the mesh', (tester) async {
    final app = TestApp(tester);
    app.platform
      ..missing = ['android.permission.BLUETOOTH_SCAN', 'android.permission.NEARBY_WIFI_DEVICES']
      ..grantOnRequest = false;
    await app.start(identityName: 'Rahim');
    await app.tap(find.byKey(const Key('onboarding-continue')));
    await app.tap(find.byKey(const Key('identity-continue')));

    expect(find.text('Not granted'), findsWidgets);
    expect(find.byKey(const Key('permissions-activate')), findsNothing);
    await app.tap(find.byKey(const Key('permissions-grant')));
    expect(app.platform.permissionRequests, 1);
    expect(find.byKey(const Key('permissions-denied')), findsOneWidget);
    expect(app.container.read(meshControllerProvider).enabled, isFalse);

    app.platform.grantOnRequest = true;
    await app.tap(find.byKey(const Key('permissions-grant')));
    expect(find.byKey(const Key('permissions-denied')), findsNothing);
    await app.tap(find.byKey(const Key('permissions-activate')));
    await app.settle(12);

    expect(app.platform.serviceRunning, isTrue);
    expect(app.container.read(meshControllerProvider).enabled, isTrue);
    expect(app.container.read(settingsProvider).onboardingDone, isTrue);
    expect(find.text('Mesh is on'), findsOneWidget);
    expect(app.platform.notificationText, 'No peers connected');
    await app.dispose();
  });

  testWidgets('starting the mesh without permissions reports the problem', (tester) async {
    final app = TestApp(tester);
    await app.start(identityName: 'Rahim', onboardingDone: true);
    expect(find.text('Mesh is off'), findsOneWidget);

    app.platform.missing = ['android.permission.BLUETOOTH_SCAN'];
    await app.tap(find.byKey(const Key('mesh-toggle')));
    expect(app.container.read(meshControllerProvider).enabled, isFalse);
    expect(app.platform.serviceRunning, isFalse);
    expect(find.text('Required permissions are missing.'), findsWidgets);

    app.platform
      ..missing = []
      ..playServices = false;
    await app.tap(find.byKey(const Key('mesh-toggle')));
    expect(find.text('Google Play services is not available.'), findsWidgets);
    expect(app.container.read(meshControllerProvider).enabled, isFalse);
    await app.dispose();
  });

  testWidgets('a refused scan is reported, not shown as a battery-saving pause', (tester) async {
    final app = TestApp(tester);
    await app.start(identityName: 'Rahim', onboardingDone: true);
    final transport = app.container.read(transportProvider) as SimulatedTransport;

    transport.refuseDiscovery = true;
    await app.tap(find.byKey(const Key('mesh-toggle')));
    expect(app.container.read(meshControllerProvider).enabled, isTrue);
    expect(find.textContaining('Scanning for nearby phones failed'), findsOneWidget);
    expect(find.textContaining('scan paused to save battery'), findsNothing);

    // A later successful scan clears the message.
    transport.refuseDiscovery = false;
    await app.container.read(meshControllerProvider.notifier).engine!.scanNow();
    await app.settle();
    expect(find.text('Searching for nearby phones'), findsOneWidget);
    await app.dispose();
  });

  testWidgets('empty states are shown instead of placeholder data', (tester) async {
    final app = TestApp(tester);
    await app.start(identityName: 'Rahim', onboardingDone: true);

    // Dashboard metrics are real zeros.
    expect(
      find.descendant(of: find.byKey(const Key('stat-peers')), matching: find.text('0')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: find.byKey(const Key('stat-pending')), matching: find.text('0')),
      findsOneWidget,
    );
    expect(find.text('No emergency alerts received.'), findsOneWidget);

    await app.tap(find.text('Messages'));
    expect(find.text('No conversations yet.'), findsOneWidget);
    expect(find.byKey(const Key('public-channel')), findsOneWidget);

    await app.tap(find.text('Emergency'));
    expect(find.text('No emergency alerts.'), findsOneWidget);

    await app.tap(find.text('Network'));
    expect(find.text('Not provided by this transport'), findsOneWidget);
    await app.reveal(find.byKey(const Key('topology-empty')));
    expect(find.byKey(const Key('topology-empty')), findsOneWidget);
    await app.dispose();
  });

  testWidgets('offline messaging queues a private message and marks a failed one', (tester) async {
    final app = TestApp(tester);
    await app.start(identityName: 'Rahim', onboardingDone: true);
    final karim = await cardOf('Karim');
    final karimId = await app.container
        .read(contactActionsProvider)
        .saveCard(karim, verified: true);

    await app.tap(find.text('Messages'));
    await app.tap(find.byKey(const Key('new-message')));
    await app.tap(find.text('Karim'));
    expect(find.byKey(const Key('private-notice')), findsOneWidget);
    expect(find.text('Verified'), findsWidgets);

    await tester.enterText(find.byKey(const Key('chat-input')), 'Are you safe?');
    await app.tap(find.byKey(const Key('chat-send')));
    await app.settle(12);

    // Mesh is off and nobody is in range: the message waits, encrypted.
    final stored = await app.db.select(app.db.chatMessages).getSingle();
    expect(stored.body, 'Are you safe?');
    expect(stored.state, DeliveryState.queued.index);
    expect(find.text('Are you safe?'), findsOneWidget);
    expect(find.text('Waiting for a peer'), findsOneWidget);
    final relay = await app.db.select(app.db.messageInventory).getSingle();
    expect(relay.recipientId, karimId);
    expect(String.fromCharCodes(relay.envelope!).contains('Are you safe?'), isFalse);

    // A recipient whose key is unknown: nothing is sent, the failure is shown.
    final failure = await app.container
        .read(meshControllerProvider.notifier)
        .engine!
        .sendDirectMessage('ab' * 16, 'hello')
        .then<Object?>((_) => null, onError: (Object e) => e);
    expect(failure, isNotNull);
    await app.dispose();
  });

  testWidgets('sending to an identity without a known key shows an error', (tester) async {
    final app = TestApp(tester);
    await app.start(identityName: 'Rahim', onboardingDone: true);
    final stranger = 'cd' * 16;
    await app.tap(find.text('Messages'));
    // A chat with an id that was never seen on the mesh.
    await app.open('/messages/chat/$stranger');

    expect(find.text('Unverified'), findsWidgets);
    await tester.enterText(find.byKey(const Key('chat-input')), 'hello?');
    await app.tap(find.byKey(const Key('chat-send')));
    await app.settle(10);

    expect(find.textContaining('encryption key is not known'), findsOneWidget);
    final row = await app.db.select(app.db.chatMessages).getSingle();
    expect(row.state, DeliveryState.failed.index);
    expect(find.text('Failed'), findsOneWidget);
    expect(
      await app.db.select(app.db.messageInventory).get(),
      isEmpty,
      reason: 'nothing was put on the mesh',
    );
    await app.dispose();
  });

  testWidgets('SOS needs a deliberate hold; a short press sends nothing', (tester) async {
    final app = TestApp(tester);
    await app.start(identityName: 'Rahim', onboardingDone: true);
    await app.tap(find.byKey(const Key('sos-button')));

    expect(find.byKey(const Key('sos-disclaimer')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('sos-disclaimer')),
        matching: find.textContaining('ambulance are not notified'),
      ),
      findsOneWidget,
    );
    await app.tap(find.byKey(const Key('sos-category-fire')));

    final hold = find.byKey(const Key('sos-hold'));
    await app.reveal(hold);
    // Announced once by a screen reader, not once per nested text.
    expect(find.bySemanticsLabel('Hold to send SOS'), findsOneWidget);

    // Short press: released after half a second.
    var gesture = await tester.startGesture(tester.getCenter(hold));
    await tester.pump(const Duration(milliseconds: 500));
    await gesture.up();
    await app.settle();
    expect(await app.db.select(app.db.emergencyAlerts).get(), isEmpty);

    // Full two-second hold.
    gesture = await tester.startGesture(tester.getCenter(hold));
    for (var i = 0; i < 26; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await gesture.up();
    await app.settle(16);

    final alert = await app.db.select(app.db.emergencyAlerts).getSingle();
    expect(alert.category, SosCategory.fire.code);
    expect(alert.isOwn, isTrue);
    expect(alert.latitude, isNull, reason: 'location was not requested');
    expect(app.location.calls, 0);
    // The detail screen never claims that help is coming.
    expect(find.byKey(const Key('sos-status')), findsOneWidget);
    expect(find.text('Active'), findsWidgets);
    await app.reveal(find.textContaining('do not prove that help is on the way'));
    expect(find.textContaining('do not prove that help is on the way'), findsOneWidget);
    await app.dispose();
  });

  testWidgets('SOS can be confirmed in a dialog and cancelled by its author', (tester) async {
    final app = TestApp(tester);
    await app.start(identityName: 'Rahim', onboardingDone: true);
    await app.tap(find.byKey(const Key('sos-button')));

    await app.tap(find.byKey(const Key('sos-confirm-accessible')));
    expect(find.text('Send this SOS?'), findsOneWidget);
    await app.tap(find.text('Cancel'));
    expect(await app.db.select(app.db.emergencyAlerts).get(), isEmpty);

    await app.tap(find.byKey(const Key('sos-confirm-accessible')));
    await app.tap(find.widgetWithText(FilledButton, 'Send SOS'));
    await app.settle(16);
    expect(await app.db.select(app.db.emergencyAlerts).get(), hasLength(1));

    app.now += 5000;
    await app.tap(find.byKey(const Key('sos-cancel')));
    await app.tap(find.widgetWithText(FilledButton, 'Cancel alert'));
    await app.settle(16);
    final alert = await app.db.select(app.db.emergencyAlerts).getSingle();
    expect(alert.status, SosStatus.cancelled.code);
    expect(find.text('Cancelled by sender'), findsOneWidget);
    await app.dispose();
  });

  testWidgets('language switches between English and Bengali', (tester) async {
    final app = TestApp(tester);
    await app.start();
    expect(find.text('Communicate when networks are down'), findsOneWidget);

    await app.tap(find.text('বাংলা'));
    expect(find.text('নেটওয়ার্ক বন্ধ থাকলেও যোগাযোগ'), findsOneWidget);
    await app.reveal(find.text('এগিয়ে যান'));
    expect(find.text('এগিয়ে যান'), findsOneWidget);
    expect(app.container.read(settingsProvider).localeCode, 'bn');
    final saved = await (app.db.select(
      app.db.appSettings,
    )..where((t) => t.key.equals('locale'))).getSingle();
    expect(saved.value, 'bn');

    await app.tap(find.text('English'));
    expect(app.container.read(settingsProvider).localeCode, 'en');
    await app.reveal(find.text('Continue'));
    expect(find.text('Continue'), findsOneWidget);
    await app.dispose();
  });

  testWidgets('the main screens render in Bengali', (tester) async {
    final app = TestApp(tester);
    await app.start(identityName: 'রহিম', onboardingDone: true);
    await app.container.read(settingsProvider.notifier).setLocale('bn');
    await app.settle();

    expect(find.text('মেশ বন্ধ'), findsOneWidget);
    expect(find.text('হোম'), findsOneWidget);
    await app.tap(find.text('বার্তা'));
    expect(find.text('এখনও কোনো কথোপকথন নেই।'), findsOneWidget);
    await app.tap(find.text('সেটিংস'));
    expect(find.text('রহিম'), findsOneWidget);
    await app.dispose();
  });

  testWidgets('location errors are reported and no position is invented', (tester) async {
    final app = TestApp(tester);
    await app.start(identityName: 'Rahim', onboardingDone: true);
    await app.open('/location');

    expect(find.byKey(const Key('location-none')), findsOneWidget);
    expect(find.byKey(const Key('location-share-public')), findsNothing);

    app.location.result = const LocationResult.failed(LocationFailure.serviceDisabled);
    await app.tap(find.byKey(const Key('location-get')));
    expect(find.text('Location is turned off on this phone.'), findsOneWidget);
    expect(find.byKey(const Key('location-none')), findsOneWidget);
    expect(find.byKey(const Key('location-coordinates')), findsNothing);

    // Invalid manual coordinates are refused.
    await app.tap(find.byKey(const Key('location-manual-toggle')));
    await tester.enterText(find.byKey(const Key('location-lat')), '123');
    await tester.enterText(find.byKey(const Key('location-lon')), '90.4');
    await app.tap(find.byKey(const Key('location-manual-apply')));
    expect(find.textContaining('latitude between -90 and 90'), findsOneWidget);
    expect(find.byKey(const Key('location-coordinates')), findsNothing);

    // A real fix is shown with its accuracy; an old one is flagged.
    app.location.result = LocationResult.fix(dhaka(app.now - 20 * 60 * 1000));
    await app.tap(find.byKey(const Key('location-get')));
    expect(find.text('23.81030° N, 90.41250° E'), findsOneWidget);
    expect(find.text('± 12 m'), findsOneWidget);
    expect(find.textContaining('Old position'), findsOneWidget);
    // Nothing was broadcast just by looking.
    expect(await app.db.select(app.db.messageInventory).get(), isEmpty);
    await app.dispose();
  });
}
