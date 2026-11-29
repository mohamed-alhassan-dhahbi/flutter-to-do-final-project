import 'package:flutter/material.dart';
import 'package:todo_app_2026/core/strings/task_strings.dart';

/// Affiche une boîte de confirmation. Retourne true si l'utilisateur confirme.
Future<bool> showConfirmDeleteDialog(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text(TASK_DELETE_CONFIRM_TITLE),
      content: const Text(TASK_DELETE_CONFIRM_BODY),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text(TASK_CANCEL_BUTTON),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text(TASK_DELETE_BUTTON),
        ),
      ],
    ),
  );
  return result ?? false;
}
