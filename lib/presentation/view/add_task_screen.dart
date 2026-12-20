import 'package:flutter/material.dart';
import 'package:taskmas/core/theme/app_constants.dart';

class AddTaskScreen extends StatelessWidget {
  const AddTaskScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppConstants.defaultPadding,
      child: Column(
        spacing: AppConstants.defaultSpacing/2,
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(),
          TextField(),
          Wrap(
            spacing: AppConstants.defaultSpacing,
            children: [
              ChoiceChip(label: Text("High"), selected: true),
              ChoiceChip(label: Text("Medium"), selected: false),
              ChoiceChip(label: Text("Low"), selected: false),
            ],
          ),
          const Divider(),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            spacing: AppConstants.defaultSpacing,
            children: [
              OutlinedButton(onPressed: null, child: Text("Cancel")),
              FilledButton(onPressed: null, child: Text("Save")),
            ],
          )
        ],
      ),
    );
  }
}
