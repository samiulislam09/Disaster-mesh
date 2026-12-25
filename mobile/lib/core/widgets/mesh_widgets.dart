import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../database/app_database.dart';
import '../../features/emergency/labels.dart';
import '../../localization/generated/app_localizations.dart';
import '../../mesh/protocol/constants.dart';
import '../../mesh/routing/mesh_state.dart';
import '../services/mesh_controller.dart';
import '../services/providers.dart';
import '../services/queries.dart';
import '../utils/formatters.dart';
import 'common.dart';

String meshFailureText(AppLocalizations l, MeshFailure failure) => switch (failure) {
  MeshFailure.unknownRecipientKey => l.chatKeyUnknown,
  MeshFailure.rateLimited => l.chatRateLimited,
  MeshFailure.tooLong => l.chatTooLong,
  MeshFailure.blocked => l.chatBlocked,
  MeshFailure.notReady => l.problemNoIdentity,
  _ => l.errorGeneric,
};

String startProblemText(AppLocalizations l, MeshStartProblem problem) => switch (problem) {
  MeshStartProblem.noIdentity => l.problemNoIdentity,
  MeshStartProblem.playServicesMissing => l.problemPlayServices,
  MeshStartProblem.permissionsMissing => l.problemPermissions,
  MeshStartProblem.serviceRefused => l.problemServiceRefused,
};

/// Warnings about radios and permissions that keep the mesh from working.
/// Shows nothing when everything needed is available.
class MeshProblems extends ConsumerWidget {
  const MeshProblems({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final mesh = ref.watch(meshControllerProvider);
    final radio = mesh.radio;
    final items = <Widget>[];
    void add(Widget w) => items
      ..add(w)
      ..add(const SizedBox(height: 8));

    final problem = mesh.problem;
    if (problem != null) {
      add(
        InfoBanner(
          tone: BannerTone.warning,
          text: startProblemText(l, problem),
          action: problem == MeshStartProblem.permissionsMissing
              ? TextButton(
                  onPressed: () => context.push(Routes.permissions),
                  child: Text(l.fixPermissions),
                )
              : null,
        ),
      );
    }
    if (mesh.enabled && radio != null) {
      if (radio.missingPermissions.isNotEmpty) {
        add(
          InfoBanner(
            tone: BannerTone.warning,
            text: l.problemPermissions,
            action: TextButton(
              onPressed: () => context.push(Routes.permissions),
              child: Text(l.fixPermissions),
            ),
          ),
        );
      }
      if (!radio.bluetoothEnabled) {
        add(InfoBanner(tone: BannerTone.warning, text: l.problemBluetoothOff));
      }
      if (!radio.wifiEnabled) add(InfoBanner(text: l.problemWifiOff));
    }
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(children: items);
  }
}

class EmergencyTile extends ConsumerWidget {
  const EmergencyTile({super.key, required this.alert});

  final EmergencyAlert alert;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final active = isActiveEmergency(alert);
    final directory = ref.watch(directoryProvider);
    final now = ref.watch(clockProvider)();
    final color = active ? context.colors.error : context.colors.onSurfaceVariant;
    final name = alert.isOwn
        ? l.you
        : (directory.nameOf(alert.senderId) ??
              (alert.senderName.isEmpty ? shortId(alert.senderId) : alert.senderName));
    return Card(
      child: ListTile(
        onTap: () => context.push(Routes.emergencyDetail(alert.id)),
        leading: Icon(sosCategoryIcon(alert.category), color: color),
        title: Text(sosCategoryLabel(l, alert.category)),
        subtitle: Text(
          [
            name,
            formatAgo(l, alert.createdAt, now),
            if (!active || alert.status != SosStatus.active.code) sosStatusLabel(l, alert.status),
          ].join(' · '),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: alert.isOwn ? null : TrustBadge(verified: directory.isVerified(alert.senderId)),
      ),
    );
  }
}
