import 'package:flutter/material.dart';
import 'package:linkvault/features/cloud_sync/presentation/widgets/otp_code_field.dart';
import 'package:linkvault/features/cloud_sync/service/cloud_sync_controller.dart';
import 'package:linkvault/l10n/app_localizations.dart';
import 'package:linkvault/shared/presentation/widgets/compact_pill_button.dart';

class VerificationForm extends StatefulWidget {
  const VerificationForm({
    super.key,
    required this.controller,
    required this.onSignedIn,
  });
  final CloudSyncController controller;

  /// Called once, as soon as the code opens a session (before the first sync).
  final VoidCallback onSignedIn;
  @override
  State<VerificationForm> createState() => _VerificationFormState();
}

class _VerificationFormState extends State<VerificationForm> {
  final _code = TextEditingController();
  bool resent = false;
  bool _signedIn = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onAuthChanged);
  }

  void _onAuthChanged() {
    if (_signedIn || widget.controller.user == null) return;
    _signedIn = true;
    widget.onSignedIn();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onAuthChanged);
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final controller = widget.controller;
    void submit(String code) {
      if (!controller.busy && code.length == OtpCodeField.length) {
        controller.confirmCode(code);
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          text.cloudVerify,
          style: Theme.of(context).textTheme.displayMedium,
        ),
        const SizedBox(height: 12),
        Text(text.cloudVerifyHint(controller.pendingLogin!.email)),
        const SizedBox(height: 28),
        OtpCodeField(
          controller: _code,
          label: text.cloudCode,
          readOnly: controller.busy,
          onSubmitted: submit,
        ),
        const SizedBox(height: 20),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: _code,
          builder: (context, value, _) => CompactPillButton(
            label: text.cloudSignIn,
            height: 48,
            expand: true,
            busy: controller.busy,
            onPressed: value.text.length != OtpCodeField.length
                ? null
                : () => submit(value.text),
          ),
        ),
        TextButton(
          onPressed: controller.busy
              ? null
              : () async {
                  await controller.requestCode(controller.pendingLogin!.email);
                  if (mounted) {
                    final sent = controller.error == null;
                    if (sent) _code.clear();
                    setState(() => resent = sent);
                  }
                },
          child: Text(text.cloudResend),
        ),
        if (resent)
          Semantics(liveRegion: true, child: Text(text.cloudCodeSent)),
        TextButton(
          onPressed: controller.busy ? null : controller.changeEmail,
          child: Text(text.cloudChangeEmail),
        ),
      ],
    );
  }
}
