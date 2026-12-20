import 'package:flutter/material.dart';

Future<T?> showTaskBottomSheet<T>(BuildContext context,{Widget? child}) {
    return showModalBottomSheet<T>(
          context: context,
          enableDrag: true,
          showDragHandle: true,
          builder: (context) {
            final bottomInset = MediaQuery.viewInsetsOf(
              context,
            ).bottom; // Keyboard height
            final bottomSafeArea = MediaQuery.viewPaddingOf(
              context,
            ).bottom; // Gesture bar height

            return Padding(
              // Uses keyboard height when open, or gesture bar height when closed
              padding: EdgeInsets.only(
                bottom: bottomInset > 0 ? bottomInset : bottomSafeArea,
              ),

              child: child,
            );
          },
        );
  }

