import 'package:flutter_test/flutter_test.dart';
import 'package:qolqanat/core/location/cities.dart';
import 'package:qolqanat/features/location/data/location_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('searches the whole selected city without a precise point', () async {
    SharedPreferences.setMockInitialValues({});
    final c = LocationController(await SharedPreferences.getInstance());
    expect(c.hasChosenCity, isFalse);
    await c.selectCity(cityById('almaty'));
    expect(c.hasChosenCity, isTrue);
    expect(c.state.toProviderParams(), {'city': 'Алматы'});
  });

  test('a precise point searches by distance instead of city', () async {
    SharedPreferences.setMockInitialValues({});
    final c = LocationController(await SharedPreferences.getInstance());
    await c.setCoordinates(lat: 43.25, lng: 76.9);
    expect(c.state.toProviderParams(), {
      'lat': '43.25',
      'lng': '76.9',
      'radius_km': '10.0',
    });
  });

  test(
    'switching city drops the point and address from the old city',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final c = LocationController(prefs);
      await c.setManualAddress(address: 'Абая 10', lat: 44.85, lng: 65.5);
      await c.selectCity(cityById('astana'));
      expect(c.state.hasCoordinates, isFalse);
      expect(c.state.address, isEmpty);
      expect(c.state.toProviderParams(), {'city': 'Астана'});

      // And the choice survives a restart.
      final restarted = LocationController(prefs);
      expect(restarted.state.city.id, 'astana');
      expect(restarted.state.hasCoordinates, isFalse);
    },
  );
}
