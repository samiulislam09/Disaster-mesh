import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../localization/generated/app_localizations.dart';
import '../../mesh/routing/mesh_engine.dart';
import '../../mesh/routing/mesh_state.dart';
import '../../mesh/transport/nearby_transport.dart';
import 'providers.dart';

enum MeshStartProblem { noIdentity, playServicesMissing, permissionsMissing, serviceRefused }

class MeshUiState {
  const MeshUiState({this.enabled = false, this.snapshot, this.problem, this.radio});

  /// The user wants mesh mode on. The transport may still be unavailable;
  /// see [snapshot] and [radio].
  final bool enabled;
  final MeshSnapshot? snapshot;
  final MeshStartProblem? problem;
  final RadioState? radio;

  int get connectedPeers => snapshot?.connectedPeers ?? 0;

  MeshUiState copyWith({
    bool? enabled,
    MeshSnapshot? snapshot,
    MeshStartProblem? problem,
    bool clearProblem = false,
    RadioState? radio,
  }) => MeshUiState(
    enabled: enabled ?? this.enabled,
    snapshot: snapshot ?? this.snapshot,
    problem: clearProblem ? null : (problem ?? this.problem),
    radio: radio ?? this.radio,
  );
}

/// Starts and stops mesh mode and keeps the foreground service, the engine
/// and the persisted setting in step with each other.
class MeshController extends Notifier<MeshUiState> {
  MeshEngine? _engine;
  final List<StreamSubscription<Object?>> _subs = [];
  int _notifiedPeers = -1;

  @override
  MeshUiState build() {
    ref.onDispose(() {
      for (final s in _subs) {
        unawaited(s.cancel());
      }
      unawaited(_engine?.dispose());
    });
    return const MeshUiState();
  }

  /// The engine exists as soon as an identity does, so messages can be
  /// composed and queued while mesh mode is off.
  MeshEngine? get engine => _engine ?? _createEngine();

  MeshEngine? _createEngine() {
    final profile = ref.read(identityProvider);
    if (profile == null) return null;
    final engine = MeshEngine(
      crypto: ref.read(cryptoProvider),
      identity: profile.identity,
      transport: ref.read(transportProvider),
      store: ref.read(meshStoreProvider),
      displayName: () => ref.read(identityProvider)?.displayName ?? profile.displayName,
      config: ref.read(settingsProvider).toMeshConfig(),
      clock: ref.read(clockProvider),
    );
    _engine = engine;
    final platform = ref.read(meshPlatformProvider);
    _subs
      ..add(
        engine.snapshots.listen((snapshot) {
          state = state.copyWith(snapshot: snapshot);
          if (snapshot.connectedPeers != _notifiedPeers && state.enabled) {
            _notifiedPeers = snapshot.connectedPeers;
            unawaited(_updateNotification());
          }
        }),
      )
      ..add(platform.stopRequests.listen((_) => unawaited(disable(fromNotification: true))))
      ..add(
        platform.radioChanges.listen((radio) {
          final before = state.radio;
          state = state.copyWith(radio: radio);
          final wasBlocked =
              before != null && (!before.bluetoothEnabled || before.missingPermissions.isNotEmpty);
          final usable = radio.bluetoothEnabled && radio.missingPermissions.isEmpty;
          if (state.enabled && wasBlocked && usable) {
            unawaited(engine.resumeTransport());
          }
        }),
      );
    state = state.copyWith(snapshot: engine.snapshot, radio: platform.radioState);
    return engine;
  }

  /// Called once at start-up: resumes mesh mode if it was on.
  Future<void> restore() async {
    if (engine == null) return;
    if (ref.read(settingsProvider).meshEnabled) await enable();
  }

  void applySettings() => _engine?.updateConfig(ref.read(settingsProvider).toMeshConfig());

  Future<MeshStartProblem?> enable() async {
    final engine = this.engine;
    if (engine == null) return _fail(MeshStartProblem.noIdentity);
    final platform = ref.read(meshPlatformProvider);
    final environment = await platform.environment();
    if (!environment.playServicesAvailable) return _fail(MeshStartProblem.playServicesMissing);
    if (environment.missingPermissions.isNotEmpty) {
      return _fail(MeshStartProblem.permissionsMissing);
    }
    await _updateNotification();
    if (!await platform.startService()) return _fail(MeshStartProblem.serviceRefused);
    await ref.read(settingsProvider.notifier).setMeshEnabled(true);
    state = state.copyWith(enabled: true, clearProblem: true);
    await engine.start();
    state = state.copyWith(snapshot: engine.snapshot);
    return null;
  }

  Future<MeshStartProblem?> _fail(MeshStartProblem problem) async {
    await ref.read(settingsProvider.notifier).setMeshEnabled(false);
    state = state.copyWith(enabled: false, problem: problem);
    return problem;
  }

  Future<void> disable({bool fromNotification = false}) async {
    final engine = _engine;
    await ref.read(settingsProvider.notifier).setMeshEnabled(false);
    await engine?.stop();
    final transport = ref.read(transportProvider);
    if (transport is NearbyTransport) await transport.shutdown();
    if (!fromNotification) await ref.read(meshPlatformProvider).stopService();
    _notifiedPeers = -1;
    state = state.copyWith(enabled: false, snapshot: engine?.snapshot, clearProblem: true);
  }

  Future<void> _updateNotification() async {
    final l10n = lookupAppLocalizations(ref.read(localeProvider));
    await ref
        .read(meshPlatformProvider)
        .updateNotification(
          title: l10n.notificationTitle,
          text: l10n.notificationText(state.connectedPeers),
          stopLabel: l10n.notificationStop,
        );
  }
}
