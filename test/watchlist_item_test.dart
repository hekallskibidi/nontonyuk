import 'package:flutter_test/flutter_test.dart';
import 'package:nontonyuk_app/app/data/models/show_model.dart';
import 'package:nontonyuk_app/app/data/models/watchlist_item.dart';

void main() {
  group('WatchlistItem', () {
    test('converts TVMaze integer ID to Firestore string document ID', () {
      final item = WatchlistItem.fromShow(const ShowModel(id: 987, name: 'Example'));
      expect(item.showId, '987');
      expect(item.tvmazeId, 987);
      expect(item.status, WatchStatus.toWatch);
    });

    test('normalizes invalid status to to_watch', () {
      expect(WatchStatus.normalize('unknown'), WatchStatus.toWatch);
      expect(WatchStatus.normalize(null), WatchStatus.toWatch);
      expect(WatchStatus.normalize(WatchStatus.completed), WatchStatus.completed);
    });

    test('parses a Firestore document defensively', () {
      final item = WatchlistItem.fromDoc('321', {
        'showId': '321',
        'name': 'Stored show',
        'genres': ['Drama', 1],
        'status': 'watching',
        'note': 'Continue season two',
        'rating': 8,
      });
      expect(item.showId, '321');
      expect(item.tvmazeId, 321);
      expect(item.genres, ['Drama']);
      expect(item.status, WatchStatus.watching);
      expect(item.note, 'Continue season two');
      expect(item.rating, 8.0);
    });
  });
}
