import 'package:flutter/material.dart';
import 'package:taskmas/core/theme/app_constants.dart';

class EditTaskScreen extends StatelessWidget {
  const EditTaskScreen({super.key, required this.id});
  final int id;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(),
        TextField(),
        ChoiceChip(label: Text("High"), selected: true),
        ChoiceChip(label: Text("High"), selected: false),
        ChoiceChip(label: Text("High"), selected: false),
        const Divider(),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          spacing: AppConstants.defaultSpacing,
          children: [
            TextButton(onPressed: null, child: Text("Delete")),
            const Spacer(),
            OutlinedButton(onPressed: null, child: Text("Cancel")),
            FilledButton(onPressed: null, child: Text("Save")),
          ],
        ),
      ],
    );
  }
}
