import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../core/services/providers.dart';
import '../../core/services/queries.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/mesh_widgets.dart';
import '../../database/app_database.dart';
import 'topology_view.dart';

/// How long an identity heard about through relays stays in the overview.
const Duration _remoteRecency = Duration(hours: 6);

class NetworkScreen extends ConsumerWidget {
  const NetworkScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final mesh = ref.watch(meshControllerProvider);
    final snapshot = mesh.snapshot;
    final peers = ref.watch(peersProvider).value ?? const <Peer>[];
    final counts = ref.watch(networkCountsProvider).value;
    final directory = ref.watch(directoryProvider);
    final activeEmergencies = (ref.watch(emergenciesProvider).value ?? const [])
        .where(isActiveEmergency)
        .length;
    final now = ref.watch(clockProvider)();
    final me = ref.watch(identityProvider);

    final direct = peers.where((p) => p.connected).toList();
    final remote = peers
        .where(
          (p) =>
              !p.connected &&
              p.hopDistance != null &&
              p.hopDistance! > 0 &&
              now - p.lastSeen < _remoteRecency.inMilliseconds,
        )
        .toList();
    final lastSync = peers
        .map((p) => p.lastSyncAt)
        .whereType<int>()
        .fold<int?>(null, (a, b) => a == null || b > a ? b : a);
    final connectedEndpoints = {for (final s in snapshot?.sessions ?? const []) s.endpointId};
    final discoveredOnly = (snapshot?.discovered ?? const [])
        .where((d) => !connectedEndpoints.contains(d.endpointId))
        .length;

    String label(Peer p) =>
        directory.nameOf(p.deviceId) ??
        (p.displayName.isEmpty ? shortId(p.deviceId) : p.displayName);

    final nodes = [
      for (final p in direct)
        TopologyNode(id: p.deviceId, label: label(p), link: TopologyLink.direct, hops: 0),
      for (final p in remote)
        TopologyNode(
          id: p.deviceId,
          label: label(p),
          link: TopologyLink.inferred,
          parentId: p.reportedBy,
          hops: p.hopDistance,
        ),
    ];
    final transport = snapshot?.transport;
    String yesNo(bool? v) => v == null ? l.unavailable : (v ? l.networkYes : l.networkNo);

    return Scaffold(
      appBar: AppBar(
        title: Text(l.networkTitle),
        actions: [
          IconButton(
            tooltip: l.networkPeersTitle,
            icon: const Icon(Icons.people_outline),
            onPressed: () => context.push(Routes.peers),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          const MeshProblems(),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.networkTransport, style: context.text.titleSmall),
                  const SizedBox(height: 4),
                  Text(snapshot?.capabilities.name ?? l.unavailable, style: context.text.bodyLarge),
                  KeyValueRow(l.meshOn, yesNo(mesh.enabled)),
                  KeyValueRow(
                    l.networkAdvertising,
                    yesNo(mesh.enabled ? transport?.advertising : false),
                  ),
                  KeyValueRow(
                    l.networkDiscovering,
                    yesNo(mesh.enabled ? transport?.discovering : false),
                  ),
                  KeyValueRow(
                    l.networkSignal,
                    (snapshot?.capabilities.providesSignalStrength ?? false)
                        ? l.unavailable
                        : l.networkSignalUnavailable,
                  ),
                  KeyValueRow(
                    l.networkLastSync,
                    lastSync == null ? l.networkNever : formatAgo(l, lastSync, now),
                  ),
                  if (mesh.enabled)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () =>
                            ref.read(meshControllerProvider.notifier).engine?.scanNow(),
                        icon: const Icon(Icons.radar),
                        label: Text(l.networkScanNow),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 1.05,
            children: [
              StatTile(
                key: const Key('net-direct'),
                label: l.networkDirectPeers,
                value: '${direct.length}',
                onTap: () => context.push(Routes.peers),
              ),
              StatTile(label: l.networkDiscovered, value: '$discoveredOnly'),
              StatTile(label: l.networkRemotePeers, value: '${remote.length}'),
              StatTile(label: l.networkQueued, value: counts == null ? '–' : '${counts.queued}'),
              StatTile(
                label: l.networkForwarded,
                value: counts == null ? '–' : '${counts.forwardOperations}',
              ),
              StatTile(
                label: l.networkDelivered,
                value: counts == null ? '–' : '${counts.delivered}',
              ),
              StatTile(label: l.networkExpired, value: counts == null ? '–' : '${counts.expired}'),
              StatTile(
                label: l.networkActiveEmergencies,
                value: '$activeEmergencies',
                onTap: () => context.go(Routes.emergency),
              ),
              StatTile(
                label: l.networkRelayStore,
                value: counts == null ? '–' : '${counts.relayMessages}',
              ),
            ],
          ),
          if (counts != null)
            Padding(
              padding: const EdgeInsets.only(top: 6, left: 4),
              child: Text(
                '${l.networkRelayStore}: '
                '${l.networkRelayStoreValue(counts.relayMessages, formatBytes(counts.relayBytes))}',
                style: context.text.bodySmall?.copyWith(color: context.colors.onSurfaceVariant),
              ),
            ),
          SectionHeader(l.networkTopology),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  if (nodes.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 32),
                      child: Text(l.networkNoTopology, key: const Key('topology-empty')),
                    )
                  else
                    TopologyView(
                      selfLabel: me?.displayName ?? l.networkLegendThis,
                      nodes: nodes,
                      onTap: (n) => context.push(Routes.contact(n.id)),
                    ),
                  const Divider(height: 24),
                  _Legend(
                    color: context.colors.primary,
                    dashed: false,
                    text: l.networkLegendDirect,
                  ),
                  _Legend(color: AppColors.warning, dashed: true, text: l.networkLegendInferred),
                  const SizedBox(height: 8),
                  Text(
                    l.networkTopologyNote,
                    style: context.text.bodySmall?.copyWith(color: context.colors.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.dashed, required this.text});

  final Color color;
  final bool dashed;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: dashed ? null : color,
            border: Border.all(color: color, width: 2),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: context.text.bodySmall)),
      ],
    ),
  );
}
