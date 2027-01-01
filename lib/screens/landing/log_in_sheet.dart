import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/session.dart';
import '../../utils/validators.dart';
import '../../widgets/app_sheet.dart';
import 'auth_form.dart';

Future<void> showLogInSheet(BuildContext context) =>
    showTallSheet(context, title: 'Log in', child: const _LogInForm());

class _LogInForm extends StatefulWidget {
  const _LogInForm();

  @override
  State<_LogInForm> createState() => _LogInFormState();
}

class _LogInFormState extends State<_LogInForm> {
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _logIn() async {
    final navigator = Navigator.of(context);
    await context.read<Session>().logIn(_email.text.trim(), _password.text);
    if (mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    return AuthForm(
      submitLabel: 'Log in',
      onSubmit: _logIn,
      fields: [
        TextFormField(
          controller: _email,
          validator: Validators.email,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          autocorrect: false,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(labelText: 'Email'),
        ),
        TextFormField(
          controller: _password,
          validator: Validators.requiredPassword,
          obscureText: true,
          autofillHints: const [AutofillHints.password],
          decoration: const InputDecoration(labelText: 'Password'),
        ),
      ],
    );
  }
}
