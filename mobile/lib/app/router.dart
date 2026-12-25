import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/services/providers.dart';
import '../features/contacts/contact_detail_screen.dart';
import '../features/contacts/contacts_screen.dart';
import '../features/contacts/my_code_screen.dart';
import '../features/contacts/scan_screen.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/emergency/emergency_detail_screen.dart';
import '../features/emergency/emergency_feed_screen.dart';
import '../features/emergency/safety_status_screen.dart';
import '../features/emergency/sos_screen.dart';
import '../features/location/location_screen.dart';
import '../features/messaging/chat_screen.dart';
import '../features/messaging/conversations_screen.dart';
import '../features/messaging/new_message_screen.dart';
import '../features/network/network_screen.dart';
import '../features/network/peers_screen.dart';
import '../features/onboarding/identity_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/onboarding/permissions_screen.dart';
import '../features/onboarding/splash_screen.dart';
import '../features/settings/about_screen.dart';
import '../features/settings/diagnostics_screen.dart';
import '../features/settings/settings_screen.dart';
import 'shell.dart';

abstract final class Routes {
  static const splash = '/splash';
  static const onboarding = '/onboarding';
  static const identity = '/onboarding/identity';
  static const onboardingPermissions = '/onboarding/permissions';
  static const home = '/home';
  static const messages = '/messages';
  static const newMessage = '/messages/new';
  static const emergency = '/emergency';
  static const sos = '/emergency/sos';
  static const safety = '/safety';
  static const network = '/network';
  static const peers = '/network/peers';
  static const settings = '/settings';
  static const diagnostics = '/settings/diagnostics';
  static const about = '/settings/about';
  static const permissions = '/settings/permissions';
  static const contacts = '/contacts';
  static const scan = '/contacts/scan';
  static const myCode = '/contacts/my-code';
  static const location = '/location';

  static String chat(String conversationId) => '/messages/chat/$conversationId';
  static String emergencyDetail(String id) => '/emergency/alert/$id';
  static String contact(String deviceId) => '/contacts/detail/$deviceId';
}

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: Routes.splash,
    redirect: (context, state) {
      final ready = ref.read(identityProvider) != null && ref.read(settingsProvider).onboardingDone;
      final location = state.matchedLocation;
      final setupRoute = location == Routes.splash || location.startsWith(Routes.onboarding);
      if (!ready && !setupRoute) return Routes.onboarding;
      return null;
    },
    routes: [
      GoRoute(path: Routes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(
        path: Routes.onboarding,
        builder: (_, _) => const OnboardingScreen(),
        routes: [
          GoRoute(path: 'identity', builder: (_, _) => const IdentityScreen()),
          GoRoute(
            path: 'permissions',
            builder: (_, _) => const PermissionsScreen(onboarding: true),
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.home, builder: (_, _) => const DashboardScreen())],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.messages,
                builder: (_, _) => const ConversationsScreen(),
                routes: [
                  GoRoute(path: 'new', builder: (_, _) => const NewMessageScreen()),
                  GoRoute(
                    path: 'chat/:id',
                    builder: (_, state) => ChatScreen(conversationId: state.pathParameters['id']!),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.emergency,
                builder: (_, _) => const EmergencyFeedScreen(),
                routes: [
                  GoRoute(path: 'sos', builder: (_, _) => const SosScreen()),
                  GoRoute(
                    path: 'alert/:id',
                    builder: (_, state) =>
                        EmergencyDetailScreen(emergencyId: state.pathParameters['id']!),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.network,
                builder: (_, _) => const NetworkScreen(),
                routes: [GoRoute(path: 'peers', builder: (_, _) => const PeersScreen())],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.settings,
                builder: (_, _) => const SettingsScreen(),
                routes: [
                  GoRoute(path: 'diagnostics', builder: (_, _) => const DiagnosticsScreen()),
                  GoRoute(path: 'about', builder: (_, _) => const AboutScreen()),
                  GoRoute(
                    path: 'permissions',
                    builder: (_, _) => const PermissionsScreen(onboarding: false),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: Routes.contacts,
        builder: (_, _) => const ContactsScreen(),
        routes: [
          GoRoute(path: 'scan', builder: (_, _) => const ScanScreen()),
          GoRoute(path: 'my-code', builder: (_, _) => const MyCodeScreen()),
          GoRoute(
            path: 'detail/:id',
            builder: (_, state) => ContactDetailScreen(deviceId: state.pathParameters['id']!),
          ),
        ],
      ),
      GoRoute(
        path: Routes.location,
        builder: (_, state) => LocationScreen(recipientId: state.uri.queryParameters['to']),
      ),
      GoRoute(path: Routes.safety, builder: (_, _) => const SafetyStatusScreen()),
    ],
  );
});
