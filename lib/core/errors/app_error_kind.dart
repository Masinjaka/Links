/// What went wrong, in terms a person can act on. Every error the app
/// shows is reduced to one of these (see `classifyAppError`), and each has
/// one friendly, translated message.
enum AppErrorKind {
  offline,
  timeout,
  server,
  sessionExpired,
  signInRequired,
  rateLimited,
  invalidCode,
  invalidInput,
  notFound,
  storage,
  permission,
  aiUnavailable,
  aiFailed,
  unknown,
}

/// An app exception that already knows its [AppErrorKind].
abstract interface class AppErrorKindSource {
  AppErrorKind get errorKind;
}
