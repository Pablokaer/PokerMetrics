import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../models/dashboard_model.dart';

final selectedPeriodProvider = StateProvider<String>((ref) => '30D');

final dashboardProvider = FutureProvider.autoDispose<DashboardModel>((ref) async {
  final dio    = ref.watch(dioProvider);
  final period = ref.watch(selectedPeriodProvider);
  final resp   = await dio.get('/dashboard', queryParameters: {'period': period});
  return DashboardModel.fromJson(resp.data['data'] as Map<String, dynamic>);
});
