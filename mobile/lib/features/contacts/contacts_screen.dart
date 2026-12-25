import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../core/services/queries.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common.dart';
import '../../database/app_database.dart';

class ContactsScreen extends ConsumerWidget {
  const ContactsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final contacts = ref.watch(contactsProvider).value ?? const <Contact>[];
    return Scaffold(
      appBar: AppBar(title: Text(l.contactsTitle)),
      body: ListView(
        children: [
          ListTile(
            key: const Key('contacts-my-code'),
            leading: const Icon(Icons.qr_code_2),
            title: Text(l.contactsMyCode),
            onTap: () => context.push(Routes.myCode),
          ),
          ListTile(
            key: const Key('contacts-scan'),
            leading: const Icon(Icons.qr_code_scanner),
            title: Text(l.contactsScan),
            onTap: () => context.push(Routes.scan),
          ),
          const Divider(),
          if (contacts.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 24),
              child: EmptyState(
                icon: Icons.person_add_alt_outlined,
                title: l.contactsEmpty,
                hint: l.contactsEmptyHint,
              ),
            ),
          for (final c in contacts)
            ListTile(
              leading: Icon(c.blocked ? Icons.block : Icons.person_outline),
              title: Text(c.displayName),
              subtitle: Text(
                [
                  shortId(c.deviceId),
                  if (c.blocked) l.contactsBlockedLabel,
                  if (c.muted) l.contactsMutedLabel,
                ].join(' · '),
              ),
              trailing: TrustBadge(verified: c.verified),
              onTap: () => context.push(Routes.contact(c.deviceId)),
            ),
        ],
      ),
    );
  }
}
