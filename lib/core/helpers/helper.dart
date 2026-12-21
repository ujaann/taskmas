import 'package:flutter/material.dart';

Future<T?> showTaskBottomSheet<T>(
  BuildContext context, {
  required Widget child,
}) {
  return showModalBottomSheet<T>(
    context: context,
    enableDrag: true,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => child,
  );
}
