import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../core/services/providers.dart';
import '../../core/services/queries.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common.dart';
import '../../mesh/models/delivery_state.dart';

/// Pick who to write to: everyone nearby, a contact, or an identity that was
/// seen on the mesh and whose encryption key is therefore known.
class NewMessageScreen extends ConsumerWidget {
  const NewMessageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final directory = ref.watch(directoryProvider);
    final me = ref.watch(identityProvider)?.deviceId;
    final contacts = directory.contacts.values.where((c) => !c.blocked).toList()
      ..sort((a, b) => a.displayName.compareTo(b.displayName));
    final others = directory.peers.values
        .where(
          (p) =>
              p.xPublic != null && p.deviceId != me && !directory.contacts.containsKey(p.deviceId),
        )
        .toList();

    return Scaffold(
      appBar: AppBar(title: Text(l.messagesNew)),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.campaign_outlined),
            title: Text(l.publicChannel),
            subtitle: Text(l.publicChannelSubtitle),
            onTap: () => context.pushReplacement(Routes.chat(publicConversationId)),
          ),
          ListTile(
            leading: const Icon(Icons.qr_code_scanner),
            title: Text(l.contactsScan),
            onTap: () => context.push(Routes.scan),
          ),
          const Divider(),
          if (contacts.isEmpty && others.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 24),
              child: EmptyState(
                icon: Icons.person_add_alt_outlined,
                title: l.contactsEmpty,
                hint: l.contactsEmptyHint,
              ),
            ),
          if (contacts.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: SectionHeader(l.contactsTitle),
            ),
          for (final c in contacts)
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: Text(c.displayName),
              subtitle: Text(shortId(c.deviceId)),
              trailing: TrustBadge(verified: c.verified),
              onTap: () => context.pushReplacement(Routes.chat(c.deviceId)),
            ),
          if (others.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: SectionHeader(l.networkPeersTitle),
            ),
          for (final p in others)
            ListTile(
              leading: Icon(p.connected ? Icons.wifi_tethering : Icons.person_outline),
              title: Text(p.displayName.isEmpty ? shortId(p.deviceId) : p.displayName),
              subtitle: Text(shortId(p.deviceId)),
              trailing: const TrustBadge(verified: false),
              onTap: () => context.pushReplacement(Routes.chat(p.deviceId)),
            ),
        ],
      ),
    );
  }
}
