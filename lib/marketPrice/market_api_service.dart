// ignore_for_file: avoid_print

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'market_price_model.dart';

class MarketApiService {
  static const String baseUrl =
      "https://api.data.gov.in/resource/9ef84268-d588-465a-a308-a864a43d0070";
  static const String apiKey =
      "579b464db66ec23bdd0000019f8da7cc8b7c4ec85b151964cc68d3b6"; // Replace with your valid key

  // ... (lines 1-13)

  static Future<List<MarketPrice>> fetchMarketPrices() async {
    final uri = Uri.parse("$baseUrl?api-key=$apiKey&format=json&limit=9000");

    final response = await http.get(uri);

    if (response.statusCode == 200) {
      // --- ADD THIS LINE FOR DEBUGGING ---
      print("API Response Body (Status 200):\n${response.body}");
      // -----------------------------------

      final data = json.decode(response.body);

      if (data['records'] == null) {
        return [];
      }

      return (data['records'] as List)
          .map((e) => MarketPrice.fromJson(e))
          .toList();
    } else {
      throw Exception(
        "Failed to fetch market prices. Status: ${response.statusCode}",
      );
    }
  }
}
