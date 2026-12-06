import '../../core/errors/error_mapper.dart';
import '../../core/errors/failures.dart';
import '../models/watchlist_item.dart';
import '../remote/watchlist_remote_data_source.dart';

class WatchlistRepository {
  final WatchlistRemoteDataSource remote;
  WatchlistRepository(this.remote);

  Stream<List<WatchlistItem>> watch(String uid) =>
      remote.watch(uid).handleError((Object e) => throw ErrorMapper.fromFirestore(e));

  Stream<bool> watchSaved(String uid, String showId) =>
      remote.watchSaved(uid, showId).handleError((Object e) => throw ErrorMapper.fromFirestore(e));

  Future<void> add(String uid, WatchlistItem item) => _guard(() => remote.add(uid, item));
  Future<void> status(String uid, String showId, String status) =>
      _guard(() => remote.patch(uid, showId, {'status': status}));
  Future<void> note(String uid, String showId, String note) =>
      _guard(() => remote.patch(uid, showId, {'note': note.length > 2000 ? note.substring(0, 2000) : note}));
  Future<void> remove(String uid, String showId) => _guard(() => remote.remove(uid, showId));

  Future<void> _guard(Future<void> Function() run) async {
    try {
      await run();
    } catch (e) {
      if (e is Failure) rethrow;
      throw ErrorMapper.fromFirestore(e);
    }
  }
}
