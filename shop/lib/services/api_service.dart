import 'dart:convert';
import 'package:http/http.dart' as http;

const String baseUrl = "http://10.0.2.2:8000/api/";

class ApiService {
  static Future<List<dynamic>> fetchProducts() async {
    final response = await http.get(Uri.parse("${baseUrl}products/"));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load products');
    }
  }

  static Future<Map<String, dynamic>> fetchProductDetail(String slug) async {
    final response = await http.get(Uri.parse("${baseUrl}products/$slug/"));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load product detail');
    }
  }
}
