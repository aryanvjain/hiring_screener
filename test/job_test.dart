import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hiring_screener/core/models/job.dart';

void main() {
  Map<String, dynamic> sampleData() => {
        'companyId': 'company1',
        'companyName': 'TechPulse Labs',
        'title': 'Senior Frontend Engineer',
        'description': 'Lead frontend architecture.',
        'level': 'senior',
        'skills': ['React', 'TypeScript'],
        'status': 'open',
        'createdAt': Timestamp.fromDate(DateTime.utc(2026, 12, 10)),
      };

  test('fromMap reads every field', () {
    final job = Job.fromMap('job1', sampleData());

    expect(job.id, 'job1');
    expect(job.companyId, 'company1');
    expect(job.companyName, 'TechPulse Labs');
    expect(job.title, 'Senior Frontend Engineer');
    expect(job.description, 'Lead frontend architecture.');
    expect(job.level, 'senior');
    expect(job.skills, ['React', 'TypeScript']);
    expect(job.status, JobStatus.open);
    expect(
      job.createdAt!.isAtSameMomentAs(DateTime.utc(2026, 12, 10)),
      isTrue,
    );
  });

  test('createdAt is null when it is missing', () {
    final data = sampleData()..remove('createdAt');

    expect(Job.fromMap('job1', data).createdAt, isNull);
  });

  test('a closed job reads as closed', () {
    final data = sampleData()..['status'] = 'closed';

    expect(Job.fromMap('job1', data).status, JobStatus.closed);
  });

  test('toMap leaves out the id and createdAt and uses the enum name', () {
    final job = Job.fromMap('job1', sampleData());

    expect(job.toMap(), {
      'companyId': 'company1',
      'companyName': 'TechPulse Labs',
      'title': 'Senior Frontend Engineer',
      'description': 'Lead frontend architecture.',
      'level': 'senior',
      'skills': ['React', 'TypeScript'],
      'status': 'open',
    });
  });

  test('an unknown status throws', () {
    final data = sampleData()..['status'] = 'generating';

    expect(() => Job.fromMap('job1', data), throwsArgumentError);
  });
}
