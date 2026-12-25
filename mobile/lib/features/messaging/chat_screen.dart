import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../core/services/contact_actions.dart';
import '../../core/services/providers.dart';
import '../../core/services/queries.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/mesh_widgets.dart';
import '../../database/app_database.dart';
import '../../localization/generated/app_localizations.dart';
import '../../mesh/models/delivery_state.dart';
import 'messaging_actions.dart';

String deliveryStateLabel(AppLocalizations l, DeliveryState state, {required bool public}) =>
    switch (state) {
      DeliveryState.created => l.stateCreated,
      DeliveryState.queued => l.stateQueued,
      DeliveryState.forwarded => public ? l.stateBroadcastSent : l.stateForwarded,
      DeliveryState.delivered => l.stateDelivered,
      DeliveryState.read => l.stateRead,
      DeliveryState.expired => l.stateExpired,
      DeliveryState.failed => l.stateFailed,
    };

IconData deliveryStateIcon(DeliveryState state) => switch (state) {
  DeliveryState.created || DeliveryState.queued => Icons.schedule,
  DeliveryState.forwarded => Icons.north_east,
  DeliveryState.delivered => Icons.done,
  DeliveryState.read => Icons.done_all,
  DeliveryState.expired => Icons.timer_off_outlined,
  DeliveryState.failed => Icons.error_outline,
};

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key, required this.conversationId});

  final String conversationId;

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _input = TextEditingController();
  bool _sending = false;
  int _seen = -1;

  bool get _public => widget.conversationId == publicConversationId;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _markRead(int count) {
    if (count == _seen) return;
    _seen = count;
    final engine = ref.read(meshControllerProvider.notifier).engine;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      engine?.markConversationRead(widget.conversationId);
    });
  }

  Future<void> _send() async {
    final text = _input.text;
    if (text.trim().isEmpty || _sending) return;
    setState(() => _sending = true);
    final failure = await ref.read(messagingActionsProvider).sendText(widget.conversationId, text);
    if (!mounted) return;
    setState(() => _sending = false);
    if (failure == null) {
      _input.clear();
    } else {
      context.showMessage(meshFailureText(context.l10n, failure));
    }
  }

  Future<void> _messageMenu(ChatMessage m) async {
    final l = context.l10n;
    final state = DeliveryState.values[m.state];
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.copy),
              title: Text(l.actionCopy),
              onTap: () => Navigator.pop(context, 'copy'),
            ),
            if (m.outgoing && state != DeliveryState.delivered && state != DeliveryState.read)
              ListTile(
                leading: const Icon(Icons.refresh),
                title: Text(l.actionRetry),
                onTap: () => Navigator.pop(context, 'retry'),
              ),
            ListTile(
              leading: const Icon(Icons.delete_outline),
              title: Text(l.actionDelete),
              onTap: () => Navigator.pop(context, 'delete'),
            ),
          ],
        ),
      ),
    );
    if (!mounted || action == null) return;
    switch (action) {
      case 'copy':
        final text = m.kind == ChatKind.location && m.latitude != null
            ? plainCoordinates(m.latitude!, m.longitude!)
            : m.body;
        await Clipboard.setData(ClipboardData(text: text));
        if (mounted) context.showMessage(l.copied);
      case 'retry':
        final failure = await ref.read(messagingActionsProvider).retry(m);
        if (failure != null && mounted) context.showMessage(meshFailureText(l, failure));
      case 'delete':
        await ref.read(contactActionsProvider).deleteMessage(m.id);
    }
  }

  Future<void> _conversationMenu(String action) async {
    final l = context.l10n;
    final actions = ref.read(contactActionsProvider);
    final directory = ref.read(directoryProvider);
    final id = widget.conversationId;
    switch (action) {
      case 'details':
        await context.push(Routes.contact(id));
      case 'mute':
        await actions.setMuted(id, !directory.isMuted(id));
      case 'block':
        await actions.setBlocked(id, !directory.isBlocked(id));
      case 'delete':
        final ok = await confirmDialog(
          context,
          title: l.chatDeleteConversation,
          body: l.chatDeleteConfirm,
          confirmLabel: l.actionDelete,
          destructive: true,
        );
        if (!ok) return;
        await actions.deleteConversation(id);
        if (mounted) context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final id = widget.conversationId;
    final messages = ref.watch(chatMessagesProvider(id)).value ?? const <ChatMessage>[];
    final directory = ref.watch(directoryProvider);
    final blocked = !_public && directory.isBlocked(id);
    final name = _public ? l.publicChannel : (directory.nameOf(id) ?? shortId(id));
    _markRead(messages.length);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Flexible(child: Text(name, overflow: TextOverflow.ellipsis)),
            if (!_public) ...[
              const SizedBox(width: 8),
              TrustBadge(verified: directory.isVerified(id)),
            ],
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            onSelected: _conversationMenu,
            itemBuilder: (context) => [
              if (!_public) ...[
                PopupMenuItem(value: 'details', child: Text(l.contactsTitle)),
                PopupMenuItem(
                  value: 'mute',
                  child: Text(directory.isMuted(id) ? l.contactsUnmute : l.contactsMute),
                ),
                PopupMenuItem(
                  value: 'block',
                  child: Text(directory.isBlocked(id) ? l.contactsUnblock : l.contactsBlock),
                ),
              ],
              PopupMenuItem(value: 'delete', child: Text(l.chatDeleteConversation)),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
            child: InfoBanner(
              key: Key(_public ? 'public-warning' : 'private-notice'),
              tone: _public ? BannerTone.warning : BannerTone.info,
              text: _public ? l.publicWarning : l.privateNotice,
            ),
          ),
          Expanded(
            child: messages.isEmpty
                ? EmptyState(icon: Icons.chat_bubble_outline, title: l.chatEmpty)
                : ListView.builder(
                    reverse: true,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    itemCount: messages.length,
                    itemBuilder: (context, i) => _Bubble(
                      message: messages[i],
                      public: _public,
                      senderLabel: _public && !messages[i].outgoing
                          ? (directory.nameOf(messages[i].senderId) ??
                                (messages[i].senderName.isEmpty
                                    ? shortId(messages[i].senderId)
                                    : messages[i].senderName))
                          : null,
                      senderVerified: directory.isVerified(messages[i].senderId),
                      onLongPress: () => _messageMenu(messages[i]),
                    ),
                  ),
          ),
          if (blocked)
            Padding(
              padding: const EdgeInsets.all(12),
              child: InfoBanner(tone: BannerTone.warning, text: l.chatBlocked),
            )
          else
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    IconButton(
                      tooltip: l.chatShareLocation,
                      icon: const Icon(Icons.my_location),
                      onPressed: () =>
                          context.push('${Routes.location}?to=${Uri.encodeComponent(id)}'),
                    ),
                    Expanded(
                      child: TextField(
                        key: const Key('chat-input'),
                        controller: _input,
                        minLines: 1,
                        maxLines: 5,
                        maxLength: _public ? 300 : 600,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: InputDecoration(hintText: l.chatHint, counterText: ''),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      key: const Key('chat-send'),
                      tooltip: l.actionSend,
                      onPressed: _sending ? null : _send,
                      icon: const Icon(Icons.send),
                      iconSize: 24,
                      constraints: const BoxConstraints(minWidth: 52, minHeight: 52),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.message,
    required this.public,
    required this.senderLabel,
    required this.senderVerified,
    required this.onLongPress,
  });

  final ChatMessage message;
  final bool public;
  final String? senderLabel;
  final bool senderVerified;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final m = message;
    final state = DeliveryState.values[m.state];
    final mine = m.outgoing;
    final problem = state == DeliveryState.failed || state == DeliveryState.expired;
    final secondary = context.text.labelSmall?.copyWith(color: context.colors.onSurfaceVariant);
    final hasLocation = m.kind == ChatKind.location && m.latitude != null && m.longitude != null;

    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.82),
        child: GestureDetector(
          onLongPress: onLongPress,
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 4),
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            decoration: BoxDecoration(
              color: mine
                  ? context.colors.primary.withValues(alpha: 0.16)
                  : context.colors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(14),
              border: problem ? Border.all(color: AppColors.warning) : null,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (senderLabel != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            senderLabel!,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.labelMedium?.copyWith(
                              color: context.colors.primary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        TrustBadge(verified: senderVerified),
                      ],
                    ),
                  ),
                if (hasLocation) ...[
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.location_on_outlined, size: 18),
                      const SizedBox(width: 4),
                      Text(l.chatLocationMessage, style: context.text.labelLarge),
                    ],
                  ),
                  SelectableText(
                    formatCoordinates(m.latitude!, m.longitude!),
                    style: context.text.bodyLarge?.copyWith(fontFamily: 'monospace'),
                  ),
                  Text(
                    [
                      m.accuracyMeters == null
                          ? l.locationAccuracyUnknown
                          : l.locationAccuracyValue(m.accuracyMeters!.round().toString()),
                      if (m.locationCapturedAt != null)
                        '${l.locationCaptured} ${formatDateTime(m.locationCapturedAt!)}',
                    ].join(' · '),
                    style: secondary,
                  ),
                ],
                if (m.body.isNotEmpty) Text(m.body, style: context.text.bodyLarge),
                const SizedBox(height: 4),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(formatClock(m.createdAt), style: secondary),
                    if (!mine && m.hopCount != null) ...[
                      Text(' · ', style: secondary),
                      Text(l.chatHops(m.hopCount!), style: secondary),
                    ],
                    if (mine) ...[
                      const SizedBox(width: 6),
                      Icon(
                        deliveryStateIcon(state),
                        size: 14,
                        color: problem ? AppColors.warning : context.colors.onSurfaceVariant,
                      ),
                      const SizedBox(width: 3),
                      Flexible(
                        child: Text(
                          deliveryStateLabel(l, state, public: public),
                          key: Key('state-${m.id}'),
                          style: secondary,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
