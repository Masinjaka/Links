import 'package:flutter_test/flutter_test.dart';
import 'package:linkvault/features/feedback/domain/feedback_page_html.dart';
import 'package:linkvault/features/feedback/domain/feedback_user.dart';
import 'package:linkvault/features/feedback/domain/userjot_project.dart';

void main() {
  String page({FeedbackUser? user, String language = 'en'}) => feedbackPageHtml(
    user: user,
    dark: true,
    backgroundRgb: 0x121212,
    languageCode: language,
  );

  test('loads the project with no launcher and opens the board', () {
    final html = page();
    expect(html, contains("uj.init('$userJotProjectId', options)"));
    expect(html, contains('"launcher":false'));
    expect(html, contains('"theme":"dark"'));
    expect(html, contains("uj.open({ to: 'feedback' })"));
    expect(html, contains("uj.on('close'"));
    expect(html, contains('background:#121212'));
    expect(html, contains('const user = null;'));
  });

  test('identifies the signed-in user', () {
    final html = page(
      user: const FeedbackUser(id: 'u1', email: 'a@b.co'),
    );
    expect(html, contains('"id":"u1"'));
    expect(html, contains('"email":"a@b.co"'));
  });

  test('a name cannot close the script element', () {
    final html = page(
      user: const FeedbackUser(id: 'u1', name: '</script><b>x'),
    );
    expect(html, isNot(contains('</script><b>')));
    expect(html, contains(r'\u003c/script\u003e'));
  });

  test('passes only the locales UserJot shares with the app', () {
    expect(page(language: 'fr'), contains('"locale":"fr-FR"'));
    expect(page(language: 'mg'), isNot(contains('"locale"')));
  });
}
