import 'package:flutter/material.dart';

import 'api_service.dart';
import 'fields.dart';

class FormScreen extends StatefulWidget {
  const FormScreen({super.key});

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, Object> _values = {}; // filled in by onSaved
  bool _loading = false;

  Future<void> _submit() async {
    final form = _formKey.currentState!;
    if (!form.validate()) {
      _showMessage('Please check the highlighted fields.');
      return;
    }
    form.save();

    setState(() => _loading = true);
    try {
      final result = await predict(_values);
      if (mounted) _showResult(result);
    } on ApiException catch (e) {
      if (mounted) _showMessage(e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  /// Temporary. A full result screen with the explanation replaces this.
  void _showResult(Prediction result) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(useMock ? 'Sample result (mock)' : 'Result'),
        content: Text(
          '${result.message}\n\n'
          'Estimated chance of failing: ${(result.probability * 100).round()}%\n\n'
          '${result.disclaimer}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildField(FormFieldSpec field) {
    final decoration = InputDecoration(
      labelText: field.label,
      helperText: field.hint,
      border: const OutlineInputBorder(),
    );
    final options = field.options;

    if (options == null) {
      return TextFormField(
        key: ValueKey(field.name),
        decoration: decoration,
        keyboardType: TextInputType.number,
        validator: (text) => validateNumber(text, field.min!, field.max!),
        onSaved: (text) => _values[field.name] = int.parse(text!.trim()),
      );
    }
    return DropdownButtonFormField<Object>(
      key: ValueKey(field.name),
      decoration: decoration,
      isExpanded: true,
      items: [
        for (final option in options.entries)
          DropdownMenuItem(value: option.key, child: Text(option.value)),
      ],
      onChanged: (_) {},
      validator: (value) => value == null ? 'This field is required.' : null,
      onSaved: (value) => _values[field.name] = value!,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Student Risk Check')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          // A Column (not a lazy ListView) keeps off-screen fields validated too.
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Answer all 14 questions about the student.'),
                const SizedBox(height: 16),
                for (final field in formFields) ...[
                  _buildField(field),
                  const SizedBox(height: 16),
                ],
                FilledButton(
                  onPressed: _loading ? null : _submit,
                  child: Text(_loading ? 'Checking...' : 'Check risk'),
                ),
                if (_loading) ...[
                  const SizedBox(height: 16),
                  const LinearProgressIndicator(),
                  const SizedBox(height: 8),
                  const Text(
                    'The server may be waking up. This can take about a minute.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
