import 'package:flutter/material.dart';

import 'api_service.dart';
import 'widgets.dart';

/// Shows the algorithm, dataset and test performance, loaded from the API.
class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  late Future<ModelInfo> _info = fetchModelInfo();

  void _retry() => setState(() {
    _info = fetchModelInfo();
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About the Model')),
      body: SafeArea(
        child: FutureBuilder<ModelInfo>(
          future: _info,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const _Centered([
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text(wakingUpMessage, textAlign: TextAlign.center),
              ]);
            }
            if (snapshot.hasError) {
              final error = snapshot.error;
              return _Centered([
                Text(
                  error is ApiException
                      ? error.message
                      : 'Something went wrong. Please try again.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                FilledButton(onPressed: _retry, child: const Text('Try again')),
              ]);
            }
            return _Details(snapshot.data!);
          },
        ),
      ),
    );
  }
}

class _Centered extends StatelessWidget {
  const _Centered(this.children);

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(mainAxisSize: MainAxisSize.min, children: children),
    ),
  );
}

class _Details extends StatelessWidget {
  const _Details(this.info);

  final ModelInfo info;

  @override
  Widget build(BuildContext context) {
    // Metric name in the API -> title and plain-language meaning.
    const meanings = {
      'recall': ('Recall', 'At-risk students the model found'),
      'precision': ('Precision', 'Alerts that were correct'),
      'accuracy': ('Accuracy', 'All predictions that were correct'),
      'f1_macro': ('F1 (macro)', 'Balance of precision and recall, 1 is best'),
      'roc_auc': ('ROC-AUC', 'How well it ranks risk, 0.5 is guessing'),
    };
    const shownAsPercent = {'recall', 'precision', 'accuracy'};

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (useMock) const SampleDataNote(),
        SectionCard(
          title: 'What it does',
          children: [
            const Text(
              'Estimates whether a student is at risk of failing a course, using '
              'information available after the first grading period.',
            ),
            const SizedBox(height: 12),
            Text('Algorithm: ${info.algorithm}'),
            const SizedBox(height: 4),
            Text('Dataset: ${info.dataset}'),
            const SizedBox(height: 4),
            Text('Trained on ${info.trainingStudents} students'),
            const SizedBox(height: 4),
            Text('Alert level: ${formatPercent(info.threshold)} or higher'),
          ],
        ),
        SectionCard(
          title: 'Test performance',
          children: [
            Text(
              'Measured on ${info.testStudents} students it had never seen.',
            ),
            for (final entry in meanings.entries)
              if (info.metrics[entry.key] case final value?)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(entry.value.$1),
                  subtitle: Text(entry.value.$2),
                  trailing: Text(
                    shownAsPercent.contains(entry.key)
                        ? formatPercent(value)
                        : value.toStringAsFixed(2),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
          ],
        ),
        const SectionCard(
          title: 'Limitations',
          children: [
            Text(
              '• It gives false alarms and can miss students who need help.\n'
              '• The data is from two schools in Portugal. It has not been tested '
              'on Filipino students.\n'
              '• The first period grade has the largest effect on the result.',
            ),
          ],
        ),
        DisclaimerText(info.disclaimer),
      ],
    );
  }
}
