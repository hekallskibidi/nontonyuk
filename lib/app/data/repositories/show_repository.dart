import 'package:dio/dio.dart';
import '../../core/errors/error_mapper.dart';
import '../../core/errors/failures.dart';
import '../models/episode_model.dart';
import '../models/show_model.dart';
import '../remote/show_remote_data_source.dart';

class ShowRepository {
  final ShowRemoteDataSource remote;
  ShowRepository(this.remote);

  Future<List<ShowModel>> catalog() => _guard(() => remote.catalog());
  Future<List<ShowModel>> search(String q, {CancelToken? token}) =>
      _guard(() => remote.search(q, cancelToken: token));
  Future<ShowModel> detail(int id) => _guard(() => remote.detail(id));
  Future<List<EpisodeModel>> episodes(int id) => _guard(() => remote.episodes(id));

  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on RequestCancelled {
      rethrow;
    } catch (e) {
      if (e is DioException && e.type == DioExceptionType.cancel) throw const RequestCancelled();
      if (e is Failure) rethrow;
      throw ErrorMapper.fromDio(e);
    }
  }
}
