import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/services/providers.dart';
import '../../core/services/queries.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/mesh_widgets.dart';
import '../../database/app_database.dart';
import '../../mesh/protocol/constants.dart';
import '../../mesh/routing/mesh_state.dart';
import '../location/location_controller.dart';
import '../location/offline_map.dart';
import 'labels.dart';

class EmergencyDetailScreen extends ConsumerWidget {
  const EmergencyDetailScreen({super.key, required this.emergencyId});

  final String emergencyId;

  Future<void> _run(BuildContext context, Future<Object?> Function() action, String done) async {
    final l = context.l10n;
    try {
      await action();
      if (context.mounted) context.showMessage(done);
    } on MeshException catch (e) {
      if (context.mounted) {
        context.showMessage(
          e.reason == MeshFailure.rateLimited ? l.chatRateLimited : meshFailureText(l, e.reason),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final alert = ref.watch(emergencyProvider(emergencyId)).value;
    final responses =
        ref.watch(emergencyResponsesProvider(emergencyId)).value ?? const <EmergencyResponse>[];
    final directory = ref.watch(directoryProvider);
    final engine = ref.watch(meshControllerProvider.notifier).engine;
    final mine = ref.watch(locationControllerProvider).point;
    final now = ref.watch(clockProvider)();

    if (alert == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l.sosDetailTitle)),
        body: EmptyState(icon: Icons.search_off, title: l.unavailable),
      );
    }
    final active = isActiveEmergency(alert);
    final senderName = alert.isOwn
        ? l.you
        : (directory.nameOf(alert.senderId) ??
              (alert.senderName.isEmpty ? shortId(alert.senderId) : alert.senderName));
    final hasLocation = alert.latitude != null && alert.longitude != null;

    return Scaffold(
      appBar: AppBar(title: Text(l.sosDetailTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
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
                        sosCategoryIcon(alert.category),
                        color: active ? context.colors.error : context.colors.onSurfaceVariant,
                        size: 32,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          sosCategoryLabel(l, alert.category),
                          style: context.text.titleLarge,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    sosStatusLabel(l, alert.status),
                    key: const Key('sos-status'),
                    style: context.text.titleMedium?.copyWith(
                      color: active ? context.colors.error : context.colors.onSurfaceVariant,
                    ),
                  ),
                  if (alert.statusNote.isNotEmpty) Text(alert.statusNote),
                  if (alert.description.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(alert.description, style: context.text.bodyLarge),
                  ],
                  const Divider(height: 24),
                  Row(
                    children: [
                      Expanded(child: Text('${l.sosFrom}: $senderName')),
                      if (!alert.isOwn) TrustBadge(verified: directory.isVerified(alert.senderId)),
                    ],
                  ),
                  if (alert.isOwn)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(l.emergencyMine, style: context.text.labelMedium),
                    ),
                  KeyValueRow(l.sosPeople, l.sosPeopleCount(alert.peopleCount)),
                  KeyValueRow(l.sosCreatedAt, formatDateTime(alert.createdAt)),
                  KeyValueRow(l.sosExpiresAt, formatDateTime(alert.expiresAt)),
                  if (!alert.isOwn)
                    KeyValueRow(
                      l.sosReceivedVia,
                      '${formatAgo(l, alert.receivedAt, now)} · ${l.chatHops(alert.hopCount)}',
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: !hasLocation
                  ? Text(l.sosNoLocation)
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SelectableText(
                          formatCoordinates(alert.latitude!, alert.longitude!),
                          style: context.text.titleMedium?.copyWith(fontFamily: 'monospace'),
                        ),
                        Text(
                          [
                            alert.accuracyMeters == null
                                ? l.locationAccuracyUnknown
                                : l.locationAccuracyValue(alert.accuracyMeters!.round().toString()),
                            if (alert.locationCapturedAt != null)
                              '${l.locationCaptured} ${formatDateTime(alert.locationCapturedAt!)}',
                            if (alert.locationSource == LocationSource.manual.code)
                              l.locationSourceManual,
                          ].join(' · '),
                          style: context.text.bodySmall,
                        ),
                        if (isLowAccuracy(alert.accuracyMeters))
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: InfoBanner(
                              tone: BannerTone.warning,
                              text: l.locationLowAccuracy,
                            ),
                          ),
                        if (mine != null && !alert.isOwn)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              l.locationDistance(
                                formatDistance(
                                  distanceMeters(
                                    mine.latitude,
                                    mine.longitude,
                                    alert.latitude!,
                                    alert.longitude!,
                                  ),
                                ),
                                bearingDegrees(
                                  mine.latitude,
                                  mine.longitude,
                                  alert.latitude!,
                                  alert.longitude!,
                                ).round().toString(),
                              ),
                            ),
                          ),
                        const SizedBox(height: 8),
                        const CoordinateGridProvider().build(context, [
                          MapMarker(
                            latitude: alert.latitude!,
                            longitude: alert.longitude!,
                            label: 'SOS',
                            primary: true,
                          ),
                          if (mine != null)
                            MapMarker(
                              latitude: mine.latitude,
                              longitude: mine.longitude,
                              label: l.you,
                            ),
                        ]),
                        TextButton.icon(
                          onPressed: () async {
                            await Clipboard.setData(
                              ClipboardData(
                                text: plainCoordinates(alert.latitude!, alert.longitude!),
                              ),
                            );
                            if (context.mounted) context.showMessage(l.copied);
                          },
                          icon: const Icon(Icons.copy),
                          label: Text(l.locationCopy),
                        ),
                      ],
                    ),
            ),
          ),
          if (alert.isOwn && active && engine != null) ...[
            SectionHeader(l.sosOwnerActions),
            OutlinedButton(
              onPressed: () => _run(
                context,
                () => engine.updateSos(emergencyId, SosStatus.assistanceReported),
                l.sosUpdated,
              ),
              child: Text(l.sosMarkHelpArrived),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              key: const Key('sos-resolve'),
              onPressed: () => _run(
                context,
                () => engine.updateSos(emergencyId, SosStatus.resolvedBySender),
                l.sosUpdated,
              ),
              child: Text(l.sosMarkResolved),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              key: const Key('sos-cancel'),
              style: OutlinedButton.styleFrom(foregroundColor: context.colors.error),
              onPressed: () async {
                final ok = await confirmDialog(
                  context,
                  title: l.sosCancel,
                  body: l.sosCancelConfirm,
                  confirmLabel: l.sosCancel,
                  destructive: true,
                );
                if (ok && context.mounted) {
                  await _run(context, () => engine.cancelSos(emergencyId), l.sosUpdated);
                }
              },
              child: Text(l.sosCancel),
            ),
          ],
          if (!alert.isOwn && active && engine != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    key: const Key('sos-offer-help'),
                    onPressed: () => _run(
                      context,
                      () => engine.updateSos(emergencyId, SosStatus.assistanceOffered),
                      l.sosResponseSent,
                    ),
                    child: Text(l.sosRespondOffer, textAlign: TextAlign.center),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _run(
                      context,
                      () => engine.updateSos(emergencyId, SosStatus.assistanceReported),
                      l.sosResponseSent,
                    ),
                    child: Text(l.sosRespondReport, textAlign: TextAlign.center),
                  ),
                ),
              ],
            ),
          ],
          SectionHeader('${l.sosResponses} (${responses.length})'),
          InfoBanner(text: l.sosResponsesNote),
          const SizedBox(height: 8),
          if (responses.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              child: Text(l.sosNoResponses),
            )
          else
            for (final r in responses)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.record_voice_over_outlined),
                title: Text(
                  '${directory.nameOf(r.responderId) ?? shortId(r.responderId)} '
                  '${r.status == SosStatus.assistanceReported.code ? l.sosResponseReported : l.sosResponseOffered}',
                ),
                subtitle: Text(
                  [formatAgo(l, r.at, now), if (r.note.isNotEmpty) r.note].join(' · '),
                ),
                trailing: TrustBadge(verified: directory.isVerified(r.responderId)),
              ),
        ],
      ),
    );
  }
}
