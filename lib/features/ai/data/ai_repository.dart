import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../auth/data/auth_controller.dart';

/// AI answers take seconds, and the server may retry on a backup model,
/// so these calls wait longer than ordinary API requests.
final _aiOptions = Options(receiveTimeout: const Duration(seconds: 75), sendTimeout: const Duration(seconds: 30));

class AiRepository {
  AiRepository(this._api);
  final ApiClient _api;

  Future<Map<String, dynamic>> quickAsk({required String text, String language = 'ru', int? conversationId, String? city}) async {
    final res = await _api.dio.post('/ai/assistant/quick-ask/', data: {
      'text': text,
      'language': language,
      if (conversationId != null) 'conversation_id': conversationId,
      'city': ?city,
    }, options: _aiOptions);
    return (res.data as Map).cast<String, dynamic>();
  }

  Future<Map<String, dynamic>> analyzeImage({required String filePath, String text = '', String language = 'ru', String? city}) async {
    final form = FormData.fromMap({
      'text': text,
      'language': language,
      'city': ?city,
      'image': await MultipartFile.fromFile(filePath, filename: filePath.split(RegExp(r'[\\/]')).last),
    });
    final res = await _api.dio.post('/ai/vision/analyze/', data: form, options: _aiOptions);
    return (res.data as Map).cast<String, dynamic>();
  }

  Future<List<dynamic>> getAnalyses() async {
    final res = await _api.dio.get('/ai/vision/analyses/');
    final d = res.data;
    if (d is List) return d;
    return (d['results'] as List?) ?? [];
  }

  Future<Map<String, dynamic>> createPriceEstimate(Map<String, dynamic> payload) async {
    final res = await _api.dio.post('/ai/price-estimates/create/', data: payload);
    return (res.data as Map).cast<String, dynamic>();
  }

  /// The user's AI chats and photo analyses, newest first.
  Future<List<Map<String, dynamic>>> getConversations() async {
    final res = await _api.dio.get('/ai/assistant/conversations/');
    final d = res.data;
    final list = d is List ? d : ((d is Map ? d['results'] as List? : null) ?? const []);
    return list.map((e) => (e as Map).cast<String, dynamic>()).toList();
  }

  Future<Map<String, dynamic>> getConversation(int id) async {
    final res = await _api.dio.get('/ai/assistant/conversations/$id/');
    return (res.data as Map).cast<String, dynamic>();
  }

  Future<List<dynamic>> getPriceEstimates() async {
    final res = await _api.dio.get('/ai/price-estimates/');
    final d = res.data;
    if (d is List) return d;
    return (d['results'] as List?) ?? [];
  }
}

final aiRepositoryProvider = Provider<AiRepository>((ref) => AiRepository(ref.watch(apiClientProvider)));

final aiConversationsProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>(
  (ref) => ref.watch(aiRepositoryProvider).getConversations(),
);
