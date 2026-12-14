import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../auth/data/auth_controller.dart';

class PaymentModel {
  final int id; final int orderId; final double amount; final String method; final String status; final bool isTest; final String note; final String createdAt;
  PaymentModel({required this.id, required this.orderId, required this.amount, required this.method, required this.status, required this.isTest, required this.note, required this.createdAt});
  factory PaymentModel.fromJson(Map<String, dynamic> j) => PaymentModel(
    id: j['id'], orderId: j['order'] ?? j['order_id'] ?? 0, amount: double.tryParse(j['amount']?.toString() ?? '0') ?? 0,
    method: j['method'] ?? '', status: j['status'] ?? '', isTest: j['is_test'] ?? true, note: j['note'] ?? '', createdAt: j['created_at'] ?? '',
  );
}

class PaymentsRepository {
  PaymentsRepository(this._api); final ApiClient _api;
  Future<List<PaymentModel>> getPayments() async {
    final res = await _api.dio.get('/payments/');
    final list = _unwrapList(res.data);
    return list.map((e) => PaymentModel.fromJson(e)).toList();
  }
  Future<PaymentModel> create(int orderId, String method) async {
    final res = await _api.dio.post('/payments/create/', data: {'order': orderId, 'method': method});
    return PaymentModel.fromJson(res.data);
  }
  Future<PaymentModel> pay(int paymentId) async {
    final res = await _api.dio.post('/payments/$paymentId/pay/');
    return PaymentModel.fromJson(res.data);
  }
}
List<dynamic> _unwrapList(dynamic d){ if(d is List) return d; if(d is Map && d['results'] is List) return d['results']; return []; }
final paymentsRepositoryProvider = Provider<PaymentsRepository>((ref) => PaymentsRepository(ref.watch(apiClientProvider)));
final paymentsListProvider = FutureProvider.autoDispose<List<PaymentModel>>((ref) => ref.watch(paymentsRepositoryProvider).getPayments());
