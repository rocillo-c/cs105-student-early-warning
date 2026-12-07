import 'dart:convert';

import 'package:http/http.dart' as http;

/// Our live API on Render. To use another one (for example, on this computer):
/// --dart-define=API_URL=http://127.0.0.1:8000
const apiUrl = String.fromEnvironment(
  'API_URL',
  defaultValue: 'https://student-risk-api-bio0.onrender.com',
);

/// Sample data instead of the API, for tests:  --dart-define=USE_MOCK=true
const useMock = bool.fromEnvironment('USE_MOCK');

/// An error with a message that is safe to show to the user.
class ApiException implements Exception {
  ApiException(this.message);
  final String message;
}

/// One answer that changed the student's risk.
class Factor {
  Factor.fromJson(Map<String, dynamic> json)
    : label = json['label'] as String,
      raisesRisk = json['effect'] == 'raises_risk',
      impact = (json['impact'] as num).toDouble();

  final String label;
  final bool raisesRisk;
  final double impact; // change in probability, from 0 to 1
}

class Prediction {
  Prediction.fromJson(Map<String, dynamic> json)
    : atRisk = json['prediction'] == 'at_risk',
      probability = (json['probability_at_risk'] as num).toDouble(),
      threshold = (json['threshold'] as num).toDouble(),
      message = json['message'] as String,
      factors = [
        for (final factor in json['top_factors'] as List)
          Factor.fromJson(factor as Map<String, dynamic>),
      ],
      disclaimer = json['disclaimer'] as String;

  final bool atRisk;
  final double probability;
  final double threshold;
  final String message;
  final List<Factor> factors;
  final String disclaimer;
}

class ModelInfo {
  ModelInfo.fromJson(Map<String, dynamic> json)
    : algorithm = json['algorithm'] as String,
      dataset = json['dataset'] as String,
      trainingStudents = json['training_students'] as int,
      testStudents = json['test_students'] as int,
      threshold = (json['threshold'] as num).toDouble(),
      metrics = {
        for (final metric in (json['test_metrics'] as Map).entries)
          metric.key as String: (metric.value as num).toDouble(),
      },
      disclaimer = json['disclaimer'] as String;

  final String algorithm;
  final String dataset;
  final int trainingStudents;
  final int testStudents;
  final double threshold;
  final Map<String, double> metrics;
  final String disclaimer;
}

/// Render's free server sleeps when unused. Calling it when the app opens gives
/// it time to wake up while the user fills in the form.
Future<void> wakeServer() async {
  if (useMock) return;
  try {
    await http.get(Uri.parse('$apiUrl/health'));
  } catch (_) {
    // Ignored: if there is a real problem, predict() will report it.
  }
}

Future<Prediction> predict(Map<String, Object> input) async {
  if (useMock) return _mock(_samplePrediction, Prediction.fromJson);
  return _send(
    () => http.post(
      Uri.parse('$apiUrl/predict'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(input),
    ),
    Prediction.fromJson,
  );
}

Future<ModelInfo> fetchModelInfo() async {
  if (useMock) return _mock(_sampleModelInfo, ModelInfo.fromJson);
  return _send(
    () => http.get(Uri.parse('$apiUrl/model-info')),
    ModelInfo.fromJson,
  );
}

/// Sends a request and turns every problem into a friendly ApiException.
Future<T> _send<T>(
  Future<http.Response> Function() request,
  T Function(Map<String, dynamic>) parse,
) async {
  try {
    // Waking the free server can take about a minute, so we wait up to 90 seconds.
    final response = await request().timeout(const Duration(seconds: 90));
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode == 200) return parse(body);
    throw ApiException(body['error']['message'] as String);
  } on ApiException {
    rethrow;
  } catch (_) {
    // No internet, timeout, or an unreadable reply.
    throw ApiException(
      'Could not reach the server. Check your internet and try again.',
    );
  }
}

// ---------------------------------------------------------------------------
// Sample data with made-up numbers, for building and testing the screens only.

Future<T> _mock<T>(
  Map<String, dynamic> json,
  T Function(Map<String, dynamic>) parse,
) async {
  await Future<void>.delayed(const Duration(seconds: 1));
  return parse(json);
}

const _samplePrediction = <String, dynamic>{
  'prediction': 'at_risk',
  'probability_at_risk': 0.72,
  'threshold': 0.5,
  'message': 'This student may be at risk and could need a check-in.',
  'top_factors': [
    {'label': 'First period grade', 'effect': 'raises_risk', 'impact': 0.31},
    {
      'label': 'Extracurricular activities',
      'effect': 'lowers_risk',
      'impact': 0.05,
    },
  ],
  'disclaimer': 'For educational purposes only. Not for real decisions.',
};

const _sampleModelInfo = <String, dynamic>{
  'algorithm': 'Sample algorithm',
  'dataset': 'Sample dataset',
  'training_students': 100,
  'test_students': 10,
  'threshold': 0.5,
  'test_metrics': {
    'accuracy': 0.5,
    'precision': 0.5,
    'recall': 0.5,
    'f1_macro': 0.5,
    'roc_auc': 0.5,
  },
  'disclaimer': 'For educational purposes only. Not for real decisions.',
};
