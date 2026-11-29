import 'package:flutter/material.dart';

/// Returned when the user confirms the dialog.
class ProfileDialogResult {
  final String value;
  final String currentPassword;

  const ProfileDialogResult({
    required this.value,
    required this.currentPassword,
  });
}

/// One dialog for all profile actions:
/// - an optional "new value" field (shown when [fieldLabel] is not null)
/// - an optional "current password" field (re-authentication)
class ReauthDialog extends StatefulWidget {
  final String title;
  final String? message;
  final String? fieldLabel;
  final String initialValue;
  final bool obscureValue;
  final bool askPassword;
  final String? Function(String?)? validator;

  const ReauthDialog({
    super.key,
    required this.title,
    this.message,
    this.fieldLabel,
    this.initialValue = '',
    this.obscureValue = false,
    this.askPassword = true,
    this.validator,
  });

  @override
  State<ReauthDialog> createState() => _ReauthDialogState();
}

class _ReauthDialogState extends State<ReauthDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _valueController =
      TextEditingController(text: widget.initialValue);
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _valueController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _confirm() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      ProfileDialogResult(
        value: _valueController.text,
        currentPassword: _passwordController.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.message != null) Text(widget.message!),
              if (widget.fieldLabel != null) ...[
                const SizedBox(height: 12),
                TextFormField(
                  controller: _valueController,
                  obscureText: widget.obscureValue,
                  validator: widget.validator,
                  decoration: InputDecoration(
                    border: const OutlineInputBorder(),
                    labelText: widget.fieldLabel,
                  ),
                ),
              ],
              if (widget.askPassword) ...[
                const SizedBox(height: 12),
                TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  enableSuggestions: false,
                  autocorrect: false,
                  validator: (value) => value == null || value.isEmpty
                      ? 'le mot de passe est obligatoire'
                      : null,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: 'Mot de passe actuel',
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Annuler'),
        ),
        FilledButton(
          onPressed: _confirm,
          child: const Text('Confirmer'),
        ),
      ],
    );
  }
}