import 'package:flutter/material.dart';
import 'package:shiftmatch/theme/app_theme.dart';

class LocalDataControls extends StatelessWidget {
  const LocalDataControls({
    super.key,
    required this.onReset,
  });

  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Local-only mode',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        const Text(
          'Your data is saved in this browser or device. It is not synced to other devices.',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 13,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () async {
            final confirmed = await showDialog<bool>(
              context: context,
              builder: (dialogContext) => AlertDialog(
                title: const Text('Reset local data?'),
                content: const Text(
                  'This permanently removes all accounts, gigs, applications, schedules, notifications, and reviews saved on this device.',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext, false),
                    child: const Text('Keep data'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext, true),
                    child: const Text('Reset everything'),
                  ),
                ],
              ),
            );
            if (confirmed == true) onReset();
          },
          icon: const Icon(Icons.delete_sweep_outlined),
          label: const Text('Reset local data'),
        ),
      ],
    );
  }
}
