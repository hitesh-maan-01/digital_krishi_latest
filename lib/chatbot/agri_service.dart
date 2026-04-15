// ignore_for_file: unnecessary_type_check, constant_identifier_names, prefer_interpolation_to_compose_strings

import 'dart:convert';
import 'dart:io';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'offline_chatbot_service.dart';
import 'connectivity_service.dart';

class AgriService {
  static const String GEMINI_API_KEY =
      "AIzaSyDxeYQOfoof3LR8SIhthdlfFgqM3h8YlmY"; // replace with your key

  final OfflineChatbotService _offlineService = OfflineChatbotService();
  final ConnectivityService _connectivityService = ConnectivityService();

  /// Initialize offline service
  Future<void> initializeOfflineMode() async {
    await _offlineService.initialize();
  }

  /// Get connectivity service for monitoring
  ConnectivityService get connectivityService => _connectivityService;

  /// Check if currently in offline mode
  Future<bool> isOfflineMode() async {
    return !(await _connectivityService.checkConnectivity());
  }

  String _extractTextFromResponse(Map<String, dynamic> jsonBody) {
    try {
      final candidates = jsonBody['candidates'];
      if (candidates is List && candidates.isNotEmpty) {
        final first = candidates[0];
        if (first is Map) {
          final content = first['content'];
          if (content is Map) {
            final parts = content['parts'];
            if (parts is List && parts.isNotEmpty) {
              final part = parts[0];
              if (part is String) return part;
              if (part is Map && part.containsKey('text')) {
                return part['text'].toString();
              }
              if (part is Map && part.containsKey('content')) {
                return part['content'].toString();
              }
            }
            if (content is Map && content.containsKey('text')) {
              return content['text'].toString();
            }
          }
        }
      }

      if (jsonBody['output'] is List && jsonBody['output'].isNotEmpty) {
        final out0 = jsonBody['output'][0];
        if (out0 is Map && out0['content'] != null) {
          return out0['content'].toString();
        }
      }

      if (jsonBody['text'] != null) return jsonBody['text'].toString();

      return "";
    } catch (_) {
      return "";
    }
  }

  Future<String> sendMessage(
    String query, {
    File? imageFile,
    List<Map<String, dynamic>>? lastMessages,
  }) async {
    // Check connectivity
    final hasInternet = await _connectivityService.checkConnectivity();
    final useOfflineMode = !hasInternet;

    // If offline mode and no image, use offline service
    if (useOfflineMode && imageFile == null) {
      try {
        final language = _offlineService.detectLanguage(query);
        final response = await _offlineService.getResponse(
          query,
          language: language,
        );
        return '📱 [Offline Mode]\n\n$response';
      } catch (e) {
        return '⚠️ Offline mode error: $e\n\nPlease check your connection or contact Krishi Officer.';
      }
    }

    // If image is attached but no internet
    if (imageFile != null && useOfflineMode) {
      return '📷 Image analysis requires internet connection.\n\n❌ Currently offline. Please try again when connected to the internet.';
    }

    // Online mode - use Gemini API
    final endpoint =
        "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$GEMINI_API_KEY";

    // Build context (last 3)
    String context = "";
    if (lastMessages != null && lastMessages.isNotEmpty) {
      try {
        final take = lastMessages.take(3).toList();
        context = take
            .map(
              (m) =>
                  "${m['from'] == 'user' ? 'Farmer' : 'Assistant'}: ${m['msg']}",
            )
            .join("\n");
      } catch (_) {
        context = "";
      }
    }

    // Image prefix (trim)
    String imagePart = "";
    if (imageFile != null) {
      try {
        final bytes = await imageFile.readAsBytes();
        final b64 = base64Encode(bytes);
        final prefix = b64.length > 800 ? b64.substring(0, 800) : b64;
        imagePart = "\n\n[ImageBase64Prefix]: $prefix ... (truncated)";
      } catch (_) {
        imagePart = "\n\n[Image attached but could not be read]";
      }
    }

    final prompt =
        """
You are a trusted Agricultural Assistant for farmers in Kerala.

CRITICAL LANGUAGE RULE:
- You MUST respond in THE EXACT SAME LANGUAGE as the farmer's query.
- If query is in English → respond in English
- If query is in Hindi → respond in Hindi  
- If query is in Malayalam → respond in Malayalam
- If query is in mixed language (Hinglish) → respond in mixed language
- DO NOT switch languages unless the farmer switches first
- provide details for all india if asked

Instructions:
1. Use ONLY ICAR, KAU, IMD, govt bulletins & verified agri data.
2. Keep answers short (2–4 lines) in simple, clear language.
3. Add source at end.
4. If image attached → analyze and diagnose, suggest prevention.
5. If unsure → say "Please contact Krishi Officer."
6. Use helpful emojis.
7. Use previous chat context for better relevance.
8. If new query relates to previous conversation, build on it; otherwise start fresh.

Conversation Context:
$context

Farmer Query:
$query
$imagePart
""";

    final body = {
      "model": "gemini-2.5-flash",
      "contents": [
        {
          "parts": [
            {"text": prompt},
          ],
        },
      ],
    };

    try {
      final uri = Uri.parse(endpoint);
      final response = await http
          .post(
            uri,
            headers: {"Content-Type": "application/json"},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 45));

      Map<String, dynamic>? jsonBody;
      try {
        jsonBody = jsonDecode(response.body) as Map<String, dynamic>?;
      } catch (_) {
        jsonBody = null;
      }

      if (response.statusCode == 200 && jsonBody != null) {
        final extracted = _extractTextFromResponse(jsonBody);
        if (extracted.trim().isEmpty) {
          return "⚠️ API returned unexpected content. Please try again.";
        }
        return extracted;
      } else {
        if (jsonBody != null && jsonBody['error'] != null) {
          final err = jsonBody['error'];
          if (err is Map && err['message'] != null) {
            final msg = err['message'].toString();
            return "⚠️ API ERROR: $msg";
          }
        }
        final bodyPreview = (response.body.length > 800)
            ? response.body.substring(0, 800) + "..."
            : response.body;
        return "⚠️ API ERROR (status ${response.statusCode}): $bodyPreview";
      }
    } on TimeoutException {
      // Fallback to offline mode on timeout
      try {
        final language = _offlineService.detectLanguage(query);
        final response = await _offlineService.getResponse(
          query,
          language: language,
        );
        return '⏳ Server timeout. Switched to offline mode.\n\n📱 [Offline Mode]\n\n$response';
      } catch (e) {
        return "⏳ Server took too long and offline mode failed. Please try again.";
      }
    } on SocketException {
      // Network error - use offline mode
      try {
        final language = _offlineService.detectLanguage(query);
        final response = await _offlineService.getResponse(
          query,
          language: language,
        );
        return '🌐 No internet connection. Switched to offline mode.\n\n📱 [Offline Mode]\n\n$response';
      } catch (e) {
        return "🌐 No internet connection and offline mode failed. Please check your connection.";
      }
    } catch (e) {
      // General error - try offline fallback
      try {
        final language = _offlineService.detectLanguage(query);
        final response = await _offlineService.getResponse(
          query,
          language: language,
        );
        return '⚠️ Error occurred. Switched to offline mode.\n\n📱 [Offline Mode]\n\n$response';
      } catch (offlineError) {
        return "⚠️ ERROR: $e";
      }
    }
  }

  Future<String> translateText(String original, String target) async {
    final hasInternet = await _connectivityService.checkConnectivity();

    if (!hasInternet) {
      return '⚠️ Translation requires online mode. Currently offline.';
    }

    final prompt =
        "Translate the following agricultural chatbot answer into $target. Only translate, no extra text:\n$original";
    final res = await sendMessage(prompt, imageFile: null, lastMessages: null);
    return res;
  }

  void dispose() {
    _connectivityService.dispose();
  }
}
