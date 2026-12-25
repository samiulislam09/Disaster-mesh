import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../core/services/identity_controller.dart';
import '../../core/services/providers.dart';
import '../../core/widgets/common.dart';
import '../../security/identity.dart';

/// Asks for a display name and generates the identity on this device.
class IdentityScreen extends ConsumerStatefulWidget {
  const IdentityScreen({super.key});

  @override
  ConsumerState<IdentityScreen> createState() => _IdentityScreenState();
}

class _IdentityScreenState extends ConsumerState<IdentityScreen> {
  final _name = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    final l = context.l10n;
    if (_name.text.trim().isEmpty) {
      setState(() => _error = l.identityNameEmpty);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(identityProvider.notifier).create(_name.text);
    } on Exception {
      if (mounted) setState(() => _error = l.identityError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final profile = ref.watch(identityProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.identityTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: profile == null ? _form() : _created(profile),
        ),
      ),
    );
  }

  List<Widget> _form() => [
    Text(context.l10n.identityBody, style: context.text.bodyLarge),
    const SizedBox(height: 20),
    TextField(
      key: const Key('identity-name'),
      controller: _name,
      enabled: !_busy,
      maxLength: 40,
      textCapitalization: TextCapitalization.words,
      inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'[\n\r]'))],
      decoration: InputDecoration(
        labelText: context.l10n.identityNameLabel,
        hintText: context.l10n.identityNameHint,
        errorText: _error,
      ),
      onSubmitted: (_) => _create(),
    ),
    const SizedBox(height: 12),
    FilledButton(
      key: const Key('identity-create'),
      onPressed: _busy ? null : _create,
      child: Text(_busy ? context.l10n.identityCreating : context.l10n.identityCreate),
    ),
  ];

  List<Widget> _created(LocalProfile profile) => [
    Icon(Icons.verified_user_outlined, size: 48, color: context.colors.primary),
    const SizedBox(height: 12),
    Text(
      context.l10n.identityCreatedTitle,
      style: context.text.titleLarge,
      textAlign: TextAlign.center,
    ),
    const SizedBox(height: 20),
    Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            KeyValueRow(context.l10n.identityNameLabel, profile.displayName),
            KeyValueRow(context.l10n.identityDeviceId, profile.deviceId, mono: true),
            const SizedBox(height: 8),
            Text(
              context.l10n.identityFingerprint,
              style: context.text.bodyMedium?.copyWith(color: context.colors.onSurfaceVariant),
            ),
            const SizedBox(height: 4),
            SelectableText(
              formatFingerprint(profile.identity.fingerprint),
              style: context.text.bodyMedium?.copyWith(fontFamily: 'monospace'),
            ),
          ],
        ),
      ),
    ),
    const SizedBox(height: 16),
    InfoBanner(tone: BannerTone.warning, text: context.l10n.identityCreatedBody),
    const SizedBox(height: 24),
    FilledButton(
      key: const Key('identity-continue'),
      onPressed: () => context.go(Routes.onboardingPermissions),
      child: Text(context.l10n.actionContinue),
    ),
  ];
}
