import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class AIService {
  static const String _baseUrl = 'http://localhost:8000/api/v1';

  static Future<List<String>?> predictSymbols(String room, int hour, int day) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/predict_symbols'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'room': room,
          'hour_of_day': hour,
          'day_of_week': day,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final dynamic list = data['predicted_symbols'];
        return List<String>.from(list);
      }
    } catch (e) {
      debugPrint('Prediction Service offline or failed: $e');
    }
    return null;
  }

  static Future<Map<String, dynamic>?> analyzeSentiment(String text) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/analyze-sentiment'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'text': text,
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
    } catch (e) {
      debugPrint('Sentiment Analysis offline or failed: $e');
    }
    return null;
  }
}
