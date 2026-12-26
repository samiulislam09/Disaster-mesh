import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../core/services/providers.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common.dart';
import '../../mesh/protocol/constants.dart';
import '../../mesh/routing/mesh_state.dart';
import '../location/location_controller.dart';
import 'hold_button.dart';
import 'labels.dart';

/// Compose and send an SOS: choose a category, optionally add details and a
/// position, then press and hold (or confirm in a dialog).
class SosScreen extends ConsumerStatefulWidget {
  const SosScreen({super.key});

  @override
  ConsumerState<SosScreen> createState() => _SosScreenState();
}

class _SosScreenState extends ConsumerState<SosScreen> {
  SosCategory _category = SosCategory.medical;
  final _description = TextEditingController();
  int _people = 1;
  bool _includeLocation = false;
  bool _sending = false;

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  Future<void> _toggleLocation(bool value) async {
    setState(() => _includeLocation = value);
    if (value && ref.read(locationControllerProvider).point == null) {
      await ref.read(locationControllerProvider.notifier).capture();
    }
  }

  Future<void> _send() async {
    if (_sending) return;
    final l = context.l10n;
    final engine = ref.read(meshControllerProvider.notifier).engine;
    if (engine == null) return;
    setState(() => _sending = true);
    try {
      final id = await engine.sendSos(
        category: _category,
        description: _description.text,
        peopleCount: _people,
        location: _includeLocation ? ref.read(locationControllerProvider).point : null,
      );
      if (!mounted) return;
      final mesh = ref.read(meshControllerProvider);
      context
        ..showMessage(
          !mesh.enabled ? l.sosMeshOff : (mesh.connectedPeers == 0 ? l.sosSentNoPeers : l.sosSent),
        )
        ..pushReplacement(Routes.emergencyDetail(id));
    } on MeshException catch (e) {
      if (!mounted) return;
      context.showMessage(e.reason == MeshFailure.rateLimited ? l.sosRateLimited : l.errorGeneric);
      setState(() => _sending = false);
    }
  }

  Future<void> _confirmWithoutHolding() async {
    final l = context.l10n;
    final ok = await confirmDialog(
      context,
      title: l.sosConfirmTitle,
      body: '${sosCategoryLabel(l, _category.code)}\n\n${l.sosConfirmBody}',
      confirmLabel: l.sosTitle,
      destructive: true,
    );
    if (ok) await _send();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final mesh = ref.watch(meshControllerProvider);
    final location = ref.watch(locationControllerProvider);
    final now = ref.watch(clockProvider)();
    final point = location.point;

    return Scaffold(
      appBar: AppBar(title: Text(l.sosTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          InfoBanner(
            key: const Key('sos-disclaimer'),
            tone: BannerTone.critical,
            text: l.sosDisclaimer,
          ),
          if (!mesh.enabled) ...[
            const SizedBox(height: 8),
            InfoBanner(tone: BannerTone.warning, text: l.sosMeshOff),
          ],
          SectionHeader(l.sosCategory),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in SosCategory.values)
                ChoiceChip(
                  key: Key('sos-category-${c.name}'),
                  // The tick replaces the icon; drawn together they overlap.
                  avatar: _category == c ? null : Icon(sosCategoryIcon(c.code), size: 18),
                  label: Text(sosCategoryLabel(l, c.code)),
                  selected: _category == c,
                  onSelected: (_) => setState(() => _category = c),
                ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            key: const Key('sos-description'),
            controller: _description,
            maxLength: 200,
            minLines: 2,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l.sosDescription,
              hintText: l.sosDescriptionHint,
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: [
                  Expanded(child: Text(l.sosPeople, style: context.text.bodyLarge)),
                  IconButton(
                    tooltip: '−',
                    onPressed: _people > 1 ? () => setState(() => _people--) : null,
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  Text('$_people', style: context.text.titleLarge),
                  IconButton(
                    tooltip: '+',
                    onPressed: _people < 999 ? () => setState(() => _people++) : null,
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  key: const Key('sos-include-location'),
                  title: Text(l.sosIncludeLocation),
                  value: _includeLocation,
                  onChanged: _toggleLocation,
                ),
                if (_includeLocation)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: location.busy
                          ? Text(l.sosLocationPending)
                          : point == null
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(l.sosLocationNone, key: const Key('sos-no-location')),
                                if (location.failure != null)
                                  Text(
                                    locationFailureText(l, location.failure!),
                                    style: context.text.bodySmall,
                                  ),
                                TextButton(
                                  onPressed: () => context.push(Routes.location),
                                  child: Text(l.locationManual),
                                ),
                              ],
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  formatCoordinates(point.latitude, point.longitude),
                                  style: context.text.bodyLarge?.copyWith(fontFamily: 'monospace'),
                                ),
                                Text(
                                  [
                                    point.accuracyMeters == null
                                        ? l.locationAccuracyUnknown
                                        : l.locationAccuracyValue(
                                            point.accuracyMeters!.round().toString(),
                                          ),
                                    if (isStale(point.capturedAt, now))
                                      l.locationStale(formatDuration(l, now - point.capturedAt)),
                                    if (isLowAccuracy(point.accuracyMeters)) l.locationLowAccuracy,
                                  ].join(' · '),
                                  style: context.text.bodySmall,
                                ),
                              ],
                            ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          HoldToConfirmButton(
            key: const Key('sos-hold'),
            label: l.sosHoldToSend,
            hint: l.sosHoldHint,
            enabled: !_sending,
            onConfirmed: _send,
          ),
          const SizedBox(height: 8),
          TextButton(
            key: const Key('sos-confirm-accessible'),
            onPressed: _sending ? null : _confirmWithoutHolding,
            child: Text(l.sosAccessibleConfirm),
          ),
        ],
      ),
    );
  }
}
