import 'package:flutter_test/flutter_test.dart';
import 'package:nontonyuk_app/app/data/models/show_model.dart';

void main() {
  group('ShowModel.fromJson', () {
    test('parses a complete TVMaze show', () {
      final show = ShowModel.fromJson({
        'id': 123,
        'name': 'Example Show',
        'genres': ['Drama', 'Mystery'],
        'image': {'medium': 'https://example.com/medium.jpg', 'original': 'https://example.com/original.jpg'},
        'rating': {'average': 8.4},
        'premiered': '2024-01-02',
        'status': 'Running',
        'runtime': 45,
        'network': {'name': 'Example Network'},
        'summary': '<p>Summary</p>',
      });

      expect(show.id, 123);
      expect(show.name, 'Example Show');
      expect(show.genres, ['Drama', 'Mystery']);
      expect(show.rating, 8.4);
      expect(show.year, '2024');
      expect(show.network, 'Example Network');
      expect(show.runtime, 45);
    });

    test('handles null and malformed optional fields safely', () {
      final show = ShowModel.fromJson({
        'id': '456',
        'name': 'Minimal Show',
        'genres': ['Drama', 42, null],
        'image': null,
        'rating': {'average': null},
        'network': null,
        'webChannel': {'name': 'Streaming'},
      });

      expect(show.id, 456);
      expect(show.genres, ['Drama']);
      expect(show.imageUrl, isNull);
      expect(show.rating, isNull);
      expect(show.network, 'Streaming');
      expect(show.ratingLabel, 'Belum ada rating');
    });
  });
}
