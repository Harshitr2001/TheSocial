import 'package:flutter/material.dart';

import '../../utils/error_text.dart';

/// The shared frame of the log-in and sign-up sheets: validation, progress and errors.
class AuthForm extends StatefulWidget {
  const AuthForm({
    super.key,
    required this.fields,
    required this.submitLabel,
    required this.onSubmit,
  });

  final List<Widget> fields;
  final String submitLabel;

  /// Closes the sheet itself when it worked. An exception is shown in the form.
  final Future<void> Function() onSubmit;

  @override
  State<AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends State<AuthForm> {
  final _formKey = GlobalKey<FormState>();
  bool _isBusy = false;
  String? _error;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _isBusy = true;
      _error = null;
    });
    try {
      await widget.onSubmit();
    } on Exception catch (error) {
      if (mounted) setState(() => _error = errorText(error));
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: AutofillGroup(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            for (final field in widget.fields) ...[field, const SizedBox(height: 14)],
            if (_error case final error?) ...[
              Semantics(
                liveRegion: true,
                child: Text(error, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ),
              const SizedBox(height: 14),
            ],
            FilledButton(
              onPressed: _isBusy ? null : _submit,
              child: _isBusy
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(widget.submitLabel),
            ),
          ],
        ),
      ),
    );
  }
}
