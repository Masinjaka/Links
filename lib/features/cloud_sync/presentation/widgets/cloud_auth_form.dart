import 'package:flutter/material.dart';
import 'package:linkvault/l10n/app_localizations.dart';
import 'package:linkvault/features/cloud_sync/service/cloud_sync_controller.dart';
import 'package:linkvault/shared/presentation/widgets/compact_pill_button.dart';

class CloudAuthForm extends StatefulWidget {
  const CloudAuthForm({super.key, required this.controller});
  final CloudSyncController controller;

  @override
  State<CloudAuthForm> createState() => _CloudAuthFormState();
}

class _CloudAuthFormState extends State<CloudAuthForm> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  void _submit() {
    if (widget.controller.busy || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    widget.controller.requestCode(_email.text);
  }

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.controller,
    builder: (context, _) {
      final busy = widget.controller.busy;
      final text = AppLocalizations.of(context);
      return AutofillGroup(
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                text.cloudSignIn,
                style: Theme.of(context).textTheme.displayMedium,
              ),
              const SizedBox(height: 12),
              Text(text.cloudSyncDescription),
              const SizedBox(height: 16),
              TextFormField(
                controller: _email,
                enabled: !busy,
                decoration: InputDecoration(
                  labelText: text.cloudEmail,
                  prefixIcon: const Icon(Icons.alternate_email_rounded),
                ),
                keyboardType: TextInputType.emailAddress,
                onFieldSubmitted: (_) => _submit(),
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.email],
                validator: (v) => v != null && v.contains('@')
                    ? null
                    : text.cloudEmailRequired,
              ),
              const SizedBox(height: 16),
              CompactPillButton(
                label: busy ? text.cloudConnecting : text.cloudSendCode,
                height: 48,
                expand: true,
                busy: busy,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      );
    },
  );
}
