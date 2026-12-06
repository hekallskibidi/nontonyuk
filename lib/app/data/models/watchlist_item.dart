import 'package:cloud_firestore/cloud_firestore.dart';
import 'show_model.dart';

class WatchStatus {
  static const toWatch = 'to_watch';
  static const watching = 'watching';
  static const completed = 'completed';
  static const values = [toWatch, watching, completed];
  static const labels = {
    toWatch: 'Mau ditonton',
    watching: 'Sedang ditonton',
    completed: 'Selesai',
  };
  static String label(String v) => labels[v] ?? 'Mau ditonton';
  static String normalize(String? v) => values.contains(v) ? v! : toWatch;
}

class WatchlistItem {
  final String showId;
  final String name;
  final String? imageUrl;
  final List<String> genres;
  final String? summary;
  final String? premiered;
  final double? rating;
  final String status;
  final String note;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const WatchlistItem({
    required this.showId,
    required this.name,
    this.imageUrl,
    this.genres = const [],
    this.summary,
    this.premiered,
    this.rating,
    this.status = WatchStatus.toWatch,
    this.note = '',
    this.createdAt,
    this.updatedAt,
  });

  int? get tvmazeId => int.tryParse(showId);
  String get year => (premiered != null && premiered!.length >= 4) ? premiered!.substring(0, 4) : '-';
  String get genreLabel => genres.isEmpty ? 'Genre tidak tersedia' : genres.take(2).join(', ');

  static String? _cut(String? v, int max) =>
      (v == null || v.isEmpty) ? null : (v.length > max ? v.substring(0, max) : v);

  /// Kontrak rules: showId String == docId, 11 field wajib, null eksplisit, timestamp server.
  factory WatchlistItem.fromShow(ShowModel s) {
    final r = s.rating;
    return WatchlistItem(
      showId: s.id.toString(),
      name: s.name.isEmpty ? 'Tanpa judul' : (s.name.length > 300 ? s.name.substring(0, 300) : s.name),
      imageUrl: _cut(s.imageUrl ?? s.imageOriginal, 2048),
      genres: s.genres.take(30).toList(),
      summary: _cut(s.summaryHtml, 20000),
      premiered: _cut(s.premiered, 32),
      rating: (r != null && r >= 0 && r <= 10) ? r : null,
      status: WatchStatus.toWatch,
      note: '',
    );
  }

  Map<String, dynamic> toCreateMap() => {
        'showId': showId,
        'name': name,
        'imageUrl': imageUrl,
        'genres': genres,
        'summary': summary,
        'premiered': premiered,
        'rating': rating,
        'status': status,
        'note': note,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

  factory WatchlistItem.fromDoc(String docId, Map<String, dynamic> j) {
    DateTime? ts(Object? v) => v is Timestamp ? v.toDate() : null;
    double? dbl(Object? v) => v is num ? v.toDouble() : null;
    return WatchlistItem(
      showId: j['showId'] is String ? j['showId'] as String : docId,
      name: j['name'] is String ? j['name'] as String : 'Tanpa judul',
      imageUrl: j['imageUrl'] is String ? j['imageUrl'] as String : null,
      genres: j['genres'] is List ? (j['genres'] as List).whereType<String>().toList() : const [],
      summary: j['summary'] is String ? j['summary'] as String : null,
      premiered: j['premiered'] is String ? j['premiered'] as String : null,
      rating: dbl(j['rating']),
      status: WatchStatus.normalize(j['status'] as String?),
      note: j['note'] is String ? j['note'] as String : '',
      createdAt: ts(j['createdAt']),
      updatedAt: ts(j['updatedAt']),
    );
  }
}
