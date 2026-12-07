import 'package:linkvault/core/errors/app_error_kind.dart';

/// Why a TL;DR could not be produced, so the UI can say what to do next.
enum AiSummaryFailureReason { signedOut, offline, unavailable, failed }

class AiSummaryFailure implements Exception, AppErrorKindSource {
  const AiSummaryFailure(this.reason);

  final AiSummaryFailureReason reason;

  @override
  AppErrorKind get errorKind => switch (reason) {
    AiSummaryFailureReason.signedOut => AppErrorKind.signInRequired,
    AiSummaryFailureReason.offline => AppErrorKind.offline,
    AiSummaryFailureReason.unavailable => AppErrorKind.aiUnavailable,
    AiSummaryFailureReason.failed => AppErrorKind.aiFailed,
  };

  @override
  String toString() => 'AiSummaryFailure(${reason.name})';
}
