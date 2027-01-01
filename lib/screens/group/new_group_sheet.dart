import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/group_repository.dart';
import '../../state/session.dart';
import '../../utils/error_text.dart';
import '../../utils/validators.dart';
import '../../widgets/app_sheet.dart';

Future<void> showNewGroupSheet(BuildContext context) =>
    showShortSheet(context, title: 'New group', child: const _NewGroupForm());

class _NewGroupForm extends StatefulWidget {
  const _NewGroupForm();

  @override
  State<_NewGroupForm> createState() => _NewGroupFormState();
}

class _NewGroupFormState extends State<_NewGroupForm> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  bool _isBusy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isBusy = true;
      _error = null;
    });
    try {
      await context.read<GroupRepository>().create(context.read<Session>().me, _name.text.trim());
      if (mounted) Navigator.pop(context);
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _isBusy = false;
        _error = errorText(error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _name,
              autofocus: true,
              validator: Validators.groupName,
              maxLength: Validators.groupNameMax,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: 'Group name', errorText: _error),
            ),
            const SizedBox(height: 8),
            FilledButton(onPressed: _isBusy ? null : _create, child: const Text('Create group')),
          ],
        ),
      ),
    );
  }
}
