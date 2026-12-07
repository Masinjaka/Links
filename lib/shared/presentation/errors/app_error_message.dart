import 'package:flutter/widgets.dart';

import 'package:linkvault/core/errors/app_error_classifier.dart';
import 'package:linkvault/core/errors/app_error_kind.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';

/// The friendly, translated message for [kind].
String appErrorMessage(AppLocalizations text, AppErrorKind kind) =>
    switch (kind) {
      AppErrorKind.offline => text.errorOffline,
      AppErrorKind.timeout => text.errorTimeout,
      AppErrorKind.server => text.errorServer,
      AppErrorKind.sessionExpired => text.errorSessionExpired,
      AppErrorKind.signInRequired => text.errorSignInRequired,
      AppErrorKind.rateLimited => text.errorRateLimited,
      AppErrorKind.invalidCode => text.errorInvalidCode,
      AppErrorKind.invalidInput => text.errorInvalidInput,
      AppErrorKind.notFound => text.errorNotFound,
      AppErrorKind.storage => text.errorStorage,
      AppErrorKind.permission => text.errorPermission,
      AppErrorKind.aiUnavailable => text.aiSummaryUnavailable,
      AppErrorKind.aiFailed => text.aiSummaryError,
      AppErrorKind.unknown => text.errorUnknown,
    };

/// The friendly message for any [error], in the app's language.
String errorMessageOf(BuildContext context, Object error) => appErrorMessage(
  linkVaultLocalizationsOf(context),
  classifyAppError(error) ?? AppErrorKind.unknown,
);
