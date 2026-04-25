import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../models/tournament_model.dart';

final tournamentsProvider = FutureProvider.autoDispose<TournamentPagedResponse>((ref) async {
  final dio  = ref.watch(dioProvider);
  final resp = await dio.get('/tournaments', queryParameters: {'page': 0, 'size': 50});
  return TournamentPagedResponse.fromJson(resp.data['data'] as Map<String, dynamic>);
});

final tournamentDetailProvider =
    FutureProvider.autoDispose.family<TournamentModel, String>((ref, id) async {
  final dio  = ref.watch(dioProvider);
  final resp = await dio.get('/tournaments/$id');
  return TournamentModel.fromJson(resp.data['data'] as Map<String, dynamic>);
});

class AddTournamentNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> add(Map<String, dynamic> data) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final dio = ref.read(dioProvider);
      await dio.post('/tournaments', data: data);
      ref.invalidate(tournamentsProvider);
    });
  }

  Future<void> update(String id, Map<String, dynamic> data) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final dio = ref.read(dioProvider);
      await dio.put('/tournaments/$id', data: data);
      ref.invalidate(tournamentsProvider);
    });
  }

  Future<void> delete(String id) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final dio = ref.read(dioProvider);
      await dio.delete('/tournaments/$id');
      ref.invalidate(tournamentsProvider);
    });
  }
}

final tournamentActionsProvider =
    AsyncNotifierProvider<AddTournamentNotifier, void>(AddTournamentNotifier.new);
