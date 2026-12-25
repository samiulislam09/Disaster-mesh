import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../core/services/providers.dart';
import '../../core/services/queries.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common.dart';
import '../../database/app_database.dart';
import '../../mesh/models/delivery_state.dart';

class ConversationsScreen extends ConsumerStatefulWidget {
  const ConversationsScreen({super.key});

  @override
  ConsumerState<ConversationsScreen> createState() => _ConversationsScreenState();
}

class _ConversationsScreenState extends ConsumerState<ConversationsScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final conversations = ref.watch(conversationsProvider).value ?? const <Conversation>[];
    final directory = ref.watch(directoryProvider);
    final now = ref.watch(clockProvider)();

    String title(Conversation c) =>
        c.isPublic ? l.publicChannel : (directory.nameOf(c.id) ?? shortId(c.id));

    final private = conversations.where((c) => !c.isPublic).toList();
    final public = conversations.where((c) => c.isPublic).firstOrNull;
    final q = _query.trim().toLowerCase();
    final filtered = q.isEmpty
        ? private
        : private
              .where(
                (c) =>
                    title(c).toLowerCase().contains(q) || c.lastPreview.toLowerCase().contains(q),
              )
              .toList();
    final showPublic =
        q.isEmpty ||
        l.publicChannel.toLowerCase().contains(q) ||
        (public?.lastPreview.toLowerCase().contains(q) ?? false);

    return Scaffold(
      appBar: AppBar(
        title: Text(l.messagesTitle),
        actions: [
          IconButton(
            tooltip: l.contactsTitle,
            icon: const Icon(Icons.contacts_outlined),
            onPressed: () => context.push(Routes.contacts),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('new-message'),
        onPressed: () => context.push(Routes.newMessage),
        icon: const Icon(Icons.edit_outlined),
        label: Text(l.messagesNew),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              key: const Key('conversation-search'),
              decoration: InputDecoration(
                hintText: l.messagesSearch,
                prefixIcon: const Icon(Icons.search),
                isDense: true,
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 96),
              children: [
                if (showPublic)
                  ListTile(
                    key: const Key('public-channel'),
                    leading: CircleAvatar(
                      backgroundColor: context.colors.surfaceContainerHighest,
                      child: const Icon(Icons.campaign_outlined),
                    ),
                    title: Text(l.publicChannel),
                    subtitle: Text(
                      public == null || public.lastPreview.isEmpty
                          ? l.publicChannelSubtitle
                          : public.lastPreview,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: _Trailing(conversation: public, now: now),
                    onTap: () => context.push(Routes.chat(publicConversationId)),
                  ),
                const Divider(),
                if (private.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 24),
                    child: EmptyState(
                      icon: Icons.forum_outlined,
                      title: l.messagesEmpty,
                      hint: l.messagesEmptyHint,
                    ),
                  )
                else if (filtered.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(32),
                    child: Center(child: Text(l.messagesNoResults)),
                  )
                else
                  for (final c in filtered)
                    ListTile(
                      leading: CircleAvatar(
                        backgroundColor: context.colors.surfaceContainerHighest,
                        child: Text(title(c).characters.first.toUpperCase()),
                      ),
                      title: Row(
                        children: [
                          Flexible(child: Text(title(c), overflow: TextOverflow.ellipsis)),
                          const SizedBox(width: 8),
                          TrustBadge(verified: directory.isVerified(c.id)),
                        ],
                      ),
                      subtitle: Text(c.lastPreview, maxLines: 1, overflow: TextOverflow.ellipsis),
                      trailing: _Trailing(conversation: c, now: now),
                      onTap: () => context.push(Routes.chat(c.id)),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Trailing extends StatelessWidget {
  const _Trailing({required this.conversation, required this.now});

  final Conversation? conversation;
  final int now;

  @override
  Widget build(BuildContext context) {
    final c = conversation;
    if (c == null) return const SizedBox.shrink();
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          formatAgo(context.l10n, c.lastMessageAt, now),
          style: context.text.labelSmall?.copyWith(color: context.colors.onSurfaceVariant),
        ),
        if (c.unreadCount > 0) ...[
          const SizedBox(height: 4),
          Badge(label: Text('${c.unreadCount}'), backgroundColor: context.colors.primary),
        ],
      ],
    );
  }
}
