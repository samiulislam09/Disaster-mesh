import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/services/providers.dart';
import '../../core/services/queries.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/mesh_widgets.dart';
import '../../mesh/protocol/constants.dart';
import '../../mesh/protocol/payloads.dart';
import '../../mesh/routing/mesh_state.dart';
import 'location_controller.dart';
import 'offline_map.dart';

/// Shows a position captured from GPS or typed in, and lets the user share
/// it once: publicly or with one contact.
class LocationScreen extends ConsumerStatefulWidget {
  const LocationScreen({super.key, this.recipientId});

  /// When set, sharing is preselected for this conversation.
  final String? recipientId;

  @override
  ConsumerState<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends ConsumerState<LocationScreen> {
  final _lat = TextEditingController();
  final _lon = TextEditingController();
  final _note = TextEditingController();
  bool _manual = false;
  bool _sharing = false;

  @override
  void dispose() {
    _lat.dispose();
    _lon.dispose();
    _note.dispose();
    super.dispose();
  }

  void _applyManual() {
    final lat = double.tryParse(_lat.text.trim().replaceAll(',', '.'));
    final lon = double.tryParse(_lon.text.trim().replaceAll(',', '.'));
    final ok =
        lat != null &&
        lon != null &&
        ref.read(locationControllerProvider.notifier).setManual(lat, lon);
    if (!ok) {
      context.showMessage(context.l10n.locationManualInvalid);
    } else {
      FocusScope.of(context).unfocus();
    }
  }

  Future<void> _share(GeoPoint point, String? recipientId) async {
    final l = context.l10n;
    final engine = ref.read(meshControllerProvider.notifier).engine;
    if (engine == null) return;
    setState(() => _sharing = true);
    try {
      await engine.sendLocation(recipientIdHex: recipientId, location: point, note: _note.text);
      if (!mounted) return;
      context.showMessage(l.locationShared);
      if (widget.recipientId != null) context.pop();
    } on MeshException catch (e) {
      if (mounted) context.showMessage(meshFailureText(l, e.reason));
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  Future<void> _pickContact(GeoPoint point) async {
    final l = context.l10n;
    final contacts = ref.read(directoryProvider).contacts.values.where((c) => !c.blocked).toList();
    final chosen = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: contacts.isEmpty
            ? Padding(padding: const EdgeInsets.all(24), child: Text(l.contactsEmpty))
            : ListView(
                shrinkWrap: true,
                children: [
                  for (final c in contacts)
                    ListTile(
                      leading: const Icon(Icons.person_outline),
                      title: Text(c.displayName),
                      trailing: TrustBadge(verified: c.verified),
                      onTap: () => Navigator.pop(context, c.deviceId),
                    ),
                ],
              ),
      ),
    );
    if (chosen != null) await _share(point, chosen);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final state = ref.watch(locationControllerProvider);
    final point = state.point;
    final now = ref.watch(clockProvider)();
    final target = widget.recipientId;
    final privateTarget = target != null && target != 'public' ? target : null;
    const map = CoordinateGridProvider();

    return Scaffold(
      appBar: AppBar(title: Text(l.locationTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          InfoBanner(text: l.locationNotContinuous),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: point == null
                  ? Text(
                      l.locationNone,
                      key: const Key('location-none'),
                      style: context.text.bodyLarge,
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SelectableText(
                          formatCoordinates(point.latitude, point.longitude),
                          key: const Key('location-coordinates'),
                          style: context.text.titleLarge?.copyWith(fontFamily: 'monospace'),
                        ),
                        const SizedBox(height: 8),
                        KeyValueRow(l.locationLatitude, point.latitude.toStringAsFixed(6)),
                        KeyValueRow(l.locationLongitude, point.longitude.toStringAsFixed(6)),
                        KeyValueRow(
                          l.locationAccuracy,
                          point.accuracyMeters == null
                              ? l.locationAccuracyUnknown
                              : l.locationAccuracyValue(point.accuracyMeters!.round().toString()),
                        ),
                        KeyValueRow(
                          l.locationCaptured,
                          '${formatDateTime(point.capturedAt)} · '
                          '${point.source == LocationSource.gnss ? l.locationSourceGnss : l.locationSourceManual}',
                        ),
                        if (isStale(point.capturedAt, now))
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: InfoBanner(
                              tone: BannerTone.warning,
                              text: l.locationStale(formatDuration(l, now - point.capturedAt)),
                            ),
                          ),
                        if (isLowAccuracy(point.accuracyMeters))
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: InfoBanner(
                              tone: BannerTone.warning,
                              text: l.locationLowAccuracy,
                            ),
                          ),
                        const SizedBox(height: 12),
                        map.build(context, [
                          MapMarker(
                            latitude: point.latitude,
                            longitude: point.longitude,
                            label: l.you,
                            primary: true,
                          ),
                        ]),
                        const SizedBox(height: 4),
                        Text(
                          l.locationNoMap,
                          style: context.text.bodySmall?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: () async {
                            await Clipboard.setData(
                              ClipboardData(
                                text: plainCoordinates(point.latitude, point.longitude),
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
          const SizedBox(height: 12),
          if (state.failure != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: InfoBanner(
                key: const Key('location-failure'),
                tone: BannerTone.warning,
                text: locationFailureText(l, state.failure!),
              ),
            ),
          FilledButton.icon(
            key: const Key('location-get'),
            onPressed: state.busy
                ? null
                : () => ref.read(locationControllerProvider.notifier).capture(),
            icon: state.busy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.gps_fixed),
            label: Text(state.busy ? l.locationGetting : l.locationGet),
          ),
          if (state.busy)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(l.locationGettingHint, style: context.text.bodySmall),
            ),
          const SizedBox(height: 8),
          TextButton.icon(
            key: const Key('location-manual-toggle'),
            onPressed: () => setState(() => _manual = !_manual),
            icon: const Icon(Icons.edit_location_alt_outlined),
            label: Text(l.locationManual),
          ),
          if (_manual) ...[
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('location-lat'),
                    controller: _lat,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                      signed: true,
                    ),
                    decoration: InputDecoration(labelText: l.locationLatitude),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    key: const Key('location-lon'),
                    controller: _lon,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                      signed: true,
                    ),
                    decoration: InputDecoration(labelText: l.locationLongitude),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              key: const Key('location-manual-apply'),
              onPressed: _applyManual,
              child: Text(l.locationUseManual),
            ),
          ],
          if (point != null) ...[
            const SizedBox(height: 16),
            TextField(
              controller: _note,
              maxLength: 120,
              decoration: InputDecoration(labelText: l.locationShareNote),
            ),
            if (privateTarget != null)
              FilledButton.icon(
                onPressed: _sharing ? null : () => _share(point, privateTarget),
                icon: const Icon(Icons.lock_outline),
                label: Text(l.actionSend),
              )
            else ...[
              InfoBanner(tone: BannerTone.warning, text: l.publicWarning),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                key: const Key('location-share-public'),
                onPressed: _sharing ? null : () => _share(point, null),
                icon: const Icon(Icons.campaign_outlined),
                label: Text(l.locationSharePublic),
              ),
              const SizedBox(height: 8),
              if (target == null)
                OutlinedButton.icon(
                  onPressed: _sharing ? null : () => _pickContact(point),
                  icon: const Icon(Icons.lock_outline),
                  label: Text(l.locationShareContact),
                ),
            ],
          ],
        ],
      ),
    );
  }
}
