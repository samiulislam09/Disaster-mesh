import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../core/services/queries.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/mesh_widgets.dart';

/// Emergency tab: the SOS action and the feed of alerts this phone has seen.
class EmergencyFeedScreen extends ConsumerWidget {
  const EmergencyFeedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final alerts = ref.watch(emergenciesProvider).value ?? const [];
    final active = alerts.where(isActiveEmergency).toList();
    final past = alerts.where((a) => !isActiveEmergency(a)).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(l.emergencyTitle),
        actions: [
          IconButton(
            tooltip: l.safetyTitle,
            icon: const Icon(Icons.health_and_safety_outlined),
            onPressed: () => context.push(Routes.safety),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          SizedBox(
            height: 72,
            child: FilledButton.icon(
              key: const Key('emergency-sos'),
              style: FilledButton.styleFrom(
                backgroundColor: context.colors.error,
                foregroundColor: context.colors.onError,
              ),
              onPressed: () => context.push(Routes.sos),
              icon: const Icon(Icons.sos, size: 28),
              label: Text(l.sosTitle, style: const TextStyle(fontSize: 20)),
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => context.push(Routes.safety),
            icon: const Icon(Icons.health_and_safety_outlined),
            label: Text(l.safetyTitle),
          ),
          if (alerts.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 32),
              child: EmptyState(
                icon: Icons.notifications_none,
                title: l.emergencyFeedEmpty,
                hint: l.emergencyFeedEmptyHint,
              ),
            ),
          if (active.isNotEmpty) SectionHeader('${l.emergencyActive} (${active.length})'),
          for (final a in active)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: EmergencyTile(alert: a),
            ),
          if (past.isNotEmpty) SectionHeader(l.emergencyPast),
          for (final a in past)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: EmergencyTile(alert: a),
            ),
        ],
      ),
    );
  }
}
