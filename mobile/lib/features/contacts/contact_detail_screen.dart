import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../core/services/contact_actions.dart';
import '../../core/services/providers.dart';
import '../../core/services/queries.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common.dart';
import '../../security/identity.dart';

/// One identity: what is known about it, how far it is trusted, and the
/// local controls (verify, mute, block, remove).
class ContactDetailScreen extends ConsumerWidget {
  const ContactDetailScreen({super.key, required this.deviceId});

  final String deviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final directory = ref.watch(directoryProvider);
    final contact = directory.contacts[deviceId];
    final peer = directory.peers[deviceId];
    final actions = ref.read(contactActionsProvider);
    final crypto = ref.read(cryptoProvider);
    final now = ref.watch(clockProvider)();
    final edPublic = contact?.edPublic ?? peer?.edPublic;
    final xPublic = contact?.xPublic ?? peer?.xPublic;
    final name = directory.nameOf(deviceId) ?? shortId(deviceId);
    final verified = contact?.verified ?? false;
    final blocked = contact?.blocked ?? false;
    final muted = contact?.muted ?? false;

    return Scaffold(
      appBar: AppBar(title: Text(name)),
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
                      Expanded(child: Text(name, style: context.text.titleLarge)),
                      TrustBadge(verified: verified),
                    ],
                  ),
                  if (!verified)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(l.unverifiedHelp, style: context.text.bodySmall),
                    ),
                  const SizedBox(height: 8),
                  KeyValueRow(l.identityDeviceId, deviceId, mono: true),
                  if (peer != null)
                    KeyValueRow(
                      l.navNetwork,
                      peer.connected
                          ? l.peerConnected
                          : [
                              l.peerSeen(formatAgo(l, peer.lastSeen, now)),
                              if (peer.hopDistance != null && peer.hopDistance! > 0)
                                l.networkHops(peer.hopDistance!),
                            ].join(' · '),
                    ),
                  if (edPublic != null && xPublic != null) ...[
                    const SizedBox(height: 8),
                    Text(l.identityFingerprint, style: context.text.labelMedium),
                    SelectableText(
                      formatFingerprint(fingerprintFor(crypto, edPublic, xPublic)),
                      key: const Key('contact-fingerprint'),
                      style: context.text.bodyMedium?.copyWith(fontFamily: 'monospace'),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (xPublic != null && !blocked)
            FilledButton.icon(
              onPressed: () => context.push(Routes.chat(deviceId)),
              icon: const Icon(Icons.lock_outline),
              label: Text(l.peerMessage),
            ),
          if (contact == null && xPublic != null) ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(
              key: const Key('contact-save'),
              onPressed: () => actions.saveFromPeer(deviceId),
              icon: const Icon(Icons.person_add_alt),
              label: Text(l.contactsSaveFromPeer),
            ),
          ],
          if (contact != null && !verified) ...[
            const SizedBox(height: 12),
            InfoBanner(text: l.contactsCompareFingerprint),
            const SizedBox(height: 8),
            OutlinedButton(
              key: const Key('contact-mark-verified'),
              onPressed: () async {
                final ok = await confirmDialog(
                  context,
                  title: l.verified,
                  body: l.contactsCompareFingerprint,
                  confirmLabel: l.contactsMarkVerified,
                );
                if (ok) await actions.markVerified(deviceId);
              },
              child: Text(l.contactsMarkVerified),
            ),
          ],
          const SizedBox(height: 12),
          if (edPublic != null) ...[
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    key: const Key('contact-mute'),
                    title: Text(l.contactsMute),
                    value: muted,
                    onChanged: (v) => actions.setMuted(deviceId, v),
                  ),
                  SwitchListTile(
                    key: const Key('contact-block'),
                    title: Text(l.contactsBlock),
                    subtitle: Text(l.contactsBlockHelp),
                    value: blocked,
                    onChanged: (v) => actions.setBlocked(deviceId, v),
                  ),
                ],
              ),
            ),
          ],
          if (contact != null) ...[
            const SizedBox(height: 12),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: context.colors.error),
              onPressed: () async {
                await actions.remove(deviceId);
                if (context.mounted) context.pop();
              },
              child: Text(l.contactsRemove),
            ),
          ],
        ],
      ),
    );
  }
}
