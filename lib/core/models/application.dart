import 'package:cloud_firestore/cloud_firestore.dart';

import 'score_item.dart';

/// Where an application stands.
/// Stored in Firestore as the text "applied", "submitted" or "graded".
enum ApplicationStatus { applied, submitted, graded }

/// One document in the `applications` collection.
/// The document ID is `jobId_candidateId`, so a candidate can apply to a job only once.
class Application {
  final String id;
  final String jobId;
  final String candidateId;
  final String companyId;
  final String jobTitle;
  final String candidateName;
  final ApplicationStatus status;
  final DateTime? appliedAt;
  final DateTime? dueAt;
  final DateTime? submittedAt;
  final String? resumeUrl;
  final String? repoUrl;
  final String? aiUsageNote;
  final double? score;
  final String? feedback;
  final List<ScoreItem> breakdown;

  const Application({
    required this.id,
    required this.jobId,
    required this.candidateId,
    required this.companyId,
    required this.jobTitle,
    required this.candidateName,
    required this.status,
    this.appliedAt,
    this.dueAt,
    this.submittedAt,
    this.resumeUrl,
    this.repoUrl,
    this.aiUsageNote,
    this.score,
    this.feedback,
    this.breakdown = const [],
  });

  factory Application.fromMap(String id, Map<String, dynamic> data) {
    return Application(
      id: id,
      jobId: data['jobId'] as String,
      candidateId: data['candidateId'] as String,
      companyId: data['companyId'] as String,
      jobTitle: data['jobTitle'] as String,
      candidateName: data['candidateName'] as String,
      status: ApplicationStatus.values.byName(data['status'] as String),
      appliedAt: (data['appliedAt'] as Timestamp?)?.toDate(),
      dueAt: (data['dueAt'] as Timestamp?)?.toDate(),
      submittedAt: (data['submittedAt'] as Timestamp?)?.toDate(),
      resumeUrl: data['resumeUrl'] as String?,
      repoUrl: data['repoUrl'] as String?,
      aiUsageNote: data['aiUsageNote'] as String?,
      score: (data['score'] as num?)?.toDouble(),
      feedback: data['feedback'] as String?,
      // Empty until the submission has been graded.
      breakdown: (data['breakdown'] as List? ?? [])
          .map((e) => ScoreItem.fromMap(e as Map<String, dynamic>))
          .toList(),
    );
  }

  /// The id is the document's address, so it is not part of the map.
  /// Dates are left out because the apply and submit code sets them.
  /// score, feedback and breakdown are left out because only the grading
  /// Cloud Function writes them, so a screen can never overwrite a grade.
  Map<String, dynamic> toMap() {
    return {
      'jobId': jobId,
      'candidateId': candidateId,
      'companyId': companyId,
      'jobTitle': jobTitle,
      'candidateName': candidateName,
      'status': status.name,
      if (resumeUrl != null) 'resumeUrl': resumeUrl,
      if (repoUrl != null) 'repoUrl': repoUrl,
      if (aiUsageNote != null) 'aiUsageNote': aiUsageNote,
    };
  }
}
