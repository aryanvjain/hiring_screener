import 'package:flutter_test/flutter_test.dart';
import 'package:hiring_screener/core/models/score_item.dart';

void main() {
  test('fromMap reads every field and accepts whole numbers', () {
    final item = ScoreItem.fromMap({
      'criterion': 'Tests',
      'points': 9,
      'maxPoints': 10.0,
      'reason': 'Good coverage of the main flows.',
    });

    expect(item.criterion, 'Tests');
    expect(item.points, 9.0);
    expect(item.maxPoints, 10.0);
    expect(item.reason, 'Good coverage of the main flows.');
  });

  test('toMap followed by fromMap gives the same values back', () {
    const original = ScoreItem(
      criterion: 'Error handling',
      points: 4,
      maxPoints: 10,
      reason: 'No try/catch around network calls.',
    );

    final copy = ScoreItem.fromMap(original.toMap());

    expect(copy.criterion, original.criterion);
    expect(copy.points, original.points);
    expect(copy.maxPoints, original.maxPoints);
    expect(copy.reason, original.reason);
  });
}
