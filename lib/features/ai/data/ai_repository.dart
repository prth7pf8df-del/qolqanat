import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../auth/data/auth_controller.dart';

class AiRepository {
  AiRepository(this._api);
  final ApiClient _api;

  // The server may try a second model when the first is overloaded, so an
  // AI answer can take up to a minute: longer than the default 20 s.
  static final _aiOptions = Options(receiveTimeout: const Duration(seconds: 75));

  Future<Map<String, dynamic>> quickAsk({required String text, String language = 'ru', int? conversationId}) async {
    final res = await _api.dio.post('/ai/assistant/quick-ask/', data: {
      'text': text,
      'language': language,
      if (conversationId != null) 'conversation_id': conversationId,
    }, options: _aiOptions);
    return (res.data as Map).cast<String, dynamic>();
  }

  Future<Map<String, dynamic>> analyzeImage({required String filePath, String text = '', String language = 'ru'}) async {
    final form = FormData.fromMap({
      'text': text,
      'language': language,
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
    final res = await _api.dio.post('/ai/price-estimates/create/', data: payload, options: _aiOptions);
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
