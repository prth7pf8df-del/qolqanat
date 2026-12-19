import 'package:flutter_test/flutter_test.dart';
import 'package:qolqanat/features/reviews/data/reviews_repository.dart';

void main() {
  test('splits review photos into before and after', () {
    final r = ReviewModel.fromJson({
      'id': 1,
      'order': 2,
      'provider': 3,
      'customer_name': 'Айгерим С.',
      'customer_avatar': 'https://example.test/a.jpg',
      'rating': 5,
      'text': 'Отлично',
      'created_at': '2026-12-19T10:00:00Z',
      'photos': [
        {'id': 1, 'kind': 'before', 'image': 'https://example.test/b.jpg'},
        {'id': 2, 'kind': 'after', 'image': 'https://example.test/c.jpg'},
        {'id': 3, 'kind': 'after', 'image': ''},
      ],
    });
    expect(r.customerAvatar, 'https://example.test/a.jpg');
    expect(r.beforePhotos, ['https://example.test/b.jpg']);
    expect(r.afterPhotos, ['https://example.test/c.jpg']);
    expect(r.hasPhotos, isTrue);
  });

  test('old responses without photos still parse', () {
    final r = ReviewModel.fromJson({'id': 1, 'customer_name': 'Ерлан', 'rating': 4, 'customer_avatar': null});
    expect(r.customerAvatar, isNull);
    expect(r.hasPhotos, isFalse);
  });
}
