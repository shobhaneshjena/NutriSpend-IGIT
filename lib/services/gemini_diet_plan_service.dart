import 'dart:convert';
import 'package:http/http.dart' as http;

class GeminiDietPlanService {
  static const String apiKey = "";

  static Future<Map<String, dynamic>> generateDietPlan({
    required int age,
    required String gender,
    required String profession,
    required String country,
    required String location,
    String? customPrompt,
  }) async {
    final url = Uri.parse(
      "https://generativelanguage.googleapis.com/v1beta/models/gemini-flash-latest:generateContent",
    );

    final prompt =
        """
Return ONLY valid JSON.

Rules:
- No explanations
- No markdown
- Use double quotes
- Estimate calories based on the meals you recommend

Format:

{
 "breakfast": "meal description",
 "lunch": "meal description",
 "dinner": "meal description",
 "snacks": "meal description",
 "dailyCalories": number
}

The dailyCalories value should be the estimated total calories for all meals.

Person:
Age: $age
Gender: $gender
Profession: $profession
Country: $country
Location: $location

Additional preference:
${customPrompt ?? "none"}
""";

    final body = {
      "contents": [
        {
          "parts": [
            {"text": prompt},
          ],
        },
      ],
    };

    final response = await http
        .post(
          url,
          headers: {
            "Content-Type": "application/json",
            "X-goog-api-key": apiKey,
          },
          body: jsonEncode(body),
        )
        .timeout(const Duration(minutes: 5));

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

    return jsonDecode(text.substring(start, end + 1));
  }
}
