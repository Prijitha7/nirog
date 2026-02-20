import 'dart:convert';
import 'package:http/http.dart' as http;

class WaterMLService {
  static const String mlUrl =
      "https://ericijeevan-water-disease-api.hf.space/predict";

  /// Call ML model
  static Future<Map<String, dynamic>> predictDisease({
    required double ph,
    required double temperature,
    required double turbidity,
  }) async {
    final response = await http.post(
      Uri.parse(mlUrl),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "ph": ph,
        "temperature": temperature,
        "turbidity": turbidity,
      }),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("ML API failed");
    }
  }

  /// MOCK real-time water fetch (replace with real API later)
  static Future<Map<String, double>> fetchRealtimeWaterData({
    required String state,
    required String district,
    required String source,
  }) async {
    await Future.delayed(const Duration(seconds: 2));

    return {"ph": 9.0, "temperature": 23.0, "turbidity": 3.04};
  }
}
