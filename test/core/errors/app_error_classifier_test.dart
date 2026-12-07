import 'dart:async';
import 'dart:io';

import 'package:appwrite/appwrite.dart' show AppwriteException;
import 'package:dio/dio.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/core/errors/app_error_classifier.dart';
import 'package:linkvault/core/errors/app_error_kind.dart';
import 'package:linkvault/features/ai_summary/domain/ai_summary_failure.dart';

final _request = RequestOptions(path: '/');

DioException _dio(DioExceptionType type, {int? status}) => DioException(
  requestOptions: _request,
  type: type,
  response: status == null
      ? null
      : Response(requestOptions: _request, statusCode: status),
);

void main() {
  test('network failures read as offline or slow', () {
    expect(
      classifyAppError(_dio(DioExceptionType.connectionError)),
      AppErrorKind.offline,
    );
    expect(
      classifyAppError(_dio(DioExceptionType.receiveTimeout)),
      AppErrorKind.timeout,
    );
    expect(
      classifyAppError(const SocketException('no route')),
      AppErrorKind.offline,
    );
    expect(classifyAppError(TimeoutException('slow')), AppErrorKind.timeout);
  });

  test('HTTP statuses map to what the person can do', () {
    AppErrorKind? status(int code) =>
        classifyAppError(_dio(DioExceptionType.badResponse, status: code));
    expect(status(401), AppErrorKind.sessionExpired);
    expect(status(404), AppErrorKind.notFound);
    expect(status(429), AppErrorKind.rateLimited);
    expect(status(503), AppErrorKind.server);
  });

  test('Appwrite errors use their type first, then their code', () {
    expect(
      classifyAppError(AppwriteException('bad', 401, 'user_invalid_token')),
      AppErrorKind.invalidCode,
    );
    expect(
      classifyAppError(
        AppwriteException('gone', 401, 'user_session_not_found'),
      ),
      AppErrorKind.sessionExpired,
    );
    expect(
      classifyAppError(AppwriteException('Network error')),
      AppErrorKind.offline,
    );
    expect(
      classifyAppError(AppwriteException('bad email', 400)),
      AppErrorKind.invalidInput,
    );
    expect(
      classifyAppError(AppwriteException('slow down', 429)),
      AppErrorKind.rateLimited,
    );
  });

  test('device errors read as storage or permission', () {
    expect(
      classifyAppError(const FileSystemException('full')),
      AppErrorKind.storage,
    );
    expect(
      classifyAppError(
        const FileSystemException('denied', '/x', OSError('denied', 13)),
      ),
      AppErrorKind.permission,
    );
    expect(
      classifyAppError(PlatformException(code: 'PERMISSION_DENIED')),
      AppErrorKind.permission,
    );
  });

  test('app failures carry their own kind', () {
    expect(
      classifyAppError(const AiSummaryFailure(AiSummaryFailureReason.failed)),
      AppErrorKind.aiFailed,
    );
    expect(
      classifyAppError(
        const AiSummaryFailure(AiSummaryFailureReason.signedOut),
      ),
      AppErrorKind.signInRequired,
    );
  });

  test('noise is dropped and the rest is unknown', () {
    expect(classifyAppError(_dio(DioExceptionType.cancel)), isNull);
    expect(
      classifyAppError(
        NetworkImageLoadException(statusCode: 404, uri: Uri.parse('x')),
      ),
      isNull,
    );
    expect(classifyAppError(StateError('?')), AppErrorKind.unknown);
  });
}
