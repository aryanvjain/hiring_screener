import 'package:cloud_firestore/cloud_firestore.dart';

/// Whether a job still accepts new applicants.
/// Stored in Firestore as the text "open" or "closed".
enum JobStatus { open, closed }

/// One document in the `jobs` collection. The document ID is the job ID.
class Job {
  final String id;
  final String companyId;
  final String companyName;
  final String title;
  final String description;
  final String level;
  final List<String> skills;
  final JobStatus status;
  final DateTime? createdAt;

  const Job({
    required this.id,
    required this.companyId,
    required this.companyName,
    required this.title,
    required this.description,
    required this.level,
    required this.skills,
    required this.status,
    this.createdAt,
  });

  factory Job.fromMap(String id, Map<String, dynamic> data) {
    return Job(
      id: id,
      companyId: data['companyId'] as String,
      companyName: data['companyName'] as String,
      title: data['title'] as String,
      description: data['description'] as String,
      level: data['level'] as String,
      skills: List<String>.from(data['skills'] as List),
      status: JobStatus.values.byName(data['status'] as String),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  /// The id is the document's address, so it is not part of the map.
  /// `createdAt` is set by the server, so it is left out.
  Map<String, dynamic> toMap() {
    return {
      'companyId': companyId,
      'companyName': companyName,
      'title': title,
      'description': description,
      'level': level,
      'skills': skills,
      'status': status.name,
    };
  }
}
