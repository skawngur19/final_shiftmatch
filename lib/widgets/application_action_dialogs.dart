import 'package:flutter/material.dart';

Future<String?> requestApplicationNote(
  BuildContext context, {
  required String title,
  required String label,
  required String submitLabel,
}) async {
  final controller = TextEditingController();
  final result = await showDialog<String>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title),
      content: TextField(
        controller: controller,
        autofocus: true,
        minLines: 2,
        maxLines: 4,
        decoration: InputDecoration(labelText: label),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('Back'),
        ),
        ElevatedButton(
          onPressed: () {
            final note = controller.text.trim();
            if (note.isNotEmpty) Navigator.pop(dialogContext, note);
          },
          child: Text(submitLabel),
        ),
      ],
    ),
  );
  controller.dispose();
  return result;
}
