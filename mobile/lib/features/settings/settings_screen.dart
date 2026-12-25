import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../core/services/contact_actions.dart';
import '../../core/services/providers.dart';
import '../../core/services/settings.dart';
import '../../core/widgets/common.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _rename(BuildContext context, WidgetRef ref, String current) async {
    final l = context.l10n;
    final controller = TextEditingController(text: current);
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.settingsDisplayName),
        content: TextField(
          key: const Key('rename-field'),
          controller: controller,
          maxLength: 40,
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l.actionCancel)),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: Text(l.actionSave),
          ),
        ],
      ),
    );
    if (name != null && name.trim().isNotEmpty) {
      await ref.read(identityProvider.notifier).rename(name);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final settings = ref.watch(settingsProvider);
    final controller = ref.read(settingsProvider.notifier);
    final profile = ref.watch(identityProvider);
    void applyMesh() => ref.read(meshControllerProvider.notifier).applySettings();

    return Scaffold(
      appBar: AppBar(title: Text(l.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          SectionHeader(l.settingsProfile),
          Card(
            child: Column(
              children: [
                ListTile(
                  key: const Key('settings-name'),
                  leading: const Icon(Icons.person_outline),
                  title: Text(l.settingsDisplayName),
                  subtitle: Text(profile?.displayName ?? l.unavailable),
                  trailing: const Icon(Icons.edit_outlined),
                  onTap: profile == null ? null : () => _rename(context, ref, profile.displayName),
                ),
                ListTile(
                  leading: const Icon(Icons.qr_code_2),
                  title: Text(l.contactsMyCode),
                  onTap: () => context.push(Routes.myCode),
                ),
                ListTile(
                  leading: const Icon(Icons.contacts_outlined),
                  title: Text(l.settingsContacts),
                  onTap: () => context.push(Routes.contacts),
                ),
              ],
            ),
          ),
          SectionHeader(l.settingsAppearance),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.languageTitle, style: context.text.titleSmall),
                  const SizedBox(height: 8),
                  SegmentedButton<String>(
                    key: const Key('settings-language'),
                    segments: [
                      ButtonSegment(value: 'en', label: Text(l.languageEnglish)),
                      ButtonSegment(value: 'bn', label: Text(l.languageBengali)),
                    ],
                    selected: {settings.localeCode},
                    showSelectedIcon: false,
                    onSelectionChanged: (s) => controller.setLocale(s.first),
                  ),
                  const SizedBox(height: 16),
                  Text(l.settingsTheme, style: context.text.titleSmall),
                  const SizedBox(height: 8),
                  SegmentedButton<ThemeChoice>(
                    segments: [
                      ButtonSegment(value: ThemeChoice.dark, label: Text(l.settingsThemeDark)),
                      ButtonSegment(value: ThemeChoice.light, label: Text(l.settingsThemeLight)),
                      ButtonSegment(value: ThemeChoice.system, label: Text(l.settingsThemeSystem)),
                    ],
                    selected: {settings.theme},
                    showSelectedIcon: false,
                    onSelectionChanged: (s) => controller.setTheme(s.first),
                  ),
                ],
              ),
            ),
          ),
          SectionHeader(l.settingsMesh),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: Text(l.settingsRelay),
                  subtitle: Text(l.settingsRelayHelp),
                  value: settings.relayForOthers,
                  onChanged: (v) async {
                    await controller.setRelayForOthers(v);
                    applyMesh();
                  },
                ),
                SwitchListTile(
                  title: Text(l.settingsReadReceipts),
                  subtitle: Text(l.settingsReadReceiptsHelp),
                  value: settings.sendReadReceipts,
                  onChanged: (v) async {
                    await controller.setSendReadReceipts(v);
                    applyMesh();
                  },
                ),
                ListTile(
                  title: Text(l.settingsMaxHops),
                  subtitle: Slider(
                    value: settings.maxHops.toDouble(),
                    min: 1,
                    max: 16,
                    divisions: 15,
                    label: '${settings.maxHops}',
                    onChanged: (v) async {
                      await controller.setMaxHops(v.round());
                      applyMesh();
                    },
                  ),
                  trailing: Text('${settings.maxHops}', style: context.text.titleMedium),
                ),
                ListTile(
                  title: Text(l.settingsRelayLimit),
                  trailing: DropdownButton<int>(
                    value: settings.relayLimit,
                    underline: const SizedBox.shrink(),
                    items: [
                      for (final n in {
                        500,
                        1000,
                        2000,
                        5000,
                        10000,
                        settings.relayLimit,
                      }.toList()..sort())
                        DropdownMenuItem(value: n, child: Text(l.settingsRelayLimitValue(n))),
                    ],
                    onChanged: (v) async {
                      if (v == null) return;
                      await controller.setRelayLimit(v);
                      applyMesh();
                    },
                  ),
                ),
                ListTile(
                  title: Text(l.settingsMessageLifetime),
                  trailing: DropdownButton<int>(
                    value: settings.directTtlHours,
                    underline: const SizedBox.shrink(),
                    items: [
                      for (final h in {6, 12, 24, 48, 72, settings.directTtlHours}.toList()..sort())
                        DropdownMenuItem(value: h, child: Text(l.safetyHours(h))),
                    ],
                    onChanged: (v) async {
                      if (v == null) return;
                      await controller.setDirectTtlHours(v);
                      applyMesh();
                    },
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.verified_user_outlined),
                  title: Text(l.settingsPermissions),
                  onTap: () => context.push(Routes.permissions),
                ),
              ],
            ),
          ),
          SectionHeader(l.settingsPrivacy),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.delete_sweep_outlined),
                  title: Text(l.settingsClearHistory),
                  onTap: () async {
                    final ok = await confirmDialog(
                      context,
                      title: l.settingsClearHistory,
                      body: l.settingsClearHistoryConfirm,
                      confirmLabel: l.actionDelete,
                      destructive: true,
                    );
                    if (!ok) return;
                    await ref.read(contactActionsProvider).deleteAllConversations();
                    if (context.mounted) context.showMessage(l.settingsCleared);
                  },
                ),
                ListTile(
                  key: const Key('settings-diagnostics'),
                  leading: const Icon(Icons.monitor_heart_outlined),
                  title: Text(l.settingsDiagnostics),
                  onTap: () => context.push(Routes.diagnostics),
                ),
                ListTile(
                  key: const Key('settings-about'),
                  leading: const Icon(Icons.info_outline),
                  title: Text(l.settingsAbout),
                  onTap: () => context.push(Routes.about),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
