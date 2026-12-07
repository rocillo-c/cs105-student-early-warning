import 'package:flutter/material.dart';

import 'api_service.dart';
import 'widgets.dart';

/// Shows the prediction in plain language and explains what affected it.
class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key, required this.result});

  final Prediction result;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final color = result.atRisk
        ? const Color(0xFFB3261E)
        : const Color(0xFF1B6E3C);

    return Scaffold(
      appBar: AppBar(title: const Text('Result')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (useMock) const SampleDataNote(),
            SectionCard(
              children: [
                Row(
                  children: [
                    // An icon as well as a color, so color is not the only signal.
                    Icon(
                      result.atRisk
                          ? Icons.warning_amber_rounded
                          : Icons.check_circle_outline,
                      color: color,
                      size: 36,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        result.message,
                        style: text.titleMedium?.copyWith(color: color),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  formatPercent(result.probability),
                  style: text.displaySmall?.copyWith(color: color),
                ),
                const Text('estimated chance of failing the course'),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: result.probability,
                  minHeight: 10,
                  color: color,
                ),
                const SizedBox(height: 12),
                Text(
                  'The app shows an alert at ${formatPercent(result.threshold)} or '
                  'higher, so that fewer struggling students are missed. An alert '
                  'does not mean the student will fail.',
                ),
              ],
            ),
            SectionCard(
              title: 'What affected this result',
              children: [
                if (result.factors.isEmpty)
                  const Text('No single answer changed the result much.')
                else
                  const Text(
                    'Compared with a typical answer for each question:',
                  ),
                for (final factor in result.factors) _FactorRow(factor),
                const SizedBox(height: 12),
                const Text(
                  'This shows how the model made its estimate. It does not prove '
                  'what causes a student to pass or fail.',
                ),
              ],
            ),
            DisclaimerText(result.disclaimer),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Back to the form'),
            ),
          ],
        ),
      ),
    );
  }
}

class _FactorRow extends StatelessWidget {
  const _FactorRow(this.factor);

  final Factor factor;

  @override
  Widget build(BuildContext context) {
    final points = (factor.impact * 100).round();
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        factor.raisesRisk ? Icons.arrow_upward : Icons.arrow_downward,
        color: factor.raisesRisk
            ? const Color(0xFFB3261E)
            : const Color(0xFF1B6E3C),
      ),
      title: Text(factor.label),
      subtitle: Text(
        '${factor.raisesRisk ? 'Raised' : 'Lowered'} the risk by about '
        '$points percentage ${points == 1 ? 'point' : 'points'}',
      ),
    );
  }
}
