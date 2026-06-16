import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/can_data.dart';

class ApiService {
  static const String url =
      "http://172.16.223.200:8000/latest";

  static Future<CanData> fetchData() async {
  final response = await http.get(Uri.parse(url));

  print("Status: ${response.statusCode}");
  print("Body: ${response.body}");

  if (response.statusCode == 200) {
    return CanData.fromJson(jsonDecode(response.body));
  }

  throw Exception("Failed");
}
}