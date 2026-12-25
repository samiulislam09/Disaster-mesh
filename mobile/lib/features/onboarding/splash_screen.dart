import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../core/services/providers.dart';
import '../../core/widgets/common.dart';

/// Shown for one frame while the router decides where to go. Start-up work
/// (database, keys, mesh resume) already finished before the UI was created.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final ready = ref.read(identityProvider) != null && ref.read(settingsProvider).onboardingDone;
      context.go(ready ? Routes.home : Routes.onboarding);
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.hub, size: 72, color: context.colors.primary),
          const SizedBox(height: 16),
          Text(context.l10n.appName, style: context.text.headlineMedium),
        ],
      ),
    ),
  );
}
