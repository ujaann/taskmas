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
