import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:linkvault/app/app_error_toasts.dart';
import 'package:linkvault/app/linkvault_app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  installErrorToasts();
  runApp(const ProviderScope(child: LinkVaultApp()));
}
