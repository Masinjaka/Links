import 'package:flutter_test/flutter_test.dart';
import 'package:linkvault/features/feedback/domain/feedback_user.dart';

void main() {
  test('splits the account name into first and last name', () {
    const user = FeedbackUser(
      id: 'u1',
      email: 'ana@example.com',
      name: ' Ana Maria  Rakoto ',
    );
    expect(user.toIdentifyPayload(), {
      'user': {
        'id': 'u1',
        'email': 'ana@example.com',
        'firstName': 'Ana',
        'lastName': 'Maria Rakoto',
      },
    });
  });

  test('leaves out empty email and name', () {
    const user = FeedbackUser(id: 'u1', email: '', name: '');
    expect(user.toIdentifyPayload(), {
      'user': {'id': 'u1'},
    });
  });
}
