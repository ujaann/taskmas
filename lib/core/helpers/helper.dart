import 'package:flutter/material.dart';

Future<bool?> showTaskBottomSheet(
  BuildContext context, {
  required Widget child,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    enableDrag: true,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => child,
  );
}

Future<bool?> showConfirmationDialog(
  BuildContext context, {
  Widget? content,
  required Widget title,
}) {
  return showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: title,
      content: content,
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text("Cancel"),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text("OK"),
        ),
      ],
    ),
  );
}
