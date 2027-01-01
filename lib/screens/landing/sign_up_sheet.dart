import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/session.dart';
import '../../theme/app_colors.dart';
import '../../utils/validators.dart';
import '../../widgets/app_sheet.dart';
import '../../widgets/photo_source_sheet.dart';
import 'auth_form.dart';

Future<void> showSignUpSheet(BuildContext context) {
  return showTallSheet(
    context,
    title: 'Sign up',
    height: 0.85,
    child: _SignUpForm(appMessenger: ScaffoldMessenger.of(context)),
  );
}

class _SignUpForm extends StatefulWidget {
  const _SignUpForm({required this.appMessenger});

  /// Shows messages that must outlive the sheet.
  final ScaffoldMessengerState appMessenger;

  @override
  State<_SignUpForm> createState() => _SignUpFormState();
}

class _SignUpFormState extends State<_SignUpForm> {
  final _email = TextEditingController();
  final _name = TextEditingController();
  final _password = TextEditingController();
  File? _photo;

  @override
  void dispose() {
    _email.dispose();
    _name.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final photo = await choosePhoto(context, title: 'Profile photo');
    if (photo != null && mounted) setState(() => _photo = photo);
  }

  Future<void> _signUp() async {
    final navigator = Navigator.of(context);
    final photoSaved = await context.read<Session>().signUp(
      email: _email.text.trim(),
      password: _password.text,
      name: _name.text.trim(),
      photo: _photo,
    );
    if (!photoSaved) {
      widget.appMessenger.showSnackBar(
        const SnackBar(content: Text('Account created, but the photo could not be uploaded.')),
      );
    }
    if (mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    return AuthForm(
      submitLabel: 'Create account',
      onSubmit: _signUp,
      fields: [
        Center(
          child: Column(
            children: [
              CircleAvatar(
                radius: 48,
                backgroundColor: AppColors.outline,
                backgroundImage: _photo == null ? null : FileImage(_photo!),
                child: _photo == null
                    ? const Icon(Icons.person_outline, size: 48, color: AppColors.text)
                    : null,
              ),
              TextButton(
                onPressed: _pickPhoto,
                child: Text(_photo == null ? 'Add a photo (optional)' : 'Change photo'),
              ),
            ],
          ),
        ),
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
          controller: _name,
          validator: Validators.name,
          maxLength: Validators.nameMax,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(labelText: 'Username', counterText: ''),
        ),
        TextFormField(
          controller: _password,
          validator: Validators.password,
          obscureText: true,
          autofillHints: const [AutofillHints.newPassword],
          decoration: const InputDecoration(
            labelText: 'Password',
            helperText: 'At least 6 characters',
          ),
        ),
      ],
    );
  }
}
