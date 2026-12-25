import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../core/services/providers.dart';
import '../../core/widgets/common.dart';

/// Introduction and language choice. Leads to identity creation.
class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final locale = ref.watch(settingsProvider).localeCode;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 12),
            Icon(Icons.hub, size: 56, color: context.colors.primary),
            const SizedBox(height: 16),
            Text(l.appName, style: context.text.headlineMedium, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            Text(l.languageTitle, style: context.text.titleSmall),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              key: const Key('language-selector'),
              segments: [
                ButtonSegment(value: 'en', label: Text(l.languageEnglish)),
                ButtonSegment(value: 'bn', label: Text(l.languageBengali)),
              ],
              selected: {locale},
              showSelectedIcon: false,
              onSelectionChanged: (s) => ref.read(settingsProvider.notifier).setLocale(s.first),
            ),
            const SizedBox(height: 24),
            Text(l.onboardingWelcomeTitle, style: context.text.titleLarge),
            const SizedBox(height: 8),
            Text(l.onboardingWelcomeBody, style: context.text.bodyLarge),
            const SizedBox(height: 24),
            Text(l.onboardingHowTitle, style: context.text.titleMedium),
            const SizedBox(height: 8),
            for (final (icon, text) in [
              (Icons.bluetooth_searching, l.onboardingHow1),
              (Icons.alt_route, l.onboardingHow2),
              (Icons.inventory_2_outlined, l.onboardingHow3),
            ])
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(icon, color: context.colors.primary),
                    const SizedBox(width: 12),
                    Expanded(child: Text(text, style: context.text.bodyLarge)),
                  ],
                ),
              ),
            const SizedBox(height: 20),
            InfoBanner(
              tone: BannerTone.warning,
              text: '${l.onboardingLimitsTitle}. ${l.onboardingLimitsBody}',
            ),
            const SizedBox(height: 24),
            FilledButton(
              key: const Key('onboarding-continue'),
              onPressed: () => context.go(Routes.identity),
              child: Text(l.actionContinue),
            ),
          ],
        ),
      ),
    );
  }
}
