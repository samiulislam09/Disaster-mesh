import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../core/services/providers.dart';
import '../../core/services/queries.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common.dart';
import '../../database/app_database.dart';

/// Directly connected peers, endpoints seen by discovery, and identities
/// known only through relayed announcements.
class PeersScreen extends ConsumerWidget {
  const PeersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final mesh = ref.watch(meshControllerProvider);
    final peers = ref.watch(peersProvider).value ?? const <Peer>[];
    final directory = ref.watch(directoryProvider);
    final now = ref.watch(clockProvider)();
    final snapshot = mesh.snapshot;

    final connected = peers.where((p) => p.connected).toList();
    final handshaking = (snapshot?.sessions ?? const []).where((s) => !s.authenticated).toList();
    final sessionEndpoints = {for (final s in snapshot?.sessions ?? const []) s.endpointId};
    final discovered = (snapshot?.discovered ?? const [])
        .where((d) => !sessionEndpoints.contains(d.endpointId))
        .toList();
    final others = peers.where((p) => !p.connected).toList();
    final empty = connected.isEmpty && handshaking.isEmpty && discovered.isEmpty && others.isEmpty;

    String name(Peer p) =>
        directory.nameOf(p.deviceId) ??
        (p.displayName.isEmpty ? shortId(p.deviceId) : p.displayName);

    Widget tile(Peer p) => ListTile(
      leading: Icon(
        p.connected ? Icons.wifi_tethering : Icons.person_outline,
        color: p.connected ? context.colors.primary : null,
      ),
      title: Row(
        children: [
          Flexible(child: Text(name(p), overflow: TextOverflow.ellipsis)),
          const SizedBox(width: 8),
          TrustBadge(verified: directory.isVerified(p.deviceId)),
        ],
      ),
      subtitle: Text(
        [
          if (p.connected) l.peerConnected else l.peerSeen(formatAgo(l, p.lastSeen, now)),
          if (!p.connected)
            (p.hopDistance == null || p.hopDistance == 0)
                ? l.networkHopsUnknown
                : l.networkHops(p.hopDistance!),
          if (!p.connected && p.reportedBy != null)
            l.peerVia(directory.nameOf(p.reportedBy!) ?? shortId(p.reportedBy!)),
          if (p.protocolVersion != null) l.peerProtocol(p.protocolVersion!),
          '${l.networkSignal}: ${l.networkSignalUnavailable}',
        ].join(' · '),
      ),
      isThreeLine: true,
      onTap: () => context.push(Routes.contact(p.deviceId)),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l.networkPeersTitle)),
      body: empty
          ? EmptyState(
              icon: Icons.people_outline,
              title: l.networkPeersEmpty,
              hint: l.networkPeersEmptyHint,
            )
          : ListView(
              children: [
                if (connected.isNotEmpty || handshaking.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: SectionHeader('${l.networkDirectPeers} (${connected.length})'),
                  ),
                for (final p in connected) tile(p),
                for (final s in handshaking)
                  ListTile(
                    leading: const Icon(Icons.sync),
                    title: Text(s.peerName.isEmpty ? s.endpointId : s.peerName),
                    subtitle: Text(l.peerHandshaking),
                  ),
                if (discovered.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: SectionHeader('${l.networkDiscovered} (${discovered.length})'),
                  ),
                for (final d in discovered)
                  ListTile(
                    leading: const Icon(Icons.bluetooth_searching),
                    title: Text(d.advertisedName),
                    subtitle: Text(
                      '${l.peerAdvertised} · ${l.peerSeen(formatAgo(l, d.foundAt, now))}',
                    ),
                  ),
                if (others.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: SectionHeader('${l.networkRemotePeers} (${others.length})'),
                  ),
                for (final p in others) tile(p),
              ],
            ),
    );
  }
}
