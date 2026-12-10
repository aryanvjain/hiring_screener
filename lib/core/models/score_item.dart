/// One line of a grading breakdown: a rubric criterion, the points earned for it
/// and the AI's reason. A list of these sits in `applications.breakdown`.
/// It has no document ID because it lives inside a list.
class ScoreItem {
  final String criterion;
  final double points;
  final double maxPoints;
  final String reason;

  const ScoreItem({
    required this.criterion,
    required this.points,
    required this.maxPoints,
    required this.reason,
  });

  factory ScoreItem.fromMap(Map<String, dynamic> data) {
    return ScoreItem(
      criterion: data['criterion'] as String,
      // Firestore may send a whole number as int or a decimal as double.
      points: (data['points'] as num).toDouble(),
      maxPoints: (data['maxPoints'] as num).toDouble(),
      reason: data['reason'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'criterion': criterion,
      'points': points,
      'maxPoints': maxPoints,
      'reason': reason,
    };
  }
}
