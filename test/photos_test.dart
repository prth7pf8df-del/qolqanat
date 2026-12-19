import 'package:flutter_test/flutter_test.dart';
import 'package:qolqanat/core/media/photos.dart';

void main() {
  String slot(List<String> t) => Photos.forText(t).split('/').last.replaceAll('.jpg', '');

  test('service names pick a photo of that job, not the category', () {
    final cases = {
      'Замена сифона': 'plumbing',
      'Прочистка бытового слива': 'plumbing',
      'Ремонт бачка унитаза': 'plumbing',
      'Устранение протечки': 'plumbing',
      'Установка смесителя': 'tap_repair',
      'Установка фильтра для воды': 'water_filter',
      'Диагностика микроволновой печи': 'fridge_repair',
      'Диагностика посудомоечной машины': 'fridge_repair',
      'Диагностика плиты': 'kitchen_cleaning',
      'Замена повреждённой плитки': 'flooring_tiles',
      'Диагностика телевизора': 'tv_electronics',
      'Диагностика холодильника': 'fridge_repair',
      'Обслуживание кондиционера': 'air_conditioning',
      'Обслуживание водонагревателя': 'water_heater',
      'Генеральная уборка': 'cleaning',
      'Установка или замена розетки': 'sockets_switches',
      'Покраска помещения': 'painting',
      'Сборка корпусной мебели': 'furniture_assembly',
      'Чистка мягкой мебели': 'deep_cleaning',
    };
    for (final e in cases.entries) {
      expect(slot([e.key, 'Техника и электроника']), e.value, reason: e.key);
    }
  });

  test('unknown text falls back to the handyman photo', () {
    expect(slot(['что-то другое']), 'handyman');
  });
}
