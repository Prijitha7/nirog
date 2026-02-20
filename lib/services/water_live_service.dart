import 'dart:convert';
import 'package:http/http.dart' as http;

class WaterLiveService {
  static const String apiUrl =
      "https://kingsavatar-water-quality-check.hf.space/predict";

  static Future<Map<String, dynamic>> fetchLiveData() async {
    final response = await http.post(
      Uri.parse(apiUrl),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        // dummy payload if required by API
        "request": "live",
      }),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Failed to fetch water data");
    }
  }
}
