import 'dart:convert';

import 'package:linkvault/features/feedback/domain/feedback_user.dart';
import 'package:linkvault/features/feedback/domain/userjot_project.dart';

/// UserJot's own locales that the app also speaks.
const _widgetLocales = {'en': 'en-US', 'fr': 'fr-FR'};

/// The page hosting the UserJot widget inside the app's web view: the widget
/// opens on the feedback board, as [user] when signed in, and posts `close`
/// to [userJotAppChannel] when the person closes it.
String feedbackPageHtml({
  FeedbackUser? user,
  required bool dark,
  required int backgroundRgb,
  required String languageCode,
}) {
  final options = {
    'widget': {'launcher': false, 'theme': dark ? 'dark' : 'light'},
    'locale': ?_widgetLocales[languageCode],
  };
  final background = backgroundRgb.toRadixString(16).padLeft(6, '0');
  return '''
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<style>html,body{margin:0;height:100%;background:#$background}</style>
</head>
<body>
<script>
  window.uj ||= new Proxy(
    {},
    {
      get: (_, p) =>
        p == 'then'
          ? 0
          : (...a) => {
              (window.\$ujq ||= []).push([p, ...a]);
            },
    }
  );
  const options = ${_script(options)};
  options.onReady = () => {
    uj.on('close', () => $userJotAppChannel.postMessage('close'));
  };
  uj.init('$userJotProjectId', options);
  const user = ${_script(user?.toIdentifyPayload())};
  if (user) uj.identify(user);
  uj.open({ to: 'feedback' });
</script>
<script type="module" async src="https://cdn.userjot.com/sdk/v3/uj.js"></script>
</body>
</html>
''';
}

/// JSON that is safe inside a `<script>` element.
String _script(Object? value) =>
    jsonEncode(value).replaceAll('<', r'\u003c').replaceAll('>', r'\u003e');
