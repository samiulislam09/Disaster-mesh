import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/services/providers.dart';
import '../../core/services/queries.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common.dart';
import '../../database/app_database.dart';
import '../../mesh/transport/nearby_transport.dart';

final _environmentProvider = FutureProvider.autoDispose<TransportEnvironment>(
  (ref) => ref.watch(meshPlatformProvider).environment(),
);

/// Counters and events for troubleshooting. Contains identifiers, sizes and
/// reasons only; message content is never recorded here or in logs.
class DiagnosticsScreen extends ConsumerWidget {
  const DiagnosticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final mesh = ref.watch(meshControllerProvider);
    final stats = mesh.snapshot?.stats;
    final counts = ref.watch(networkCountsProvider).value;
    final events = ref.watch(networkEventsProvider).value ?? const <NetworkEvent>[];
    final env = ref.watch(_environmentProvider).value;
    final lastError = mesh.snapshot?.lastError;

    final rows = <(String, String)>[
      (l.networkTransport, mesh.snapshot?.capabilities.name ?? l.unavailable),
      (l.diagnosticsFramesIn, '${stats?.framesIn ?? 0}'),
      (l.diagnosticsFramesOut, '${stats?.framesOut ?? 0}'),
      (l.diagnosticsBytesIn, formatBytes(stats?.bytesIn ?? 0)),
      (l.diagnosticsBytesOut, formatBytes(stats?.bytesOut ?? 0)),
      (l.diagnosticsAccepted, '${stats?.accepted ?? 0}'),
      (l.networkForwarded, '${stats?.forwarded ?? 0}'),
      (l.diagnosticsDuplicates, '${stats?.duplicates ?? 0}'),
      for (final e in (stats?.rejected.entries ?? const Iterable.empty()))
        ('${l.diagnosticsRejected}: ${e.key.name}', '${e.value}'),
    ];
    final storage = <(String, String)>[
      (l.diagnosticsInventory, counts == null ? '–' : '${counts.inventoryIds}'),
      (
        l.networkRelayStore,
        counts == null
            ? '–'
            : l.networkRelayStoreValue(counts.relayMessages, formatBytes(counts.relayBytes)),
      ),
      (l.diagnosticsAndroid, env == null ? l.unavailable : '${env.sdkInt}'),
      (l.diagnosticsDevice, env == null ? l.unavailable : '${env.manufacturer} ${env.model}'),
      (
        l.diagnosticsLastError,
        lastError == null ? l.diagnosticsNone : '${lastError.kind.name}: ${lastError.message}',
      ),
    ];

    String report() => [
      for (final (k, v) in [...rows, ...storage]) '$k: $v',
      '',
      for (final e in events.take(100))
        '${formatDateTime(e.at)} ${e.kind}'
            '${e.peerId == null ? '' : ' ${shortId(e.peerId!)}'}'
            '${e.detail.isEmpty ? '' : ' (${e.detail})'}',
    ].join('\n');

    return Scaffold(
      appBar: AppBar(
        title: Text(l.diagnosticsTitle),
        actions: [
          IconButton(
            tooltip: l.diagnosticsCopy,
            icon: const Icon(Icons.copy),
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: report()));
              if (context.mounted) context.showMessage(l.copied);
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          InfoBanner(text: l.diagnosticsNoContent),
          SectionHeader(l.diagnosticsCounters),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(children: [for (final (k, v) in rows) KeyValueRow(k, v)]),
            ),
          ),
          SectionHeader(l.diagnosticsDatabase),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(children: [for (final (k, v) in storage) KeyValueRow(k, v)]),
            ),
          ),
          SectionHeader('${l.diagnosticsEvents} (${events.length})'),
          if (events.isEmpty)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(l.diagnosticsNoEvents, key: const Key('diagnostics-no-events')),
            )
          else
            for (final e in events)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Text(
                  '${formatDateTime(e.at)}  ${e.kind}'
                  '${e.peerId == null ? '' : '  ${shortId(e.peerId!)}'}'
                  '${e.detail.isEmpty ? '' : '  ${e.detail}'}',
                  style: context.text.bodySmall?.copyWith(fontFamily: 'monospace'),
                ),
              ),
        ],
      ),
    );
  }
}
