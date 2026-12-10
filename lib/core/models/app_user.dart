/// Whether an account was created as a company or as a candidate.
/// Stored in Firestore as the text "company" or "candidate".
enum AccountType { company, candidate }

/// One document in the `users` collection. The document ID is the Firebase uid.
class AppUser {
  final String id;
  final String name;
  final String email;
  final AccountType accountType;

  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.accountType,
  });

  factory AppUser.fromMap(String id, Map<String, dynamic> data) {
    return AppUser(
      id: id,
      name: data['name'] as String,
      email: data['email'] as String,
      accountType: AccountType.values.byName(data['accountType'] as String),
    );
  }

  /// The id is the document's address, so it is not part of the map.
  /// `createdAt` is added by the sign-up code with a server timestamp.
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'accountType': accountType.name,
    };
  }
}
