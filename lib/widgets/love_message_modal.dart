import 'dart:math';
import 'package:flutter/material.dart';
import '../data/love_messages.dart';

class LoveMessageModal extends StatelessWidget {
  const LoveMessageModal({super.key});

  static String _getRandomMessage() {
    final random = Random();
    return loveMessages[random.nextInt(loveMessages.length)];
  }

  @override
  Widget build(BuildContext context) {
    final message = _getRandomMessage();

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              '❤️',
              style: TextStyle(fontSize: 48),
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontStyle: FontStyle.italic,
                    height: 1.4,
                  ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[400],
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              ),
              child: const Text('Merci mon cœur'),
            ),
          ],
        ),
      ),
    );
  }
}

void showLoveMessageModal(BuildContext context) {
  showDialog(
    context: context,
    builder: (context) => const LoveMessageModal(),
  );
}
