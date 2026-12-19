import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../auth/data/auth_controller.dart';

class ReviewModel {
  final int id;
  final int orderId;
  final int providerId;
  final String customerName;
  final String? customerAvatar;
  final int rating;
  final String text;
  final String createdAt;
  final List<String> beforePhotos;
  final List<String> afterPhotos;

  ReviewModel({
    required this.id,
    required this.orderId,
    required this.providerId,
    required this.customerName,
    this.customerAvatar,
    required this.rating,
    required this.text,
    required this.createdAt,
    this.beforePhotos = const [],
    this.afterPhotos = const [],
  });

  bool get hasPhotos => beforePhotos.isNotEmpty || afterPhotos.isNotEmpty;

  factory ReviewModel.fromJson(Map<String, dynamic> j) {
    final photos = (j['photos'] as List?) ?? const [];
    List<String> of(String kind) => [
          for (final p in photos)
            if (p is Map && p['kind'] == kind && (p['image'] ?? '').toString().isNotEmpty) p['image'].toString(),
        ];
    final avatar = j['customer_avatar']?.toString();
    return ReviewModel(
      id: j['id'],
      orderId: j['order'] ?? 0,
      providerId: j['provider'] ?? 0,
      customerName: j['customer_name'] ?? '',
      customerAvatar: (avatar == null || avatar.isEmpty) ? null : avatar,
      rating: j['rating'] ?? 0,
      text: j['text'] ?? '',
      createdAt: j['created_at'] ?? '',
      beforePhotos: of('before'),
      afterPhotos: of('after'),
    );
  }
}

class ReviewsRepository {
  ReviewsRepository(this._api);
  final ApiClient _api;

  /// Most photos of each kind the server accepts per review.
  static const maxPhotosPerKind = 4;

  Future<List<ReviewModel>> getReviews({int? providerId, bool mine = false}) async {
    final res = await _api.dio.get('/reviews/', queryParameters: {if (providerId != null) 'provider': providerId, if (mine) 'mine': 'true'});
    final list = _unwrapList(res.data);
    return list.map((e) => ReviewModel.fromJson(e)).toList();
  }

  Future<ReviewModel> create({
    required int orderId,
    required int rating,
    required String text,
    List<String> beforePhotoPaths = const [],
    List<String> afterPhotoPaths = const [],
  }) async {
    if (beforePhotoPaths.isEmpty && afterPhotoPaths.isEmpty) {
      final res = await _api.dio.post('/reviews/', data: {'order': orderId, 'rating': rating, 'text': text});
      return ReviewModel.fromJson(res.data);
    }
    Future<List<MultipartFile>> files(List<String> paths) async => [
          for (final p in paths) await MultipartFile.fromFile(p, filename: p.split(RegExp(r'[\\/]')).last),
        ];
    final form = FormData.fromMap({
      'order': orderId,
      'rating': rating,
      'text': text,
      'before_photos': await files(beforePhotoPaths),
      'after_photos': await files(afterPhotoPaths),
    });
    final res = await _api.dio.post('/reviews/', data: form);
    return ReviewModel.fromJson(res.data);
  }
}
List<dynamic> _unwrapList(dynamic d){ if(d is List) return d; if(d is Map && d['results'] is List) return d['results']; return []; }
final reviewsRepositoryProvider = Provider<ReviewsRepository>((ref) => ReviewsRepository(ref.watch(apiClientProvider)));
final providerReviewsProvider = FutureProvider.autoDispose.family<List<ReviewModel>, int>((ref, providerId) => ref.watch(reviewsRepositoryProvider).getReviews(providerId: providerId));
