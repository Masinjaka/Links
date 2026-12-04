import 'package:appwrite/models.dart' as models;
import 'package:linkvault/features/cloud_sync/repository/appwrite_auth_repository.dart';

class FakeCloudAuthRepository implements AppwriteAuthRepository {
  String accountId = 'owner';
  String email = 'reader@example.com';
  bool verified = true;
  int messages = 0;
  bool offline = false;
  bool signedOut = false;

  @override
  Future<models.User?> currentUser() async {
    if (offline) throw Exception('Offline');
    if (signedOut) return null;
    return models.User.fromMap({
      r'$id': accountId,
      'email': email,
      'emailVerification': verified,
      'prefs': <String, dynamic>{},
    });
  }

  @override
  Future<String> requestCode(String email) async {
    messages++;
    return accountId;
  }

  @override
  Future<void> exchangeCode(String userId, String code) async {
    if (code != '123456') throw Exception('Invalid code');
    verified = true;
    signedOut = false;
  }

  @override
  Future<void> signOut() async {
    signedOut = true;
  }
}
