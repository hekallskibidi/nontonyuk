import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/watchlist_item.dart';

class WatchlistRemoteDataSource {
  final FirebaseFirestore db;
  WatchlistRemoteDataSource(this.db);

  CollectionReference<Map<String, dynamic>> _col(String uid) =>
      db.collection('users').doc(uid).collection('watchlist');

  Stream<List<WatchlistItem>> watch(String uid) =>
      _col(uid).orderBy('createdAt', descending: true).snapshots().map((s) =>
          s.docs.map((d) => WatchlistItem.fromDoc(d.id, d.data())).toList());

  Stream<bool> watchSaved(String uid, String showId) =>
      _col(uid).doc(showId).snapshots().map((d) => d.exists);

  Future<void> add(String uid, WatchlistItem item) async {
    final ref = _col(uid).doc(item.showId);
    await db.runTransaction((transaction) async {
      final existing = await transaction.get(ref);
      if (existing.exists) return;
      transaction.set(ref, item.toCreateMap());
    });
  }

  Future<void> patch(String uid, String showId, Map<String, dynamic> changes) =>
      _col(uid).doc(showId).update({...changes, 'updatedAt': FieldValue.serverTimestamp()});

  Future<void> remove(String uid, String showId) => _col(uid).doc(showId).delete();
}
