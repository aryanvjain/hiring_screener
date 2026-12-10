/// One document in the `projects` collection. The document ID is the job ID.
/// Written only by the Cloud Function. Candidates can read it only after they
/// have applied to the job.
class Project {
  final String id;
  final String companyId;
  final String brief;
  final String folderStructure;
  final String? starterRepoUrl;

  const Project({
    required this.id,
    required this.companyId,
    required this.brief,
    required this.folderStructure,
    this.starterRepoUrl,
  });

  factory Project.fromMap(String id, Map<String, dynamic> data) {
    return Project(
      id: id,
      companyId: data['companyId'] as String,
      brief: data['brief'] as String,
      folderStructure: data['folderStructure'] as String,
      starterRepoUrl: data['starterRepoUrl'] as String?,
    );
  }

  /// The id is the document's address, so it is not part of the map.
  /// An empty starterRepoUrl is left out instead of being saved as null.
  Map<String, dynamic> toMap() {
    return {
      'companyId': companyId,
      'brief': brief,
      'folderStructure': folderStructure,
      if (starterRepoUrl != null) 'starterRepoUrl': starterRepoUrl,
    };
  }
}
