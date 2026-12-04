import 'package:appwrite/appwrite.dart';

/// Readable text for a cloud failure: Appwrite's own message when it has
/// one, otherwise the error without its `Exception:` prefix.
String cloudErrorMessage(Object error) =>
    error is AppwriteException && error.message != null
    ? error.message!
    : '$error'.replaceFirst('Exception: ', '');
