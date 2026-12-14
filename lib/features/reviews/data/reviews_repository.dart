import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../auth/data/auth_controller.dart';

class ReviewModel {
  final int id; final int orderId; final int providerId; final String customerName; final int rating; final String text; final String createdAt;
  ReviewModel({required this.id, required this.orderId, required this.providerId, required this.customerName, required this.rating, required this.text, required this.createdAt});
  factory ReviewModel.fromJson(Map<String, dynamic> j) => ReviewModel(
    id: j['id'], orderId: j['order'] ?? 0, providerId: j['provider'] ?? 0, customerName: j['customer_name'] ?? '',
    rating: j['rating'] ?? 0, text: j['text'] ?? '', createdAt: j['created_at'] ?? '',
  );
}

class ReviewsRepository {
  ReviewsRepository(this._api); final ApiClient _api;
  Future<List<ReviewModel>> getReviews({int? providerId, bool mine = false}) async {
    final res = await _api.dio.get('/reviews/', queryParameters: {if (providerId != null) 'provider': providerId, if (mine) 'mine': 'true'});
    final list = _unwrapList(res.data);
    return list.map((e) => ReviewModel.fromJson(e)).toList();
  }
  Future<ReviewModel> create({required int orderId, required int rating, required String text}) async {
    final res = await _api.dio.post('/reviews/', data: {'order': orderId, 'rating': rating, 'text': text});
    return ReviewModel.fromJson(res.data);
  }
}
List<dynamic> _unwrapList(dynamic d){ if(d is List) return d; if(d is Map && d['results'] is List) return d['results']; return []; }
final reviewsRepositoryProvider = Provider<ReviewsRepository>((ref) => ReviewsRepository(ref.watch(apiClientProvider)));
final providerReviewsProvider = FutureProvider.autoDispose.family<List<ReviewModel>, int>((ref, providerId) => ref.watch(reviewsRepositoryProvider).getReviews(providerId: providerId));
