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
  Future<PaymentModel> create(int orderId, String method, {int? cardId}) async {
    final res = await _api.dio.post('/payments/create/', data: {'order': orderId, 'method': method, if (cardId != null) 'card': cardId});
    return PaymentModel.fromJson(res.data);
  }
  Future<PaymentModel> pay(int paymentId) async {
    final res = await _api.dio.post('/payments/$paymentId/pay/');
    return PaymentModel.fromJson(res.data);
  }
  Future<List<SavedCardModel>> getCards() async {
    final res = await _api.dio.get('/payments/cards/');
    return _unwrapList(res.data).map((e) => SavedCardModel.fromJson((e as Map).cast<String, dynamic>())).toList();
  }
  /// Only what a receipt shows goes to the server: the full number and CVV
  /// never leave the phone (the server refuses them).
  Future<SavedCardModel> addCard({required String bank, required String brand, required String last4}) async {
    final res = await _api.dio.post('/payments/cards/', data: {'bank': bank, 'brand': brand, 'last4': last4});
    return SavedCardModel.fromJson((res.data as Map).cast<String, dynamic>());
  }
  Future<void> makeDefault(int id) => _api.dio.patch('/payments/cards/$id/', data: {'is_default': true});
  Future<void> deleteCard(int id) => _api.dio.delete('/payments/cards/$id/');
}

class SavedCardModel {
  final int id; final String bank; final String brand; final String last4; final int? expMonth; final int? expYear; final bool isDefault; final bool isTest;
  SavedCardModel({required this.id, this.bank = '', required this.brand, required this.last4, this.expMonth, this.expYear, required this.isDefault, required this.isTest});
  factory SavedCardModel.fromJson(Map<String, dynamic> j) => SavedCardModel(
    id: j['id'], bank: (j['bank'] ?? '').toString(), brand: (j['brand'] ?? 'other').toString(), last4: (j['last4'] ?? '').toString(),
    expMonth: (j['exp_month'] as num?)?.toInt(), expYear: (j['exp_year'] as num?)?.toInt(),
    isDefault: j['is_default'] == true, isTest: j['is_test'] != false,
  );
  /// 'MM/YY', or null for cards saved without an expiry.
  String? get expiry => expMonth == null || expYear == null
      ? null
      : '${expMonth.toString().padLeft(2, '0')}/${(expYear! % 100).toString().padLeft(2, '0')}';
  /// The bank's own name, or null for "other bank" and cards without one.
  String? get bankName => kzBanks[bank];
  String get brandName => const {'visa': 'Visa', 'mastercard': 'Mastercard', 'mir': 'Мир', 'unionpay': 'UnionPay'}[brand] ?? 'Card';
}

/// Banks in Kazakhstan that issue cards, by the code the server keeps.
/// Their names are the same in every language; "other" is translated.
const kzBanks = <String, String>{
  'kaspi': 'Kaspi Bank',
  'halyk': 'Halyk Bank',
  'freedom': 'Freedom Bank',
  'jusan': 'Jusan Bank',
  'forte': 'ForteBank',
  'bcc': 'Bank CenterCredit',
  'homecredit': 'Home Credit Bank',
  'bereke': 'Bereke Bank',
  'eurasian': 'Eurasian Bank',
  'otbasy': 'Otbasy Bank',
  'rbk': 'Bank RBK',
  'altyn': 'Altyn Bank',
};

/// Card brand from the first digits, or 'other'.
String cardBrandOf(String digits) {
  if (digits.startsWith('4')) return 'visa';
  final two = digits.length >= 2 ? int.parse(digits.substring(0, 2)) : -1;
  final four = digits.length >= 4 ? int.parse(digits.substring(0, 4)) : -1;
  if (four >= 2200 && four <= 2204) return 'mir';
  if ((two >= 51 && two <= 55) || (four >= 2221 && four <= 2720)) return 'mastercard';
  if (digits.startsWith('62')) return 'unionpay';
  return 'other';
}

/// Luhn checksum, used by every card network.
bool luhnValid(String digits) {
  if (digits.length < 13 || digits.length > 19) return false;
  var sum = 0;
  for (var i = 0; i < digits.length; i++) {
    var d = int.parse(digits[digits.length - 1 - i]);
    if (i.isOdd) {
      d *= 2;
      if (d > 9) d -= 9;
    }
    sum += d;
  }
  return sum % 10 == 0;
}

List<dynamic> _unwrapList(dynamic d){ if(d is List) return d; if(d is Map && d['results'] is List) return d['results']; return []; }
final paymentsRepositoryProvider = Provider<PaymentsRepository>((ref) => PaymentsRepository(ref.watch(apiClientProvider)));
final paymentsListProvider = FutureProvider.autoDispose<List<PaymentModel>>((ref) => ref.watch(paymentsRepositoryProvider).getPayments());
final savedCardsProvider = FutureProvider.autoDispose<List<SavedCardModel>>((ref) => ref.watch(paymentsRepositoryProvider).getCards());
