import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'models/job.dart';
import 'models/project.dart';

/// The real version of the company's jobs data. It listens to Firestore and
/// keeps the signed in company's jobs and projects in memory, so screens can
/// read them straight away and rebuild when something changes.
///
/// Firestore collections used:
///   jobs/{jobId}      one document per role the company posted
///   projects/{jobId}  the take-home project for that role (same id)
class JobStore extends ChangeNotifier {
  JobStore._();
  static final JobStore instance = JobStore._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  String? _companyId;
  String _companyName = '';
  bool _loaded = false;
  List<Job> _jobs = [];
  final Map<String, Project> _projects = {};
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _jobsSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _projectsSub;

  /// The company's name, taken from its `users` document.
  String get companyName => _companyName;

  /// False until the first list of jobs has arrived from Firestore.
  bool get isLoaded => _loaded;

  List<Job> get jobs => List.unmodifiable(_jobs);

  Job? getJobById(String? jobId) {
    if (jobId == null) return _jobs.isNotEmpty ? _jobs.first : null;
    for (final job in _jobs) {
      if (job.id == jobId) return job;
    }
    return null;
  }

  Project? getProjectForJob(String jobId) => _projects[jobId];

  /// Call this when the company screens open. It finds out who is signed in
  /// and starts listening. Calling it again for the same person does nothing,
  /// and for a different person it switches over.
  Future<void> ensureStarted() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    if (user.uid == _companyId) return;

    stop();
    _companyId = user.uid;

    final doc = await _db.collection('users').doc(user.uid).get();
    _companyName = (doc.data()?['name'] as String?) ?? '';

    // Someone else may have signed in while we waited.
    if (_companyId != user.uid) return;
    _subscribe(user.uid);
    notifyListeners();
  }

  void _subscribe(String companyId) {
    _jobsSub = _db
        .collection('jobs')
        .where('companyId', isEqualTo: companyId)
        .snapshots()
        .listen((snap) {
      final now = DateTime.now();
      final list =
          snap.docs.map((d) => Job.fromMap(d.id, d.data())).toList();
      // Newest first. A job that was just created has no server time yet.
      list.sort((a, b) => (b.createdAt ?? now).compareTo(a.createdAt ?? now));
      _jobs = list;
      _loaded = true;
      notifyListeners();
    }, onError: (Object e) => debugPrint('JobStore jobs error: $e'));

    _projectsSub = _db
        .collection('projects')
        .where('companyId', isEqualTo: companyId)
        .snapshots()
        .listen((snap) {
      _projects
        ..clear()
        ..addAll({
          for (final d in snap.docs) d.id: Project.fromMap(d.id, d.data()),
        });
      notifyListeners();
    }, onError: (Object e) => debugPrint('JobStore projects error: $e'));
  }

  /// Saves a new role and its project. Both documents are written together, so
  /// you never get a job without a project. Throws if saving fails.
  Future<Job> createRole({
    required String title,
    required String description,
    required String level,
    required List<String> skills,
    required Project project,
  }) async {
    await ensureStarted();
    final companyId = _companyId;
    if (companyId == null) throw StateError('Not signed in');

    final jobRef = _db.collection('jobs').doc();
    final job = Job(
      id: jobRef.id,
      companyId: companyId,
      companyName: _companyName,
      title: title.trim(),
      description: description.trim(),
      level: level,
      skills: skills,
      status: JobStatus.open,
    );
    final jobProject = Project(
      id: jobRef.id,
      companyId: companyId,
      brief: project.brief,
      folderStructure: project.folderStructure,
      starterRepoUrl: project.starterRepoUrl,
    );

    final batch = _db.batch();
    batch.set(jobRef, {
      ...job.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
    batch.set(_db.collection('projects').doc(jobRef.id), jobProject.toMap());
    await batch.commit().timeout(const Duration(seconds: 15));
    return job;
  }

  /// Roles are closed, never deleted.
  Future<void> closeRole(String jobId) {
    return _db
        .collection('jobs')
        .doc(jobId)
        .update({'status': JobStatus.closed.name});
  }

  /// Stops listening and forgets everything. Use it when someone signs out.
  void stop() {
    _jobsSub?.cancel();
    _projectsSub?.cancel();
    _jobsSub = null;
    _projectsSub = null;
    _companyId = null;
    _companyName = '';
    _loaded = false;
    _jobs = [];
    _projects.clear();
  }
}
