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
import 'labels.dart';

/// Broadcast an optional safety status and read the ones received.
class SafetyStatusScreen extends ConsumerStatefulWidget {
  const SafetyStatusScreen({super.key});

  @override
  ConsumerState<SafetyStatusScreen> createState() => _SafetyStatusScreenState();
}

class _SafetyStatusScreenState extends ConsumerState<SafetyStatusScreen> {
  SafetyState _status = SafetyState.safe;
  final _note = TextEditingController();
  late int _hours = ref.read(settingsProvider).safetyTtlHours;
  bool _includeLocation = false;
  bool _sending = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final l = context.l10n;
    final engine = ref.read(meshControllerProvider.notifier).engine;
    if (engine == null) return;
    setState(() => _sending = true);
    try {
      await engine.sendSafetyStatus(
        status: _status,
        note: _note.text,
        ttl: Duration(hours: _hours),
        // Location is attached only when the user switched it on.
        location: _includeLocation ? ref.read(locationControllerProvider).point : null,
      );
      if (mounted) context.showMessage(l.safetySent);
    } on MeshException catch (e) {
      if (mounted) context.showMessage(meshFailureText(l, e.reason));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final statuses = ref.watch(safetyStatusesProvider).value ?? const <SafetyStatusRow>[];
    final own = statuses.where((s) => s.isOwn).firstOrNull;
    final others = statuses.where((s) => !s.isOwn).toList();
    final directory = ref.watch(directoryProvider);
    final location = ref.watch(locationControllerProvider);
    final now = ref.watch(clockProvider)();

    return Scaffold(
      appBar: AppBar(title: Text(l.safetyTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (own != null) ...[
            Card(
              child: ListTile(
                leading: Icon(safetyIcon(own.status), color: context.colors.primary),
                title: Text(safetyLabel(l, own.status)),
                subtitle: Text(
                  '${l.safetyMine} · ${l.sosExpiresAt} ${formatDateTime(own.expiresAt)}',
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          Text(l.safetyChoose, style: context.text.titleMedium),
          const SizedBox(height: 8),
          RadioGroup<SafetyState>(
            groupValue: _status,
            onChanged: (v) => setState(() => _status = v ?? _status),
            child: Card(
              child: Column(
                children: [
                  for (final s in SafetyState.values)
                    RadioListTile<SafetyState>(
                      key: Key('safety-${s.name}'),
                      value: s,
                      title: Text(safetyLabel(l, s.code)),
                      secondary: Icon(safetyIcon(s.code)),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _note,
            maxLength: 120,
            decoration: InputDecoration(labelText: l.safetyNote),
          ),
          Card(
            child: Column(
              children: [
                ListTile(
                  title: Text(l.safetyExpiry),
                  trailing: DropdownButton<int>(
                    value: _hours,
                    underline: const SizedBox.shrink(),
                    items: [
                      for (final h in {1, 3, 6, 12, 24, 48, 72, _hours}.toList()..sort())
                        DropdownMenuItem(value: h, child: Text(l.safetyHours(h))),
                    ],
                    onChanged: (v) => setState(() => _hours = v ?? _hours),
                  ),
                ),
                SwitchListTile(
                  key: const Key('safety-include-location'),
                  title: Text(l.safetyIncludeLocation),
                  subtitle: !_includeLocation
                      ? null
                      : Text(
                          location.busy
                              ? l.sosLocationPending
                              : location.point == null
                              ? l.sosLocationNone
                              : formatCoordinates(
                                  location.point!.latitude,
                                  location.point!.longitude,
                                ),
                        ),
                  value: _includeLocation,
                  onChanged: (v) async {
                    setState(() => _includeLocation = v);
                    if (v && location.point == null) {
                      await ref.read(locationControllerProvider.notifier).capture();
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          InfoBanner(tone: BannerTone.warning, text: l.safetyPublicNotice),
          const SizedBox(height: 12),
          FilledButton(
            key: const Key('safety-send'),
            onPressed: _sending ? null : _send,
            child: Text(l.safetyBroadcast),
          ),
          SectionHeader('${l.safetyFeed} (${others.length})'),
          if (others.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              child: Text(l.safetyFeedEmpty),
            )
          else
            for (final s in others)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  child: ListTile(
                    leading: Icon(safetyIcon(s.status)),
                    title: Text(
                      '${directory.nameOf(s.senderId) ?? (s.senderName.isEmpty ? shortId(s.senderId) : s.senderName)}'
                      ' — ${safetyLabel(l, s.status)}',
                    ),
                    subtitle: Text(
                      [
                        formatAgo(l, s.createdAt, now),
                        if (s.note.isNotEmpty) s.note,
                        if (s.latitude != null && s.longitude != null)
                          formatCoordinates(s.latitude!, s.longitude!),
                      ].join('\n'),
                    ),
                    isThreeLine: s.note.isNotEmpty || s.latitude != null,
                    trailing: TrustBadge(verified: directory.isVerified(s.senderId)),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
