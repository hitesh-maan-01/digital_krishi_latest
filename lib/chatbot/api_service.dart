// import 'dart:convert';
// import 'dart:io';
// import 'package:http/http.dart' as http;
// import 'connectivity_service.dart';
// import 'offline_chatbot_service.dart';

// class ApiService {
//   final String baseUrl;
//   final ConnectivityService _connectivityService = ConnectivityService();
//   final OfflineChatbotService _offlineChatbot = OfflineChatbotService();

//   ApiService({this.baseUrl = "http://10.0.2.2:8000"});
//   // For Android Emulator: use 10.0.2.2
//   // For iOS Simulator: use 127.0.0.1
//   // For real device: use your PC's IP (e.g., 192.168.1.100:8000)

//   /// Initialize offline chatbot
//   Future<void> initialize() async {
//     await _offlineChatbot.initialize();
//   }

//   /// Send text query - tries online first, falls back to offline
//   Future<Map<String, dynamic>> sendQuery(String query) async {
//     // Check connectivity
//     bool isConnected = await _connectivityService.checkConnectivity();

//     if (!isConnected) {
//       // Use offline chatbot
//       String language = _offlineChatbot.detectLanguage(query);
//       String response = await _offlineChatbot.getResponse(
//         query,
//         language: language,
//       );
//       return {'answer': response, 'source': 'offline', 'language': language};
//     }

//     // Try FastAPI backend
//     try {
//       var uri = Uri.parse("$baseUrl/chat");
//       var request = http.MultipartRequest('POST', uri);
//       request.fields['query'] = query;

//       var response = await request.send().timeout(const Duration(seconds: 10));

//       var respStr = await response.stream.bytesToString();

//       if (response.statusCode == 200) {
//         var data = jsonDecode(respStr);
//         data['source'] = 'online';
//         return data;
//       } else {
//         throw Exception("Backend error: ${response.statusCode}");
//       }
//     } catch (e) {
//       // Fallback to offline on error
//       print('API call failed: $e. Using offline chatbot.');
//       String language = _offlineChatbot.detectLanguage(query);
//       String response = await _offlineChatbot.getResponse(
//         query,
//         language: language,
//       );
//       return {
//         'answer': response,
//         'source': 'offline_fallback',
//         'language': language,
//         'error': e.toString(),
//       };
//     }
//   }

//   /// Send query with image - requires online connection
//   Future<Map<String, dynamic>> sendQueryWithImage(
//     String query,
//     File imageFile,
//   ) async {
//     bool isConnected = await _connectivityService.checkConnectivity();

//     if (!isConnected) {
//       return {
//         'answer':
//             '📷 Image analysis requires internet connection. Please try again when online.',
//         'source': 'offline',
//         'requiresOnline': true,
//       };
//     }

//     try {
//       var uri = Uri.parse("$baseUrl/chat");
//       var request = http.MultipartRequest('POST', uri);
//       request.fields['query'] = query;
//       request.files.add(
//         await http.MultipartFile.fromPath('image', imageFile.path),
//       );

//       var response = await request.send().timeout(const Duration(seconds: 30));

//       var respStr = await response.stream.bytesToString();

//       if (response.statusCode == 200) {
//         var data = jsonDecode(respStr);
//         data['source'] = 'online';
//         return data;
//       } else {
//         throw Exception("Backend error: ${response.statusCode}");
//       }
//     } catch (e) {
//       return {
//         'answer':
//             '❌ Failed to analyze image. Please check your connection and try again.',
//         'source': 'error',
//         'error': e.toString(),
//       };
//     }
//   }

//   void dispose() {
//     _connectivityService.dispose();
//   }
// }
