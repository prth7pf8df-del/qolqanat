import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/location/cities.dart';
import '../../../core/storage/preferences.dart';
import '../../../l10n/l10n.dart';

/// Where the current search point came from. Decides how it is labelled.
enum LocationSource { city, device, manual, point }

/// Why the last attempt to read the device location failed.
enum LocationIssue { serviceDisabled, denied, deniedForever, failed }

class LocationState {
  final City city;
  final double? lat;
  final double? lng;
  final String address;
  final LocationSource source;
  final double radiusKm;
  final bool loading;
  final LocationIssue? issue;

  const LocationState({
    this.city = defaultCity,
    this.lat,
    this.lng,
    this.address = '',
    this.source = LocationSource.city,
    this.radiusKm = 10,
    this.loading = false,
    this.issue,
  });

  bool get hasCoordinates => lat != null && lng != null;

  /// Short label for headers: the address, "my location", or the city.
  String label(AppLocalizations l10n) {
    if (address.trim().isNotEmpty) return address.trim();
    return switch (source) {
      LocationSource.device when hasCoordinates => l10n.locationMine,
      LocationSource.point when hasCoordinates => l10n.locationPickedPoint,
      _ => city.localizedName(l10n),
    };
  }

  String? issueMessage(AppLocalizations l10n) => switch (issue) {
    null => null,
    LocationIssue.serviceDisabled => l10n.locationErrorServiceDisabled,
    LocationIssue.denied => l10n.locationErrorDenied,
    LocationIssue.deniedForever => l10n.locationErrorDeniedForever,
    LocationIssue.failed => l10n.locationErrorFailed,
  };

  LocationState copyWith({
    City? city,
    double? lat,
    double? lng,
    String? address,
    LocationSource? source,
    double? radiusKm,
    bool? loading,
    LocationIssue? issue,
    bool clearIssue = false,
    bool clearCoords = false,
  }) {
    return LocationState(
      city: city ?? this.city,
      lat: clearCoords ? null : (lat ?? this.lat),
      lng: clearCoords ? null : (lng ?? this.lng),
      address: address ?? this.address,
      source: source ?? this.source,
      radiusKm: radiusKm ?? this.radiusKm,
      loading: loading ?? this.loading,
      issue: clearIssue ? null : (issue ?? this.issue),
    );
  }

  /// Query parameters for `/providers/`. A precise point searches by
  /// distance; otherwise the search covers the whole selected city.
  Map<String, String?> toProviderParams() => {
    if (hasCoordinates) 'lat': lat!.toString(),
    if (hasCoordinates) 'lng': lng!.toString(),
    if (hasCoordinates) 'radius_km': radiusKm.toString(),
    if (!hasCoordinates) 'city': city.apiName,
  };
}

class LocationController extends StateNotifier<LocationState> {
  LocationController(this._prefs) : super(_load(_prefs));

  final SharedPreferences _prefs;

  static const _kCity = 'loc_city';
  static const _kLat = 'loc_lat';
  static const _kLng = 'loc_lng';
  static const _kAddress = 'loc_address';
  static const _kSource = 'loc_source';
  static const _kRadius = 'loc_radius';

  /// True once the person has chosen a city (onboarding or settings).
  bool get hasChosenCity => _prefs.getString(_kCity) != null;

  static LocationState _load(SharedPreferences prefs) {
    final lat = prefs.getDouble(_kLat);
    final lng = prefs.getDouble(_kLng);
    final address = prefs.getString(_kAddress) ?? '';
    final savedSource = prefs.getString(_kSource);
    final source = LocationSource.values.firstWhere(
      (s) => s.name == savedSource,
      orElse: () => lat == null
          ? LocationSource.city
          : (address.isNotEmpty
                ? LocationSource.manual
                : LocationSource.device),
    );
    return LocationState(
      city: cityById(prefs.getString(_kCity)),
      lat: lat,
      lng: lng,
      address: address,
      source: source,
      radiusKm: prefs.getDouble(_kRadius) ?? 10,
    );
  }

  Future<void> _persist(LocationState s) async {
    await _prefs.setString(_kCity, s.city.id);
    if (s.lat != null && s.lng != null) {
      await _prefs.setDouble(_kLat, s.lat!);
      await _prefs.setDouble(_kLng, s.lng!);
    } else {
      await _prefs.remove(_kLat);
      await _prefs.remove(_kLng);
    }
    await _prefs.setString(_kAddress, s.address);
    await _prefs.setString(_kSource, s.source.name);
    await _prefs.setDouble(_kRadius, s.radiusKm);
  }

  /// Switches the whole search to another city. A point or address from
  /// the previous city would hide every result, so it is dropped.
  Future<void> selectCity(City city) async {
    final next = LocationState(
      city: city,
      radiusKm: state.radiusKm,
      source: LocationSource.city,
    );
    state = next;
    await _persist(next);
  }

  Future<void> useCurrentLocation() async {
    if (state.loading) return;
    state = state.copyWith(loading: true, clearIssue: true);
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        state = state.copyWith(
          loading: false,
          issue: LocationIssue.serviceDisabled,
        );
        return;
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied) {
        state = state.copyWith(loading: false, issue: LocationIssue.denied);
        return;
      }
      if (permission == LocationPermission.deniedForever) {
        state = state.copyWith(
          loading: false,
          issue: LocationIssue.deniedForever,
        );
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      final next = state.copyWith(
        lat: pos.latitude,
        lng: pos.longitude,
        address: '',
        source: LocationSource.device,
        loading: false,
        clearIssue: true,
      );
      state = next;
      await _persist(next);
    } catch (_) {
      state = state.copyWith(loading: false, issue: LocationIssue.failed);
    }
  }

  Future<void> setManualAddress({
    required String address,
    double? lat,
    double? lng,
  }) async {
    final trimmed = address.trim();
    final next = state.copyWith(
      address: trimmed,
      lat: lat,
      lng: lng,
      source: trimmed.isEmpty ? state.source : LocationSource.manual,
      clearIssue: true,
    );
    state = next;
    await _persist(next);
  }

  Future<void> setCoordinates({
    required double lat,
    required double lng,
  }) async {
    final next = state.copyWith(
      lat: lat,
      lng: lng,
      address: '',
      source: LocationSource.point,
      clearIssue: true,
    );
    state = next;
    await _persist(next);
  }

  Future<void> setRadius(double radiusKm) async {
    final next = state.copyWith(radiusKm: radiusKm);
    state = next;
    await _persist(next);
  }

  Future<void> clearCoordinates() async {
    final next = state.copyWith(
      clearCoords: true,
      address: '',
      source: LocationSource.city,
      clearIssue: true,
    );
    state = next;
    await _persist(next);
  }
}

final locationControllerProvider =
    StateNotifierProvider<LocationController, LocationState>(
      (ref) => LocationController(ref.watch(sharedPreferencesProvider)),
    );
