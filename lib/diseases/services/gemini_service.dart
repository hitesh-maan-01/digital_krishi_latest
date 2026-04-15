// ignore_for_file: avoid_print, duplicate_ignore

import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/prediction_result.dart';

class GeminiService {
  final String apiKey = "AIzaSyDxeYQOfoof3LR8SIhthdlfFgqM3h8YlmY";

  Future<PredictionResult?> analyzeImage(File imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      final base64Image = base64Encode(bytes);

      final url = Uri.parse(
        "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$apiKey",
      );

      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "contents": [
            {
              "parts": [
                {
                  "text": """
You are an expert agricultural assistant.

Analyze this plant image carefully and respond ONLY in VALID JSON.

STRICT FORMAT:
{
  "crop": "string",
  "condition": "string",
  "isHealthy": true/false,
  "confidence": number (0-100),
  "disease_details": "string",
  "treatment": "string",
  "prevention": "string"
}

Rules:
- No explanation outside JSON
- No markdown, no backticks
- If healthy → condition = "Healthy"
- Keep treatment simple (farmer friendly)
- Keep prevention short
- Confidence must be 0–100 number
""",
                },
                {
                  "inlineData": {"mimeType": "image/jpeg", "data": base64Image},
                },
              ],
            },
          ],
        }),
      );

      if (response.statusCode != 200) {
        // ignore: avoid_print
        print("API Error: ${response.body}");
        return null;
      }

      final data = jsonDecode(response.body);

      final textResponse =
          data["candidates"]?[0]?["content"]?["parts"]?[0]?["text"];
      print("Gemini Raw Response:");
      print(textResponse);

      if (textResponse == null) {
        print("No response text from Gemini");
        return null;
      }

      /// 🔥 CLEAN JSON (handles bad formatting)
      final cleanedText = _extractJson(textResponse);

      Map<String, dynamic> jsonResult;

      try {
        jsonResult = jsonDecode(cleanedText);
      } catch (e) {
        print("JSON Parse Error: $e");
        return null;
      }

      return PredictionResult.fromGeminiJson(jsonResult);
    } catch (e) {
      print("Gemini Error: $e");
      return null;
    }
  }

  /// 🔥 Extract JSON safely from Gemini response
  String _extractJson(String text) {
    try {
      // Remove markdown if present
      text = text.replaceAll("```json", "").replaceAll("```", "");

      final start = text.indexOf('{');
      final end = text.lastIndexOf('}');

      if (start != -1 && end != -1) {
        return text.substring(start, end + 1);
      }

      throw Exception("No valid JSON found");
    } catch (e) {
      print("JSON Extraction Error: $e");
      rethrow;
    }
  }
}
