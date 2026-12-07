import 'dart:async';
import 'dart:io';

import 'package:appwrite/appwrite.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show DriftWrappedException;
import 'package:flutter/painting.dart' show NetworkImageLoadException;
import 'package:flutter/services.dart';

import 'package:linkvault/core/errors/app_error_kind.dart';

/// Reduces any error to an [AppErrorKind]; null for errors nobody needs to
/// hear about (a cancelled request, a picture that failed to load).
AppErrorKind? classifyAppError(Object error) {
  return switch (error) {
    AppErrorKindSource() => error.errorKind,
    DioException() => _dio(error),
    AppwriteException() => _appwrite(error),
    SocketException() ||
    HttpException() ||
    HandshakeException() => AppErrorKind.offline,
    TimeoutException() => AppErrorKind.timeout,
    FileSystemException() => _file(error),
    PlatformException() => _platform(error),
    DriftWrappedException() => AppErrorKind.storage,
    NetworkImageLoadException() => null,
    FormatException() || ArgumentError() => AppErrorKind.invalidInput,
    // Not exported by the packages this app depends on directly.
    _ when _named(error, 'SqliteException') => AppErrorKind.storage,
    _ when _named(error, 'HttpExceptionWithStatus') => null,
    _ => AppErrorKind.unknown,
  };
}

bool _named(Object error, String type) => error.runtimeType.toString() == type;

AppErrorKind? _dio(DioException error) => switch (error.type) {
  DioExceptionType.cancel => null,
  DioExceptionType.connectionError ||
  DioExceptionType.connectionTimeout => AppErrorKind.offline,
  DioExceptionType.sendTimeout ||
  DioExceptionType.receiveTimeout => AppErrorKind.timeout,
  DioExceptionType.badResponse => _status(error.response?.statusCode),
  DioExceptionType.badCertificate => AppErrorKind.server,
  DioExceptionType.unknown =>
    error.error is SocketException
        ? AppErrorKind.offline
        : AppErrorKind.unknown,
};

AppErrorKind _appwrite(AppwriteException error) {
  final type = error.type ?? '';
  if (type == 'user_invalid_token') return AppErrorKind.invalidCode;
  if (type.startsWith('user_session') || type == 'user_unauthorized') {
    return AppErrorKind.sessionExpired;
  }
  final code = error.code;
  // The SDK reports a failed connection without a status code.
  if (code == null || code == 0) return AppErrorKind.offline;
  if (code == 400) return AppErrorKind.invalidInput;
  return _status(code);
}

AppErrorKind _status(int? code) => switch (code) {
  401 || 403 => AppErrorKind.sessionExpired,
  404 => AppErrorKind.notFound,
  408 => AppErrorKind.timeout,
  429 => AppErrorKind.rateLimited,
  final int c when c >= 500 => AppErrorKind.server,
  _ => AppErrorKind.unknown,
};

AppErrorKind _file(FileSystemException error) =>
    switch (error.osError?.errorCode) {
      // EACCES, EPERM
      13 || 1 => AppErrorKind.permission,
      _ => AppErrorKind.storage,
    };

AppErrorKind _platform(PlatformException error) {
  final code = error.code.toLowerCase();
  if (code.contains('permission') || code.contains('denied')) {
    return AppErrorKind.permission;
  }
  if (code.contains('network')) return AppErrorKind.offline;
  return AppErrorKind.unknown;
}
