import 'dart:convert';

import 'package:http/http.dart' as http;

/// Set when running or building:  --dart-define=API_URL=https://...
/// If it is empty, the app uses a mock response.
const apiUrl = String.fromEnvironment('API_URL');
const useMock = apiUrl == '';

/// An error with a message that is safe to show to the user.
class ApiException implements Exception {
  ApiException(this.message);
  final String message;
}

class Prediction {
  Prediction.fromJson(Map<String, dynamic> json)
    : atRisk = json['prediction'] == 'at_risk',
      probability = (json['probability_at_risk'] as num).toDouble(),
      message = json['message'] as String,
      disclaimer = json['disclaimer'] as String;

  final bool atRisk;
  final double probability;
  final String message;
  final String disclaimer;
}

Future<Prediction> predict(Map<String, Object> input) async {
  if (useMock) return _mockPrediction();
  try {
    final response = await http
        .post(
          Uri.parse('$apiUrl/predict'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(input),
        )
        // Render's free server sleeps when unused and can take about a minute to wake.
        .timeout(const Duration(seconds: 90));

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode == 200) return Prediction.fromJson(body);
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

/// Made-up numbers in the agreed JSON shape, for building screens only.
Future<Prediction> _mockPrediction() async {
  await Future<void>.delayed(const Duration(seconds: 1));
  return Prediction.fromJson({
    'prediction': 'at_risk',
    'probability_at_risk': 0.72,
    'message': 'This student may be at risk of failing.',
    'disclaimer': 'For educational purposes only. Not for real decisions.',
  });
}
