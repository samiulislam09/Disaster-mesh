import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/services/platform_services.dart';
import '../../core/services/providers.dart';
import '../../core/utils/formatters.dart';
import '../../localization/generated/app_localizations.dart';
import '../../mesh/protocol/constants.dart';
import '../../mesh/protocol/payloads.dart';

class LocationState {
  const LocationState({this.point, this.busy = false, this.failure});

  /// The most recent real fix or manually entered position. Never synthetic.
  final GeoPoint? point;
  final bool busy;
  final LocationFailure? failure;
}

/// Holds the last position for this app session only. Nothing is persisted
/// and nothing is sent until the user explicitly shares.
class LocationController extends Notifier<LocationState> {
  @override
  LocationState build() => const LocationState();

  Future<GeoPoint?> capture() async {
    if (state.busy) return state.point;
    state = LocationState(point: state.point, busy: true);
    final result = await ref.read(locationServiceProvider).currentPosition();
    state = LocationState(point: result.point ?? state.point, failure: result.failure);
    return result.point;
  }

  /// Returns false when the coordinates are out of range.
  bool setManual(double latitude, double longitude) {
    if (!latitude.isFinite || !longitude.isFinite || latitude.abs() > 90 || longitude.abs() > 180) {
      return false;
    }
    state = LocationState(
      point: GeoPoint.fromDegrees(
        latitude: latitude,
        longitude: longitude,
        capturedAt: ref.read(clockProvider)(),
        source: LocationSource.manual,
      ),
    );
    return true;
  }

  void clear() => state = const LocationState();
}

final locationControllerProvider = NotifierProvider<LocationController, LocationState>(
  LocationController.new,
);

String locationFailureText(AppLocalizations l, LocationFailure failure) => switch (failure) {
  LocationFailure.serviceDisabled => l.locationFailService,
  LocationFailure.permissionDenied => l.locationFailPermission,
  LocationFailure.timeout => l.locationFailTimeout,
  LocationFailure.unavailable => l.locationFailUnavailable,
};

bool isStale(int capturedAt, int nowMs) => nowMs - capturedAt > staleLocationAge.inMilliseconds;

bool isLowAccuracy(double? accuracyMeters) =>
    accuracyMeters != null && accuracyMeters > lowAccuracyMeters;
