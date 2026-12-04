/// Why a TL;DR could not be produced, so the UI can say what to do next.
enum AiSummaryFailureReason { signedOut, offline, unavailable, failed }

class AiSummaryFailure implements Exception {
  const AiSummaryFailure(this.reason);

  final AiSummaryFailureReason reason;

  @override
  String toString() => 'AiSummaryFailure(${reason.name})';
}
