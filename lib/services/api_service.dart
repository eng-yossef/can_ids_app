// import 'dart:convert';
// import 'package:http/http.dart' as http;
// import '../models/can_data.dart';

// class ApiService {
//   static const String url =
//       "http://172.16.223.200:8000/latest";

//   static Future<CanData> fetchData() async {
//   final response = await http.get(Uri.parse(url));

//   print("Status: ${response.statusCode}");
//   print("Body: ${response.body}");

//   if (response.statusCode == 200) {
//     return CanData.fromJson(jsonDecode(response.body));
//   }

//   throw Exception("Failed");
// }
// }

// lib/services/api_service.dart
import 'dart:async';
import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../models/can_data.dart';

class ApiService {
  // Change to your server IP (use ws:// for WebSocket)
  static const String wsUrl = "ws://172.16.223.200:8000/ws";

  /// Connects to the WebSocket and returns a stream of CanData objects.
  /// The stream never closes unless an error occurs.
  static Stream<CanData> connectToWebSocket() async* {
    final channel = WebSocketChannel.connect(Uri.parse(wsUrl));

    // Listen for messages from the server
    await for (final message in channel.stream) {
      // message is a String if the server sends text frames
      final json = jsonDecode(message as String);
      final data = CanData.fromJson(json);
      yield data;
    }
  }
}