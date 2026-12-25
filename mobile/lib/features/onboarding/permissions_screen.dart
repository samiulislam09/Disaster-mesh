import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../core/services/mesh_controller.dart';
import '../../core/services/providers.dart';
import '../../core/widgets/common.dart';
import '../../mesh/transport/nearby_transport.dart';

/// Explains and requests the permissions the transport needs on this Android
/// version, then lets the user start mesh mode.
class PermissionsScreen extends ConsumerStatefulWidget {
  const PermissionsScreen({super.key, required this.onboarding});

  final bool onboarding;

  @override
  ConsumerState<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends ConsumerState<PermissionsScreen> with WidgetsBindingObserver {
  TransportEnvironment? _environment;
  bool? _notifications;
  bool _requested = false;
  bool _busy = false;
  MeshStartProblem? _problem;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // The user may come back from system settings with changed permissions.
    if (state == AppLifecycleState.resumed) _refresh();
  }

  Future<void> _refresh() async {
    final platform = ref.read(meshPlatformProvider);
    final environment = await platform.environment();
    final notifications = environment.needsNotificationPermission
        ? await platform.notificationPermissionGranted()
        : true;
    if (!mounted) return;
    setState(() {
      _environment = environment;
      _notifications = notifications;
    });
  }

  Future<void> _grant() async {
    setState(() => _busy = true);
    final platform = ref.read(meshPlatformProvider);
    await platform.requestTransportPermissions();
    if (_environment?.needsNotificationPermission ?? false) {
      await platform.requestNotificationPermission();
    }
    _requested = true;
    await _refresh();
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _finish({required bool startMesh}) async {
    setState(() => _busy = true);
    MeshStartProblem? problem;
    if (startMesh) problem = await ref.read(meshControllerProvider.notifier).enable();
    if (!mounted) return;
    if (problem != null) {
      setState(() {
        _busy = false;
        _problem = problem;
      });
      await _refresh();
      return;
    }
    if (widget.onboarding) {
      await ref.read(settingsProvider.notifier).setOnboardingDone();
      if (mounted) context.go(Routes.home);
    } else {
      if (mounted) context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final env = _environment;
    final missing = env?.missingPermissions ?? const <String>[];
    final needsLocation =
        env?.requiredPermissions.contains('android.permission.ACCESS_FINE_LOCATION') ?? false;
    final nearbyMissing = missing.any((p) => !p.endsWith('ACCESS_FINE_LOCATION'));
    final locationMissing = missing.any((p) => p.endsWith('ACCESS_FINE_LOCATION'));
    final allGranted = env != null && missing.isEmpty;

    return Scaffold(
      appBar: AppBar(title: Text(l.permissionsTitle)),
      body: SafeArea(
        child: env == null
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  Text(l.permissionsBody, style: context.text.bodyLarge),
                  const SizedBox(height: 16),
                  _PermissionCard(
                    icon: Icons.bluetooth_searching,
                    title: l.permissionNearbyTitle,
                    body: l.permissionNearbyBody,
                    granted: !nearbyMissing,
                  ),
                  if (needsLocation) ...[
                    const SizedBox(height: 12),
                    _PermissionCard(
                      icon: Icons.location_on_outlined,
                      title: l.permissionLocationTitle,
                      body: l.permissionLocationBody,
                      granted: !locationMissing,
                    ),
                  ],
                  if (env.needsNotificationPermission) ...[
                    const SizedBox(height: 12),
                    _PermissionCard(
                      icon: Icons.notifications_outlined,
                      title: l.permissionNotificationTitle,
                      body: l.permissionNotificationBody,
                      granted: _notifications ?? false,
                    ),
                  ],
                  const SizedBox(height: 16),
                  if (!env.playServicesAvailable)
                    InfoBanner(tone: BannerTone.critical, text: l.permissionPlayServices),
                  if (_requested && !allGranted) ...[
                    InfoBanner(
                      key: const Key('permissions-denied'),
                      tone: BannerTone.warning,
                      text: l.permissionDeniedHelp,
                      action: TextButton(
                        onPressed: () => ref.read(meshPlatformProvider).openSystemSettings(),
                        child: Text(l.actionOpenSettings),
                      ),
                    ),
                  ],
                  if (_problem == MeshStartProblem.serviceRefused) ...[
                    const SizedBox(height: 12),
                    InfoBanner(tone: BannerTone.warning, text: l.problemServiceRefused),
                  ],
                  const SizedBox(height: 12),
                  InfoBanner(text: l.permissionBattery),
                  const SizedBox(height: 24),
                  if (!allGranted)
                    FilledButton(
                      key: const Key('permissions-grant'),
                      onPressed: _busy ? null : _grant,
                      child: Text(l.permissionGrant),
                    )
                  else
                    FilledButton(
                      key: const Key('permissions-activate'),
                      onPressed: _busy || !env.playServicesAvailable
                          ? null
                          : () => _finish(startMesh: true),
                      child: Text(l.activateMesh),
                    ),
                  const SizedBox(height: 8),
                  if (widget.onboarding)
                    TextButton(
                      key: const Key('permissions-skip'),
                      onPressed: _busy ? null : () => _finish(startMesh: false),
                      child: Text(l.actionSkip),
                    ),
                ],
              ),
      ),
    );
  }
}

class _PermissionCard extends StatelessWidget {
  const _PermissionCard({
    required this.icon,
    required this.title,
    required this.body,
    required this.granted,
  });

  final IconData icon;
  final String title;
  final String body;
  final bool granted;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: context.colors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.text.titleMedium),
                const SizedBox(height: 4),
                Text(body, style: context.text.bodyMedium),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      granted ? Icons.check_circle : Icons.radio_button_unchecked,
                      size: 16,
                      color: granted ? context.colors.primary : context.colors.onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      granted ? context.l10n.permissionGranted : context.l10n.permissionMissing,
                      style: context.text.labelMedium,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
