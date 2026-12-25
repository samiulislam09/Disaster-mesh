import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../app/router.dart';
import '../../core/services/contact_actions.dart';
import '../../core/services/providers.dart';
import '../../core/widgets/common.dart';
import '../../mesh/protocol/bytes.dart';
import '../../mesh/protocol/reject.dart';
import '../../security/identity.dart';

/// Reads a contact code with the camera, or from pasted text, checks the
/// card's signature and lets the user decide whether it counts as verified.
class ScanScreen extends ConsumerStatefulWidget {
  const ScanScreen({super.key, this.cameraEnabled = true});

  /// Tests switch the camera preview off.
  final bool cameraEnabled;

  @override
  ConsumerState<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends ConsumerState<ScanScreen> {
  final _paste = TextEditingController();
  IdentityCard? _card;
  String? _error;
  bool _inPerson = false;
  bool _handling = false;

  @override
  void dispose() {
    _paste.dispose();
    super.dispose();
  }

  Future<void> _handle(String text, {required bool scanned}) async {
    if (_handling || _card != null) return;
    _handling = true;
    final l = context.l10n;
    String? error;
    IdentityCard? card;
    try {
      final parsed = IdentityCard.fromQr(text);
      final crypto = ref.read(cryptoProvider);
      if (!await parsed.verify(crypto)) {
        error = l.contactsInvalidCode;
      } else if (hexEncode(parsed.deviceId(crypto)) == ref.read(identityProvider)?.deviceId) {
        error = l.contactsOwnCode;
      } else {
        card = parsed;
      }
    } on DmpReject {
      error = l.contactsInvalidCode;
    }
    if (!mounted) return;
    setState(() {
      _card = card;
      _error = error;
      // A camera scan is the in-person path; pasted text is not.
      _inPerson = false;
      _scanned = scanned;
    });
    _handling = false;
  }

  bool _scanned = false;

  Future<void> _save({required bool verified}) async {
    final l = context.l10n;
    final id = await ref.read(contactActionsProvider).saveCard(_card!, verified: verified);
    if (!mounted) return;
    context
      ..showMessage(l.contactsAdded)
      ..pushReplacement(Routes.contact(id));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final card = _card;
    return Scaffold(
      appBar: AppBar(title: Text(l.contactsScan)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: card != null ? _result(card) : _scanner(),
      ),
    );
  }

  List<Widget> _scanner() {
    final l = context.l10n;
    return [
      if (widget.cameraEnabled)
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: AspectRatio(
            aspectRatio: 1,
            child: MobileScanner(
              onDetect: (capture) {
                final value = capture.barcodes.firstOrNull?.rawValue;
                if (value != null) _handle(value, scanned: true);
              },
              errorBuilder: (context, error) => ColoredBox(
                color: context.colors.surfaceContainerHighest,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(l.contactsCameraDenied, textAlign: TextAlign.center),
                  ),
                ),
              ),
            ),
          ),
        ),
      if (_error != null) ...[
        const SizedBox(height: 12),
        InfoBanner(key: const Key('scan-error'), tone: BannerTone.warning, text: _error!),
      ],
      SectionHeader(l.contactsPaste),
      TextField(
        key: const Key('scan-paste'),
        controller: _paste,
        minLines: 2,
        maxLines: 4,
        decoration: InputDecoration(hintText: l.contactsPasteHint),
      ),
      const SizedBox(height: 8),
      OutlinedButton(
        key: const Key('scan-paste-submit'),
        onPressed: () => _handle(_paste.text, scanned: false),
        child: Text(l.actionContinue),
      ),
    ];
  }

  List<Widget> _result(IdentityCard card) {
    final l = context.l10n;
    final crypto = ref.read(cryptoProvider);
    return [
      Icon(Icons.badge_outlined, size: 40, color: context.colors.primary),
      const SizedBox(height: 8),
      Text(l.contactsScanned, style: context.text.titleMedium, textAlign: TextAlign.center),
      const SizedBox(height: 16),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(card.name, key: const Key('scan-name'), style: context.text.titleLarge),
              const SizedBox(height: 8),
              Text(l.identityFingerprint, style: context.text.labelMedium),
              SelectableText(
                formatFingerprint(card.fingerprint(crypto)),
                style: context.text.bodyMedium?.copyWith(fontFamily: 'monospace'),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 12),
      InfoBanner(text: l.contactsCompareFingerprint),
      if (_scanned)
        CheckboxListTile(
          key: const Key('scan-in-person'),
          contentPadding: EdgeInsets.zero,
          value: _inPerson,
          onChanged: (v) => setState(() => _inPerson = v ?? false),
          title: Text(l.contactsConfirmVerified),
        ),
      const SizedBox(height: 8),
      if (_scanned)
        FilledButton(
          key: const Key('scan-add-verified'),
          onPressed: _inPerson ? () => _save(verified: true) : null,
          child: Text(l.contactsAddVerified),
        ),
      const SizedBox(height: 8),
      OutlinedButton(
        key: const Key('scan-add-unverified'),
        onPressed: () => _save(verified: false),
        child: Text(l.contactsAddUnverified),
      ),
    ];
  }
}
