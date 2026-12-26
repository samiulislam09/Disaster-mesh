import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../core/services/platform_services.dart';
import '../../core/services/providers.dart';
import '../../core/services/queries.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/mesh_widgets.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final mesh = ref.watch(meshControllerProvider);
    final counts = ref.watch(networkCountsProvider).value;
    final alerts = (ref.watch(emergenciesProvider).value ?? const []).take(3).toList();
    final link = ref.watch(networkLinkProvider).value;
    final transport = mesh.snapshot?.transport;

    final String statusLine;
    if (!mesh.enabled) {
      statusLine = l.meshOff;
    } else if (transport != null && !transport.available) {
      statusLine = l.meshUnavailable;
    } else if (transport?.discovering ?? false) {
      statusLine = l.meshSearching;
    } else if (mesh.snapshot?.discoveryFailed ?? false) {
      statusLine = l.meshScanFailed;
    } else {
      statusLine = l.meshIdle;
    }

    return Scaffold(
      appBar: AppBar(title: Text(l.appName)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        mesh.enabled ? Icons.hub : Icons.hub_outlined,
                        color: mesh.enabled
                            ? context.colors.primary
                            : context.colors.onSurfaceVariant,
                        size: 28,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              mesh.enabled ? l.meshOn : l.meshOff,
                              key: const Key('mesh-status'),
                              style: context.text.titleLarge,
                            ),
                            if (mesh.enabled)
                              Text(
                                statusLine,
                                style: context.text.bodyMedium?.copyWith(
                                  color: context.colors.onSurfaceVariant,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: mesh.enabled
                        ? OutlinedButton.icon(
                            key: const Key('mesh-toggle'),
                            onPressed: () => ref.read(meshControllerProvider.notifier).disable(),
                            icon: const Icon(Icons.stop_circle_outlined),
                            label: Text(l.meshStop),
                          )
                        : FilledButton.icon(
                            key: const Key('mesh-toggle'),
                            onPressed: () async {
                              final problem = await ref
                                  .read(meshControllerProvider.notifier)
                                  .enable();
                              if (problem != null && context.mounted) {
                                context.showMessage(startProblemText(l, problem));
                              }
                            },
                            icon: const Icon(Icons.play_circle_outline),
                            label: Text(l.meshStart),
                          ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          const MeshProblems(),
          Row(
            children: [
              Expanded(
                child: StatTile(
                  key: const Key('stat-peers'),
                  icon: Icons.people_outline,
                  label: l.dashboardPeers,
                  value: '${mesh.connectedPeers}',
                  onTap: () => context.push(Routes.peers),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: StatTile(
                  key: const Key('stat-pending'),
                  icon: Icons.schedule_send_outlined,
                  label: l.dashboardPending,
                  value: counts == null ? '–' : '${counts.pending}',
                  onTap: () => context.go(Routes.messages),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: Icon(link == NetworkLink.none ? Icons.public_off : Icons.public),
              title: Text(l.dashboardInternet),
              subtitle: Text(
                '${switch (link) {
                  null => l.unavailable,
                  NetworkLink.none => l.internetNone,
                  NetworkLink.wifi => l.internetWifi,
                  NetworkLink.mobile => l.internetMobile,
                  NetworkLink.other => l.internetOther,
                }}\n${l.internetNotNeeded}',
              ),
              isThreeLine: true,
            ),
          ),
          const SizedBox(height: 16),
          Semantics(
            button: true,
            label: l.sosButtonHint,
            child: SizedBox(
              height: 96,
              child: FilledButton(
                key: const Key('sos-button'),
                style: FilledButton.styleFrom(
                  backgroundColor: context.colors.error,
                  foregroundColor: context.colors.onError,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                ),
                onPressed: () => context.push(Routes.sos),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l.sosButton,
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 4,
                      ),
                    ),
                    Text(l.sosButtonHint),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const Key('safety-action'),
            onPressed: () => context.push(Routes.safety),
            icon: const Icon(Icons.health_and_safety_outlined),
            label: Text(l.dashboardSafetyAction),
          ),
          SectionHeader(
            l.dashboardRecentAlerts,
            trailing: TextButton(
              onPressed: () => context.go(Routes.emergency),
              child: Text(l.dashboardSeeAll),
            ),
          ),
          if (alerts.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
              child: Text(
                l.dashboardNoAlerts,
                style: context.text.bodyMedium?.copyWith(color: context.colors.onSurfaceVariant),
              ),
            )
          else
            for (final alert in alerts)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: EmergencyTile(alert: alert),
              ),
          const SizedBox(height: 16),
          InfoBanner(text: l.experimentalBanner),
        ],
      ),
    );
  }
}
