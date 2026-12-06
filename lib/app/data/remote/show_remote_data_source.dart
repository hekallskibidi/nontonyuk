import 'package:dio/dio.dart';
import '../../core/network/dio_client.dart';
import '../models/episode_model.dart';
import '../models/show_model.dart';

class ShowRemoteDataSource {
  final DioClient client;
  ShowRemoteDataSource(this.client);

  Future<List<ShowModel>> catalog({int page = 0}) async {
    final r = await client.dio.get('/shows', queryParameters: {'page': page});
    return _list(r.data);
  }

  Future<List<ShowModel>> search(String query, {CancelToken? cancelToken}) async {
    final r = await client.dio.get('/search/shows',
        queryParameters: {'q': query}, cancelToken: cancelToken);
    final data = r.data;
    if (data is! List) return const [];
    return data
        .whereType<Map>()
        .where((e) => e['show'] is Map)
        .map((e) => ShowModel.fromJson(Map<String, dynamic>.from(e['show'] as Map)))
        .where((s) => s.id != 0)
        .toList();
  }

  Future<ShowModel> detail(int id) async {
    final r = await client.dio.get('/shows/$id');
    return ShowModel.fromJson(Map<String, dynamic>.from(r.data as Map));
  }

  Future<List<EpisodeModel>> episodes(int showId) async {
    final r = await client.dio.get('/shows/$showId/episodes');
    if (r.data is! List) return const [];
    return (r.data as List)
        .whereType<Map>()
        .map((e) => EpisodeModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  List<ShowModel> _list(Object? data) {
    if (data is! List) return const [];
    return data
        .whereType<Map>()
        .map((e) => ShowModel.fromJson(Map<String, dynamic>.from(e)))
        .where((s) => s.id != 0)
        .toList();
  }
}
