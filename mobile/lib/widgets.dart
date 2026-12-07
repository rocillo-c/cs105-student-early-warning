import 'package:flutter/material.dart';

// Small pieces shared by several screens.

const wakingUpMessage =
    'The server may be waking up. This can take about a minute.';

/// 0.459 -> "46%". Avoids showing a misleading 0% or 100%.
String formatPercent(double value) {
  if (value < 0.01) return 'Less than 1%';
  if (value > 0.99 && value < 1) return 'More than 99%';
  return '${(value * 100).round()}%';
}

class SectionCard extends StatelessWidget {
  const SectionCard({super.key, this.title, required this.children});

  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title != null) ...[
              Text(title!, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
            ],
            ...children,
          ],
        ),
      ),
    );
  }
}

class DisclaimerText extends StatelessWidget {
  const DisclaimerText(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: TextAlign.center,
    style: const TextStyle(fontWeight: FontWeight.bold),
  );
}

/// Shown when the app is not connected to the API.
class SampleDataNote extends StatelessWidget {
  const SampleDataNote({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.only(bottom: 16),
    child: Text(
      'Sample data only. The app is not connected to the model.',
      textAlign: TextAlign.center,
    ),
  );
}
