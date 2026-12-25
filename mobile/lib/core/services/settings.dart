import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../database/app_database.dart';
import '../../mesh/models/mesh_config.dart';
import 'providers.dart';

enum ThemeChoice { dark, light, system }

class AppSettingsState {
  const AppSettingsState({
    this.localeCode = 'en',
    this.theme = ThemeChoice.dark,
    this.meshEnabled = false,
    this.onboardingDone = false,
    this.maxHops = 10,
    this.relayForOthers = true,
    this.sendReadReceipts = true,
    this.relayLimit = 2000,
    this.directTtlHours = 24,
    this.safetyTtlHours = 12,
  });

  final String localeCode;
  final ThemeChoice theme;
  final bool meshEnabled;
  final bool onboardingDone;
  final int maxHops;
  final bool relayForOthers;
  final bool sendReadReceipts;

  /// Maximum number of messages stored for relaying.
  final int relayLimit;
  final int directTtlHours;
  final int safetyTtlHours;

  MeshConfig toMeshConfig() => const MeshConfig().copyWith(
    maxHops: maxHops,
    relayForOthers: relayForOthers,
    sendReadReceipts: sendReadReceipts,
    maxRelayMessages: relayLimit,
    directMessageTtl: Duration(hours: directTtlHours.clamp(1, 72)),
    safetyTtl: Duration(hours: safetyTtlHours.clamp(1, 72)),
  );

  AppSettingsState copyWith({
    String? localeCode,
    ThemeChoice? theme,
    bool? meshEnabled,
    bool? onboardingDone,
    int? maxHops,
    bool? relayForOthers,
    bool? sendReadReceipts,
    int? relayLimit,
    int? directTtlHours,
    int? safetyTtlHours,
  }) => AppSettingsState(
    localeCode: localeCode ?? this.localeCode,
    theme: theme ?? this.theme,
    meshEnabled: meshEnabled ?? this.meshEnabled,
    onboardingDone: onboardingDone ?? this.onboardingDone,
    maxHops: maxHops ?? this.maxHops,
    relayForOthers: relayForOthers ?? this.relayForOthers,
    sendReadReceipts: sendReadReceipts ?? this.sendReadReceipts,
    relayLimit: relayLimit ?? this.relayLimit,
    directTtlHours: directTtlHours ?? this.directTtlHours,
    safetyTtlHours: safetyTtlHours ?? this.safetyTtlHours,
  );
}

/// Application settings, persisted in the `app_settings` table.
class SettingsController extends Notifier<AppSettingsState> {
  @override
  AppSettingsState build() => const AppSettingsState();

  AppDatabase get _db => ref.read(databaseProvider);

  Future<void> load() async {
    final rows = await _db.select(_db.appSettings).get();
    final map = {for (final r in rows) r.key: r.value};
    int number(String key, int fallback) => int.tryParse(map[key] ?? '') ?? fallback;
    bool flag(String key, bool fallback) => map[key] == null ? fallback : map[key] == '1';
    state = AppSettingsState(
      localeCode: map['locale'] == 'bn' ? 'bn' : 'en',
      theme: ThemeChoice.values.firstWhere(
        (t) => t.name == map['theme'],
        orElse: () => ThemeChoice.dark,
      ),
      meshEnabled: flag('mesh_enabled', false),
      onboardingDone: flag('onboarding_done', false),
      maxHops: number('max_hops', 10).clamp(1, 16),
      relayForOthers: flag('relay_for_others', true),
      sendReadReceipts: flag('read_receipts', true),
      relayLimit: number('relay_limit', 2000).clamp(100, 20000),
      directTtlHours: number('direct_ttl_hours', 24).clamp(1, 72),
      safetyTtlHours: number('safety_ttl_hours', 12).clamp(1, 72),
    );
  }

  Future<void> _put(String key, String value) => _db
      .into(_db.appSettings)
      .insert(
        AppSettingsCompanion.insert(key: key, value: value),
        mode: InsertMode.insertOrReplace,
      );

  Future<void> setLocale(String code) async {
    state = state.copyWith(localeCode: code == 'bn' ? 'bn' : 'en');
    await _put('locale', state.localeCode);
  }

  Future<void> setTheme(ThemeChoice theme) async {
    state = state.copyWith(theme: theme);
    await _put('theme', theme.name);
  }

  Future<void> setMeshEnabled(bool enabled) async {
    state = state.copyWith(meshEnabled: enabled);
    await _put('mesh_enabled', enabled ? '1' : '0');
  }

  Future<void> setOnboardingDone() async {
    state = state.copyWith(onboardingDone: true);
    await _put('onboarding_done', '1');
  }

  Future<void> setMaxHops(int hops) async {
    state = state.copyWith(maxHops: hops.clamp(1, 16));
    await _put('max_hops', '${state.maxHops}');
  }

  Future<void> setRelayForOthers(bool value) async {
    state = state.copyWith(relayForOthers: value);
    await _put('relay_for_others', value ? '1' : '0');
  }

  Future<void> setSendReadReceipts(bool value) async {
    state = state.copyWith(sendReadReceipts: value);
    await _put('read_receipts', value ? '1' : '0');
  }

  Future<void> setRelayLimit(int value) async {
    state = state.copyWith(relayLimit: value.clamp(100, 20000));
    await _put('relay_limit', '${state.relayLimit}');
  }

  Future<void> setDirectTtlHours(int value) async {
    state = state.copyWith(directTtlHours: value.clamp(1, 72));
    await _put('direct_ttl_hours', '${state.directTtlHours}');
  }

  Future<void> setSafetyTtlHours(int value) async {
    state = state.copyWith(safetyTtlHours: value.clamp(1, 72));
    await _put('safety_ttl_hours', '${state.safetyTtlHours}');
  }
}
