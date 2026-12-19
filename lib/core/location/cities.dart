import '../../l10n/l10n.dart';

/// A city the marketplace operates in.
///
/// [apiName] is the value the backend stores in profile `city` fields and
/// matches in the `city` filter, so it stays in the backend's spelling
/// whatever language the app shows. Adding a city is one entry here plus
/// its name in the ARB files.
class City {
  const City({
    required this.id,
    required this.apiName,
    required this.latitude,
    required this.longitude,
  });

  final String id;
  final String apiName;
  final double latitude;
  final double longitude;

  String localizedName(AppLocalizations l10n) => switch (id) {
    'kyzylorda' => l10n.cityKyzylorda,
    'almaty' => l10n.cityAlmaty,
    'astana' => l10n.cityAstana,
    _ => apiName,
  };

  @override
  bool operator ==(Object other) => other is City && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

const supportedCities = <City>[
  City(
    id: 'kyzylorda',
    apiName: 'Кызылорда',
    latitude: 44.8488,
    longitude: 65.4823,
  ),
  City(id: 'almaty', apiName: 'Алматы', latitude: 43.2389, longitude: 76.8897),
  City(id: 'astana', apiName: 'Астана', latitude: 51.1694, longitude: 71.4491),
];

const defaultCity = City(
  id: 'kyzylorda',
  apiName: 'Кызылорда',
  latitude: 44.8488,
  longitude: 65.4823,
);

City cityById(String? id) =>
    supportedCities.firstWhere((c) => c.id == id, orElse: () => defaultCity);

/// Maps a free-text city from the API (any of the three languages) to a
/// supported city, or null when it is somewhere else.
City? cityFromApiName(String? value) {
  final v = (value ?? '').trim().toLowerCase();
  if (v.isEmpty) return null;
  const aliases = {
    'kyzylorda': ['кызылорда', 'қызылорда', 'kyzylorda', 'qyzylorda'],
    'almaty': ['алматы', 'almaty', 'алма-ата'],
    'astana': ['астана', 'astana', 'нур-султан', 'нұр-сұлтан'],
  };
  for (final entry in aliases.entries) {
    if (entry.value.contains(v)) return cityById(entry.key);
  }
  return null;
}
