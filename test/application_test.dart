import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hiring_screener/core/models/application.dart';

void main() {
  Map<String, dynamic> appliedData() => {
        'jobId': 'job1',
        'candidateId': 'cand1',
        'companyId': 'company1',
        'jobTitle': 'Senior Frontend Engineer',
        'candidateName': 'Meera Krishnan',
        'status': 'applied',
      };

  Map<String, dynamic> gradedData() => {
        ...appliedData(),
        'status': 'graded',
        'appliedAt': Timestamp.fromDate(DateTime.utc(2026, 12, 10)),
        'dueAt': Timestamp.fromDate(DateTime.utc(2026, 12, 13)),
        'submittedAt': Timestamp.fromDate(DateTime.utc(2026, 12, 12)),
        'resumeUrl': 'https://example.com/resume',
        'repoUrl': 'https://github.com/meera/pulse-board',
        'aiUsageNote': 'Used an AI assistant for test fixtures.',
        'score': 94,
        'feedback': 'Strong structure and tests.',
        'breakdown': [
          {
            'criterion': 'Architecture',
            'points': 29,
            'maxPoints': 30,
            'reason': 'Clean separation of layers.',
          },
          {
            'criterion': 'Tests',
            'points': 37.5,
            'maxPoints': 40,
            'reason': 'Good coverage.',
          },
        ],
      };

  test('a freshly applied application has empty optional fields', () {
    final app = Application.fromMap('job1_cand1', appliedData());

    expect(app.id, 'job1_cand1');
    expect(app.jobId, 'job1');
    expect(app.candidateId, 'cand1');
    expect(app.companyId, 'company1');
    expect(app.jobTitle, 'Senior Frontend Engineer');
    expect(app.candidateName, 'Meera Krishnan');
    expect(app.status, ApplicationStatus.applied);
    expect(app.appliedAt, isNull);
    expect(app.dueAt, isNull);
    expect(app.submittedAt, isNull);
    expect(app.resumeUrl, isNull);
    expect(app.repoUrl, isNull);
    expect(app.aiUsageNote, isNull);
    expect(app.score, isNull);
    expect(app.feedback, isNull);
    expect(app.breakdown, isEmpty);
  });

  test('a graded application reads every field', () {
    final app = Application.fromMap('job1_cand1', gradedData());

    expect(app.status, ApplicationStatus.graded);
    expect(app.appliedAt!.isAtSameMomentAs(DateTime.utc(2026, 12, 10)), isTrue);
    expect(app.dueAt!.isAtSameMomentAs(DateTime.utc(2026, 12, 13)), isTrue);
    expect(
        app.submittedAt!.isAtSameMomentAs(DateTime.utc(2026, 12, 12)), isTrue);
    expect(app.resumeUrl, 'https://example.com/resume');
    expect(app.repoUrl, 'https://github.com/meera/pulse-board');
    expect(app.aiUsageNote, 'Used an AI assistant for test fixtures.');
    expect(app.score, 94.0);
    expect(app.feedback, 'Strong structure and tests.');
  });

  test('breakdown becomes a list of ScoreItem', () {
    final app = Application.fromMap('job1_cand1', gradedData());

    expect(app.breakdown.length, 2);
    expect(app.breakdown[0].criterion, 'Architecture');
    expect(app.breakdown[0].points, 29.0);
    expect(app.breakdown[0].maxPoints, 30.0);
    expect(app.breakdown[1].points, 37.5);
    expect(app.breakdown[1].reason, 'Good coverage.');
  });

  test('toMap leaves out the id, dates and everything the grader writes', () {
    final app = Application.fromMap('job1_cand1', gradedData());

    expect(app.toMap(), {
      'jobId': 'job1',
      'candidateId': 'cand1',
      'companyId': 'company1',
      'jobTitle': 'Senior Frontend Engineer',
      'candidateName': 'Meera Krishnan',
      'status': 'graded',
      'resumeUrl': 'https://example.com/resume',
      'repoUrl': 'https://github.com/meera/pulse-board',
      'aiUsageNote': 'Used an AI assistant for test fixtures.',
    });
  });

  test('toMap leaves out optional fields that are empty', () {
    final app = Application.fromMap('job1_cand1', appliedData());

    expect(app.toMap(), {
      'jobId': 'job1',
      'candidateId': 'cand1',
      'companyId': 'company1',
      'jobTitle': 'Senior Frontend Engineer',
      'candidateName': 'Meera Krishnan',
      'status': 'applied',
    });
  });

  test('an unknown status throws', () {
    final data = appliedData()..['status'] = 'expired';

    expect(() => Application.fromMap('x', data), throwsArgumentError);
  });
}
