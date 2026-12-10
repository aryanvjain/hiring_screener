import 'package:flutter_test/flutter_test.dart';
import 'package:hiring_screener/core/models/project.dart';

void main() {
  test('fromMap reads every field when a starter repo is given', () {
    final project = Project.fromMap('job1', {
      'companyId': 'company1',
      'brief': 'Build a Kanban board.',
      'folderStructure': 'src/\n  components/',
      'starterRepoUrl': 'https://github.com/example/starter',
    });

    expect(project.id, 'job1');
    expect(project.companyId, 'company1');
    expect(project.brief, 'Build a Kanban board.');
    expect(project.folderStructure, 'src/\n  components/');
    expect(project.starterRepoUrl, 'https://github.com/example/starter');
  });

  test('starterRepoUrl is null when it is missing', () {
    final project = Project.fromMap('job1', {
      'companyId': 'company1',
      'brief': 'Build a Kanban board.',
      'folderStructure': 'src/',
    });

    expect(project.starterRepoUrl, isNull);
  });

  test('toMap leaves out the id, and leaves out an empty starterRepoUrl', () {
    const project = Project(
      id: 'job1',
      companyId: 'company1',
      brief: 'Build a Kanban board.',
      folderStructure: 'src/',
    );

    expect(project.toMap(), {
      'companyId': 'company1',
      'brief': 'Build a Kanban board.',
      'folderStructure': 'src/',
    });
  });

  test('toMap keeps starterRepoUrl when it has a value', () {
    const project = Project(
      id: 'job1',
      companyId: 'company1',
      brief: 'b',
      folderStructure: 'f',
      starterRepoUrl: 'https://github.com/example/starter',
    );

    expect(project.toMap()['starterRepoUrl'],
        'https://github.com/example/starter');
  });
}
