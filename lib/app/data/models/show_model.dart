class ShowModel {
  final int id;
  final String name;
  final List<String> genres;
  final String? imageUrl;
  final String? imageOriginal;
  final double? rating;
  final String? premiered;
  final String? status;
  final int? runtime;
  final String? network;
  final String? summaryHtml;

  const ShowModel({
    required this.id,
    required this.name,
    this.genres = const [],
    this.imageUrl,
    this.imageOriginal,
    this.rating,
    this.premiered,
    this.status,
    this.runtime,
    this.network,
    this.summaryHtml,
  });

  String get year => (premiered != null && premiered!.length >= 4) ? premiered!.substring(0, 4) : '—';
  String get ratingLabel => rating == null ? 'Belum ada rating' : '★ ${rating!.toStringAsFixed(1)}';
  String get genreLabel => genres.isEmpty ? 'Genre tidak tersedia' : genres.take(2).join(', ');

  static int? _int(Object? v) => v is int ? v : (v is num ? v.toInt() : int.tryParse('$v'));
  static double? _dbl(Object? v) => v is num ? v.toDouble() : double.tryParse('$v');
  static String? _str(Object? v) => (v is String && v.isNotEmpty) ? v : null;

  factory ShowModel.fromJson(Map<String, dynamic> j) {
    final image = j['image'];
    final rating = j['rating'];
    final net = j['network'];
    final web = j['webChannel'];
    String? netName;
    if (net is Map) netName = _str(net['name']);
    if (netName == null && web is Map) netName = _str(web['name']);
    return ShowModel(
      id: _int(j['id']) ?? 0,
      name: _str(j['name']) ?? 'Tanpa judul',
      genres: (j['genres'] is List)
          ? (j['genres'] as List).whereType<String>().toList()
          : const [],
      imageUrl: image is Map ? _str(image['medium']) : null,
      imageOriginal: image is Map ? _str(image['original']) : null,
      rating: rating is Map ? _dbl(rating['average']) : null,
      premiered: _str(j['premiered']),
      status: _str(j['status']),
      runtime: _int(j['runtime']) ?? _int(j['averageRuntime']),
      network: netName,
      summaryHtml: _str(j['summary']),
    );
  }
}
