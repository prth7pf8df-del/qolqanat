/// Bundled, licensed photography (assets/photos, see CREDITS.md) matched
/// to catalogue text in any of the three languages.
///
/// The backend's `image_asset` fields still point at the old bundled
/// pictures, so the app picks photos from this table instead. More
/// specific subjects come first.
abstract final class Photos {
  static const _dir = 'assets/photos';

  static const hero = '$_dir/hero_home.jpg';
  static const welcome = '$_dir/welcome.jpg';
  static const proBanner = '$_dir/pro_banner.jpg';
  static const aiAssist = '$_dir/ai_assist.jpg';

  static const _table = <(List<String>, String)>[
    (['water filter', 'water purifier', 'фильтр', 'су сүзгі'], 'water_filter'),
    (['сифон', 'sink trap', 'слив', 'засор', 'drain', 'унитаз', 'бачк', 'toilet', 'протеч', 'leak', 'ағу'], 'plumbing'),
    (['microwave', 'микровол', 'посудомо', 'dishwasher', 'ыдыс жуғыш'], 'appliance_repair'),
    (['stove', 'плиты', 'плита', 'плитаны'], 'kitchen_cleaning'),
    (['upholster', 'sofa clean', 'мягкой мебел', 'химчист', 'жұмсақ жиһаз'], 'cleaning'),
    (['deep clean', 'генерал', 'жалпы тазалау'], 'deep_cleaning'),
    (['kitchen', 'кухн', 'ас үй'], 'kitchen_cleaning'),
    (['tap', 'кран', 'смесит', 'faucet'], 'tap_repair'),
    (['switch', 'socket', 'розет', 'выключат'], 'sockets_switches'),
    (['air condition', 'кондиц', 'ac ', 'ac-', 'сплит', 'purifier', 'очистит воздух'], 'air_conditioning'),
    (['fridge', 'refrigerator', 'холодил', 'тоңазытқ'], 'fridge_repair'),
    (['washing', 'стирал', 'кір жуғыш'], 'appliance_repair'),
    (['tv', 'телевиз', 'electronics', 'электроник'], 'tv_electronics'),
    (['laptop', 'computer', 'ноутбук', 'компьют'], 'computer_repair'),
    (['geyser', 'water heater', 'бойлер', 'водонагрев', 'chimney', 'дымоход'], 'water_heater'),
    (['water purifier', 'water filter', 'фильтр', 'су сүзгі'], 'water_filter'),
    (['pest', 'дезинсек', 'дератиз', 'тарақан'], 'pest_control'),
    (['window', 'door', 'окн', 'двер', 'терезе', 'есік'], 'windows_doors'),
    (['floor', 'tile', 'плитк', 'пол ', 'ламинат', 'еден'], 'flooring_tiles'),
    (['wall panel', 'панел', 'renovat', 'ремонт и отделка', 'отделк', 'жөндеу'], 'renovation'),
    (['moving', 'переезд', 'грузчик', 'көшу'], 'moving'),
    (['garden', 'сад', 'газон', 'бақ'], 'gardening'),
    (['cupboard', 'шкаф', 'carpent', 'столяр', 'ағаш'], 'carpentry'),
    (['furniture', 'мебел', 'сборк', 'жиһаз'], 'furniture_assembly'),
    (['paint', 'маляр', 'покраск', 'бояу'], 'painting'),
    (['plumb', 'сантех', 'водопровод', 'труб', 'құбыр'], 'plumbing'),
    (['electric', 'электр', 'жарық'], 'electrical'),
    (['appliance', 'бытов', 'техник', 'тұрмыстық'], 'appliance_repair'),
    (['clean', 'уборк', 'тазалау', 'клининг'], 'cleaning'),
    (['handyman', 'мастер на час', 'мелкий ремонт', 'шебер'], 'handyman'),
  ];

  /// Best photo for a category or service described by [texts] (names,
  /// slugs, category names). Falls back to the general handyman photo.
  ///
  /// Each text is tried in order, so a service's own name wins over its
  /// category name.
  static String forText(Iterable<String> texts) {
    for (final t in texts) {
      final text = ' ${t.toLowerCase()} ';
      for (final (keys, slot) in _table) {
        if (keys.any(text.contains)) return '$_dir/$slot.jpg';
      }
    }
    return '$_dir/handyman.jpg';
  }
}
