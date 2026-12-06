class EpisodeModel {
  final int id;
  final String name;
  final int? season;
  final int? number;
  final String? airdate;
  final int? runtime;

  const EpisodeModel({
    required this.id,
    required this.name,
    this.season,
    this.number,
    this.airdate,
    this.runtime,
  });

  String get code => 'S${season ?? '?'} E${number ?? '?'}';
  String get meta => [
        if (airdate != null) airdate!,
        if (runtime != null) '$runtime mnt',
      ].join(' • ');

  factory EpisodeModel.fromJson(Map<String, dynamic> j) {
    int? toInt(Object? v) => v is int ? v : (v is num ? v.toInt() : null);
    return EpisodeModel(
      id: toInt(j['id']) ?? 0,
      name: (j['name'] is String && (j['name'] as String).isNotEmpty) ? j['name'] as String : 'Tanpa judul',
      season: toInt(j['season']),
      number: toInt(j['number']),
      airdate: j['airdate'] is String ? j['airdate'] as String : null,
      runtime: toInt(j['runtime']),
    );
  }
}
