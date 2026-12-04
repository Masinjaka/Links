import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;

class AppwriteAuthRepository {
  AppwriteAuthRepository(this._account);
  final Account _account;

  Future<models.User?> currentUser() async {
    try {
      final user = await _account.get();
      if (user.emailVerification) return user;
      // Discard unfinished password sessions from the previous sign-in flow.
      await signOut();
      return null;
    } on AppwriteException catch (error) {
      if (error.code == 401) return null;
      rethrow;
    }
  }

  Future<String> requestCode(String email) async {
    final token = await _account.createEmailToken(
      userId: ID.unique(),
      email: email,
    );
    return token.userId;
  }

  Future<void> exchangeCode(String userId, String code) async {
    await _account.createSession(userId: userId, secret: code);
  }

  Future<void> signOut() => _account.deleteSession(sessionId: 'current');
}
