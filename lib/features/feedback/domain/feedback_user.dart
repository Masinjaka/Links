/// The signed-in person, as the feedback board should know them.
class FeedbackUser {
  const FeedbackUser({required this.id, this.email, this.name});

  /// Stable account id (the Appwrite user id), never the email.
  final String id;
  final String? email;
  final String? name;

  /// The payload `uj.identify` expects: `{user: {id, email, firstName, ...}}`.
  Map<String, Object> toIdentifyPayload() {
    final parts = (name ?? '').trim().split(RegExp(r'\s+'));
    final first = parts.first;
    final last = parts.skip(1).join(' ');
    return {
      'user': {
        'id': id,
        if (email?.isNotEmpty == true) 'email': email!,
        if (first.isNotEmpty) 'firstName': first,
        if (last.isNotEmpty) 'lastName': last,
      },
    };
  }

  @override
  bool operator ==(Object other) =>
      other is FeedbackUser &&
      other.id == id &&
      other.email == email &&
      other.name == name;

  @override
  int get hashCode => Object.hash(id, email, name);
}
