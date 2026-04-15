// ignore_for_file: unnecessary_null_comparison, equal_elements_in_set, avoid_print

import 'dart:convert';
import 'package:flutter/services.dart';

class OfflineChatbotService {
  List<Map<String, dynamic>> _intents = [];
  bool _isInitialized = false;

  /// Initialize by loading intents.json from assets
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      final String jsonString = await rootBundle.loadString(
        'assets/queries/intents.json',
      );
      final Map<String, dynamic> data = jsonDecode(jsonString);
      _intents = List<Map<String, dynamic>>.from(data['intents'] ?? []);
      _isInitialized = true;
    } catch (e) {
      print('Error loading intents.json: $e');
      _intents = [];
    }
  }

  /// Get response based on user query
  /// Returns response in the specified language (default: 'en')
  Future<String> getResponse(String query, {String language = 'en'}) async {
    if (!_isInitialized) {
      await initialize();
    }

    if (query.trim().isEmpty) {
      return _getDefaultResponse(language);
    }

    // Normalize query
    final normalizedQuery = query.toLowerCase().trim();

    // Try to find matching intent
    for (var intent in _intents) {
      final patterns = List<String>.from(intent['patterns'] ?? []);

      // Check if any pattern matches
      for (var pattern in patterns) {
        if (_matchesPattern(normalizedQuery, pattern.toLowerCase())) {
          // Get response in requested language
          final responses = intent['responses'] as Map<String, dynamic>?;
          if (responses != null && responses.containsKey(language)) {
            return responses[language];
          }
          // Fallback to English if language not found
          return responses?['en'] ?? _getNotFoundResponse(language);
        }
      }
    }

    // No match found
    return _getNotFoundResponse(language);
  }

  /// Simple pattern matching with keyword detection
  bool _matchesPattern(String query, String pattern) {
    // Exact match
    if (query == pattern) return true;

    // Check if query contains the pattern
    if (query.contains(pattern)) return true;

    // Check if pattern contains the query
    if (pattern.contains(query)) return true;

    // Keyword matching - extract significant words
    final queryWords = _extractKeywords(query);
    final patternWords = _extractKeywords(pattern);

    // Calculate match score
    int matchCount = 0;
    for (var word in queryWords) {
      if (patternWords.contains(word)) {
        matchCount++;
      }
    }

    // If 60% of query keywords match pattern keywords, consider it a match
    if (queryWords.isNotEmpty && matchCount / queryWords.length >= 0.6) {
      return true;
    }

    return false;
  }

  /// Extract keywords by removing common stop words
  Set<String> _extractKeywords(String text) {
    final stopWords = {
      'a',
      'an',
      'the',
      'is',
      'are',
      'was',
      'were',
      'in',
      'on',
      'at',
      'to',
      'for',
      'of',
      'and',
      'or',
      'but',
      'how',
      'what',
      'when',
      'where',
      'why',
      'my',
      'me',
      'i',
      'you',
      'he',
      'she',
      'it',
      'this',
      'that',
      'these',
      'those',
      'kya',
      'hai',
      'hain',
      'ka',
      'ki',
      'ko',
      'me',
      'se',
      'ho',
      'kaise',
      'क्या',
      'है',
      'हैं',
      'का',
      'की',
      'को',
      'में',
      'से',
      'हो',
    };

    final words = text.split(RegExp(r'\s+'));
    return words.where((w) => w.length > 2 && !stopWords.contains(w)).toSet();
  }

  /// Detect language from query
  String detectLanguage(String query) {
    // Simple language detection based on character sets
    if (RegExp(r'[\u0900-\u097F]').hasMatch(query)) {
      return 'hi'; // Hindi (Devanagari script)
    }
    if (RegExp(r'[\u0D00-\u0D7F]').hasMatch(query)) {
      return 'ml'; // Malayalam
    }
    // Check for Hinglish (mixed)
    if (RegExp(r'[a-zA-Z]').hasMatch(query) &&
        RegExp(
          r'(kya|hai|kaise|kare|hoga|mera|mere)',
        ).hasMatch(query.toLowerCase())) {
      return 'hi'; // Treat Hinglish as Hindi
    }
    return 'en'; // Default to English
  }

  String _getDefaultResponse(String language) {
    final responses = {
      'en':
          '👋 Hello! I\'m your agricultural assistant. Ask me about weather, crop protection, pests, or diseases.',
      'hi':
          '👋 नमस्ते! मैं आपका कृषि सहायक हूं। मुझसे मौसम, फसल संरक्षण, कीट या रोगों के बारे में पूछें।',
      'ml':
          '👋 ഹലോ! ഞാൻ നിങ്ങളുടെ കാർഷിക സഹായിയാണ്. കാലാവസ്ഥ, വിള സംരക്ഷണം, കീടങ്ങൾ അല്ലെങ്കിൽ രോഗങ്ങളെക്കുറിച്ച് എന്നോട് ചോദിക്കൂ.',
    };
    return responses[language] ?? responses['en']!;
  }

  String _getNotFoundResponse(String language) {
    final responses = {
      'en':
          '❓ I couldn\'t find information about that. Please contact your Krishi Officer for detailed guidance. You can ask about:\n• Weather warnings\n• Crop protection\n• Coconut diseases\n• Pepper, cashew, banana issues',
      'hi':
          '❓ मुझे इसके बारे में जानकारी नहीं मिली। विस्तृत मार्गदर्शन के लिए कृपया अपने कृषि अधिकारी से संपर्क करें। आप पूछ सकते हैं:\n• मौसम चेतावनी\n• फसल संरक्षण\n• नारियल रोग\n• काली मिर्च, काजू, केला समस्याएं',
      'ml':
          '❓ എനിക്ക് അതിനെക്കുറിച്ച് വിവരങ്ങൾ കണ്ടെത്താനായില്ല. വിശദമായ മാർഗനിർദേശത്തിനായി നിങ്ങളുടെ കൃഷി ഓഫീസറെ ബന്ധപ്പെടുക. നിങ്ങൾക്ക് ചോദിക്കാം:\n• കാലാവസ്ഥാ മുന്നറിയിപ്പുകൾ\n• വിള സംരക്ഷണം\n• തെങ്ങ് രോഗങ്ങൾ\n• കുരുമുളക്, കശുവണ്ടി, വാഴ പ്രശ്നങ്ങൾ',
    };
    return responses[language] ?? responses['en']!;
  }

  /// Get all available intents (for debugging)
  List<String> getAvailableIntents() {
    return _intents.map((i) => i['intent'].toString()).toList();
  }
}
