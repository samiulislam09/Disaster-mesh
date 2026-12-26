import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/services/providers.dart';
import '../../core/widgets/common.dart';
import '../../security/identity.dart';

/// The user's shareable contact code: signed identity card as a QR code,
/// plus the fingerprint for comparison by eye.
class MyCodeScreen extends ConsumerWidget {
  const MyCodeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final profile = ref.watch(identityProvider);
    if (profile == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l.contactsMyCode)),
        body: EmptyState(icon: Icons.person_off_outlined, title: l.problemNoIdentity),
      );
    }
    final code = profile.card.toQr();
    return Scaffold(
      appBar: AppBar(title: Text(l.contactsMyCode)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(profile.displayName, style: context.text.headlineSmall, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          Center(
            child: Container(
              // QR codes need a light quiet zone regardless of theme.
              color: Colors.white,
              padding: const EdgeInsets.all(12),
              child: QrImageView(
                key: const Key('my-qr'),
                data: code,
                semanticsLabel: l.contactsMyCode,
                size: 260,
                errorCorrectionLevel: QrErrorCorrectLevel.M,
              ),
            ),
          ),
          const SizedBox(height: 16),
          InfoBanner(text: l.contactsMyCodeHint),
          const SizedBox(height: 16),
          Text(l.identityFingerprint, style: context.text.titleSmall),
          const SizedBox(height: 4),
          SelectableText(
            formatFingerprint(profile.identity.fingerprint),
            key: const Key('my-fingerprint'),
            style: context.text.bodyLarge?.copyWith(fontFamily: 'monospace'),
          ),
          const SizedBox(height: 12),
          KeyValueRow(l.identityDeviceId, profile.deviceId, mono: true),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: code));
              if (context.mounted) context.showMessage(l.copied);
            },
            icon: const Icon(Icons.copy),
            label: Text(l.actionCopy),
          ),
        ],
      ),
    );
  }
}
