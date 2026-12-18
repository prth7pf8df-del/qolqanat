import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocationState {
  final double? lat;
  final double? lng;
  final String address;
  final String label;
  final double radiusKm;
  final bool loading;
  final String? error;

  const LocationState({
    this.lat,
    this.lng,
    this.address = '',
    this.label = 'Кызылорда',
    this.radiusKm = 10,
    this.loading = false,
    this.error,
  });

  bool get hasCoordinates => lat != null && lng != null;

  LocationState copyWith({
    double? lat,
    double? lng,
    String? address,
    String? label,
    double? radiusKm,
    bool? loading,
    String? error,
    bool clearError = false,
    bool clearCoords = false,
  }) {
    return LocationState(
      lat: clearCoords ? null : (lat ?? this.lat),
      lng: clearCoords ? null : (lng ?? this.lng),
      address: address ?? this.address,
      label: label ?? this.label,
      radiusKm: radiusKm ?? this.radiusKm,
      loading: loading ?? this.loading,
      error: clearError ? null : (error ?? this.error),
    );
  }

  Map<String, String?> toProviderParams() => {
        if (hasCoordinates) 'lat': lat!.toString(),
        if (hasCoordinates) 'lng': lng!.toString(),
        if (hasCoordinates) 'radius_km': radiusKm.toString(),
      };
}

class LocationController extends StateNotifier<LocationState> {
  LocationController() : super(const LocationState()) {
    _load();
  }

  static const _kLat = 'loc_lat';
  static const _kLng = 'loc_lng';
  static const _kAddress = 'loc_address';
  static const _kLabel = 'loc_label';
  static const _kRadius = 'loc_radius';

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final lat = prefs.getDouble(_kLat);
    final lng = prefs.getDouble(_kLng);
    state = state.copyWith(
      lat: lat,
      lng: lng,
      address: prefs.getString(_kAddress) ?? '',
      label: prefs.getString(_kLabel) ?? (lat != null ? 'Выбранный адрес' : 'Кызылорда'),
      radiusKm: prefs.getDouble(_kRadius) ?? 10,
    );
  }

  Future<void> _persist(LocationState s) async {
    final prefs = await SharedPreferences.getInstance();
    if (s.lat != null) await prefs.setDouble(_kLat, s.lat!); else await prefs.remove(_kLat);
    if (s.lng != null) await prefs.setDouble(_kLng, s.lng!); else await prefs.remove(_kLng);
    await prefs.setString(_kAddress, s.address);
    await prefs.setString(_kLabel, s.label);
    await prefs.setDouble(_kRadius, s.radiusKm);
  }

  Future<void> useCurrentLocation() async {
    state = state.copyWith(loading: true, clearError: true);
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        state = state.copyWith(loading: false, error: 'Геолокация выключена на устройстве. Включите её или выберите адрес вручную.');
        return;
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied) {
        state = state.copyWith(loading: false, error: 'Разрешение на геолокацию не предоставлено. Можно выбрать адрес вручную.');
        return;
      }
      if (permission == LocationPermission.deniedForever) {
        state = state.copyWith(loading: false, error: 'Доступ к геолокации запрещён в настройках. Разрешите доступ или выберите адрес вручную.');
        return;
      }
      final pos = await Geolocator.getCurrentPosition(locationSettings: const LocationSettings(accuracy: LocationAccuracy.high));
      final next = state.copyWith(
        lat: pos.latitude,
        lng: pos.longitude,
        label: 'Моё местоположение',
        loading: false,
        clearError: true,
      );
      state = next;
      await _persist(next);
    } catch (e) {
      state = state.copyWith(loading: false, error: 'Не удалось определить местоположение. Попробуйте ещё раз или выберите адрес вручную.');
    }
  }

  Future<void> setManualAddress({required String address, double? lat, double? lng}) async {
    final next = state.copyWith(
      address: address.trim(),
      label: address.trim().isEmpty ? state.label : address.trim(),
      lat: lat,
      lng: lng,
      clearError: true,
    );
    state = next;
    await _persist(next);
  }

  Future<void> setCoordinates({required double lat, required double lng, String? label}) async {
    final next = state.copyWith(lat: lat, lng: lng, label: label ?? 'Выбранная точка', clearError: true);
    state = next;
    await _persist(next);
  }

  Future<void> setRadius(double radiusKm) async {
    final next = state.copyWith(radiusKm: radiusKm);
    state = next;
    await _persist(next);
  }

  Future<void> clearCoordinates() async {
    final next = state.copyWith(clearCoords: true, label: 'Кызылорда', clearError: true);
    state = next;
    await _persist(next);
  }
}

final locationControllerProvider = StateNotifierProvider<LocationController, LocationState>((ref) {
  return LocationController();
});
