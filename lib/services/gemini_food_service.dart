import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class GeminiFoodService {
  static const String apiKey = "";

  static Future<Map<String, dynamic>> analyzeFoodImage(File image) async {
    final bytes = await image.readAsBytes();
    final base64Image = base64Encode(bytes);

    final url = Uri.parse(
      "https://generativelanguage.googleapis.com/v1beta/models/gemini-flash-latest:generateContent",
    );

    final prompt = """
Analyze the food in this image.

Return ONLY JSON.

{
 "foods": ["food1","food2"],
 "totalCalories": number,
 "isVeg": true/false,
 "isHealthy": true/false
}

Rules:
- totalCalories MUST ALWAYS be present
- estimate if unsure
- no text outside JSON
""";

    final body = {
      "contents": [
        {
          "parts": [
            {"text": prompt},
            {
              "inlineData": {"mimeType": "image/jpeg", "data": base64Image},
            },
          ],
        },
      ],
    };

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json", "X-goog-api-key": apiKey},
      body: jsonEncode(body),
    );

    final decoded = jsonDecode(response.body);

    if (decoded["error"] != null) {
      throw Exception(decoded["error"]["message"]);
    }

    final text = decoded["candidates"][0]["content"]["parts"][0]["text"];

    final start = text.indexOf("{");
    final end = text.lastIndexOf("}");

    if (start == -1 || end == -1) {
      throw Exception("Invalid AI response");
    }

    final jsonString = text.substring(start, end + 1);
    final result = jsonDecode(jsonString);

    /// Guarantee fields exist
    result["foods"] ??= [];
    result["isVeg"] ??= true;
    result["isHealthy"] ??= true;

    /// no allow null calories
    if (result["totalCalories"] == null) {
      result["totalCalories"] = estimateCalories(result["foods"]);
    }

    return result;
  }

  /// fallback calorie estimator
  static int estimateCalories(List foods) {
    Map<String, int> calorieDB = {
      "rice": 200,
      "dal": 150,
      "roti": 120,
      "paneer": 250,
      "chicken": 300,
      "egg": 80,
      "salad": 50,
      "burger": 400,
      "pizza": 500,
      "sandwich": 250,
    };

    int total = 0;

    for (var f in foods) {
      final key = f.toString().toLowerCase();
      total += calorieDB[key] ?? 200;
    }

    return total == 0 ? 200 : total;
  }
}
