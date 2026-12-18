import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../auth/data/auth_controller.dart';

class HomeRepository {
  HomeRepository(this._api);
  final ApiClient _api;

  Future<List<Map<String, dynamic>>> getProperties() async {
    final res = await _api.dio.get('/home/properties/');
    final d = res.data;
    final list = d is List ? d : (d['results'] as List? ?? []);
    return list.map((e) => (e as Map).cast<String, dynamic>()).toList();
  }

  Future<Map<String, dynamic>> createProperty(Map<String, dynamic> data) async {
    final res = await _api.dio.post('/home/properties/', data: data);
    return (res.data as Map).cast<String, dynamic>();
  }

  Future<Map<String, dynamic>> createEquipment(Map<String, dynamic> data) async {
    final res = await _api.dio.post('/home/equipment/', data: data);
    return (res.data as Map).cast<String, dynamic>();
  }

  Future<Map<String, dynamic>> createReminder(Map<String, dynamic> data) async {
    final res = await _api.dio.post('/home/reminders/', data: data);
    return (res.data as Map).cast<String, dynamic>();
  }

  Future<Map<String, dynamic>> createMaintenanceRecord(Map<String, dynamic> data) async {
    final res = await _api.dio.post('/home/maintenance-records/', data: data);
    return (res.data as Map).cast<String, dynamic>();
  }

  Future<void> checkDueReminders() async {
    await _api.dio.post('/home/reminders/check-due/');
  }
}

final homeRepositoryProvider = Provider<HomeRepository>((ref) => HomeRepository(ref.watch(apiClientProvider)));
final propertiesProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) => ref.watch(homeRepositoryProvider).getProperties());
