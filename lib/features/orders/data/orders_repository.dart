import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../auth/data/auth_controller.dart';

class OrderModel {
  final int id;
  final int customerId;
  final String customerName;
  final String customerPhone;
  final int providerId;
  final String providerName;
  final String? providerAvatar;
  final double providerRating;
  final int serviceId;
  final String serviceName;
  final String categoryName;
  final String addressText;
  /// Exact point the customer picked, from the saved address.
  final double? addressLat;
  final double? addressLng;
  final String description;
  final String? scheduledDate;
  final String? scheduledTime;
  final double price;
  final String status;
  final String? cancelReason;
  final String createdAt;
  final List<String> photoUrls;
  final bool hasReview;
  final List<Map<String, dynamic>> statusHistory;

  OrderModel({
    required this.id, required this.customerId, required this.customerName, required this.customerPhone,
    required this.providerId, required this.providerName, required this.serviceId, required this.serviceName,
    required this.categoryName, required this.addressText, required this.description, required this.price,
    required this.status, required this.createdAt, required this.photoUrls, required this.hasReview,
    required this.statusHistory, this.providerAvatar, this.providerRating = 0, this.scheduledDate, this.scheduledTime, this.cancelReason,
    this.addressLat, this.addressLng,
  });

  factory OrderModel.fromJson(Map<String, dynamic> j) {
    final provider = (j['provider_detail'] as Map?)?.cast<String, dynamic>() ?? {};
    final service = (j['service_detail'] as Map?)?.cast<String, dynamic>() ?? {};
    final addr = (j['address_detail'] as Map?)?.cast<String, dynamic>();
    final photos = (j['photos'] as List? ?? []).map((e) => (e['image'] ?? '').toString()).where((e) => e.isNotEmpty).toList();
    final history = (j['status_history'] as List? ?? []).map((e) => (e as Map).cast<String, dynamic>()).toList();
    return OrderModel(
      id: j['id'],
      customerId: j['customer'] ?? 0,
      customerName: j['customer_name'] ?? '',
      customerPhone: j['customer_phone'] ?? '',
      providerId: j['provider'] ?? 0,
      providerName: provider['display_name'] ?? '',
      providerAvatar: provider['avatar'],
      providerRating: double.tryParse(provider['rating_avg']?.toString() ?? '0') ?? 0,
      serviceId: j['service'] ?? 0,
      serviceName: service['name'] ?? '',
      categoryName: service['category_name'] ?? '',
      addressText: (j['address_text'] ?? '').toString().isNotEmpty ? j['address_text'] : (addr?['street'] != null ? '${addr?['city'] ?? ''}, ${addr?['street'] ?? ''}' : ''),
      addressLat: (addr?['latitude'] as num?)?.toDouble(),
      addressLng: (addr?['longitude'] as num?)?.toDouble(),
      description: j['description'] ?? '',
      scheduledDate: j['scheduled_date']?.toString(),
      scheduledTime: j['scheduled_time']?.toString(),
      price: double.tryParse(j['price']?.toString() ?? '0') ?? 0,
      status: j['status'] ?? 'pending',
      cancelReason: j['cancel_reason'],
      createdAt: j['created_at'] ?? '',
      photoUrls: photos,
      hasReview: j['has_review'] ?? false,
      statusHistory: history,
    );
  }
}

class OrdersRepository {
  OrdersRepository(this._api);
  final ApiClient _api;

  Future<List<OrderModel>> getMyOrders({String? status, bool asProvider = false}) async {
    final path = asProvider ? '/provider/orders/' : '/orders/';
    final res = await _api.dio.get(path, queryParameters: {if (status != null) 'status': status});
    return _unwrapList(res.data).map((e) => OrderModel.fromJson(e)).toList();
  }

  Future<OrderModel> getOrder(int id) async {
    final res = await _api.dio.get('/orders/$id/');
    return OrderModel.fromJson(res.data);
  }

  Future<OrderModel> createOrder({
    required int providerId,
    required int serviceId,
    required int providerServiceId,
    required String addressText,
    int? addressId,
    required String description,
    String? scheduledDate,
    String? scheduledTime,
    List<String>? photoPaths,
    int? analysisId,
    int? propertyId,
    int? equipmentId,
    bool isEmergency = false,
  }) async {
    final form = FormData.fromMap({
      'provider': providerId,
      'service': serviceId,
      'provider_service': providerServiceId,
      'address_text': addressText,
      if (addressId != null) 'address': addressId,
      'description': description,
      if (scheduledDate != null && scheduledDate.isNotEmpty) 'scheduled_date': scheduledDate,
      if (scheduledTime != null && scheduledTime.isNotEmpty) 'scheduled_time': scheduledTime,
      if (analysisId != null) 'ai_analysis': analysisId,
      if (propertyId != null) 'property': propertyId,
      if (equipmentId != null) 'equipment': equipmentId,
      'is_emergency': isEmergency,
      if (photoPaths != null)
        'photos': [for (final p in photoPaths) await MultipartFile.fromFile(p, filename: p.split(RegExp(r'[\\/]')).last)],
    });
    final res = await _api.dio.post('/orders/', data: form);
    return OrderModel.fromJson(res.data);
  }

  Future<OrderModel> updateStatus(int orderId, String status, {String? note}) async {
    final res = await _api.dio.post('/orders/$orderId/status/', data: {'status': status, 'note': note ?? ''});
    return OrderModel.fromJson(res.data);
  }
}

List<dynamic> _unwrapList(dynamic data) {
  if (data is List) return data;
  if (data is Map && data['results'] is List) return data['results'] as List;
  return [];
}

final ordersRepositoryProvider = Provider<OrdersRepository>((ref) => OrdersRepository(ref.watch(apiClientProvider)));
final myOrdersProvider = FutureProvider.autoDispose.family<List<OrderModel>, String>((ref, key) {
  // key format: "customer:all" or "provider:pending" etc.
  final parts = key.split(':');
  final asProvider = parts[0] == 'provider';
  final status = parts.length > 1 && parts[1] != 'all' ? parts[1] : null;
  return ref.watch(ordersRepositoryProvider).getMyOrders(status: status, asProvider: asProvider);
});
final orderDetailProvider = FutureProvider.autoDispose.family<OrderModel, int>((ref, id) => ref.watch(ordersRepositoryProvider).getOrder(id));
