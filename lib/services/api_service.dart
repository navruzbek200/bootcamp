import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';
import '../models/user.dart';

class ApiService {
  static const String baseUrl = 'https://fakestoreapi.com';

  Future<String> login({required String username, required String password}) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'password': password}),
    );
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Invalid username or password');
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return data['token'] as String;
  }

  Future<User> fetchUserByUsername(String username) async {
    final response = await http.get(Uri.parse('$baseUrl/users'));
    if (response.statusCode != 200) {
      throw Exception('Failed to load user');
    }
    final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
    final match = data.cast<Map<String, dynamic>>().firstWhere(
          (u) => u['username'] == username,
          orElse: () => data.first as Map<String, dynamic>,
        );
    return User.fromJson(match);
  }

  Future<Map<String, dynamic>> createCart({
    required int userId,
    required List<Map<String, dynamic>> products,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/carts'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'userId': userId,
        'date': DateTime.now().toIso8601String(),
        'products': products,
      }),
    );
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to create cart');
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<List<Product>> fetchProducts({String? category}) async {
    final uri = category == null || category == 'All'
        ? Uri.parse('$baseUrl/products')
        : Uri.parse('$baseUrl/products/category/${Uri.encodeComponent(category)}');
    final response = await http.get(uri);
    if (response.statusCode != 200) {
      throw Exception('Failed to load products');
    }
    final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
    return data.map((e) => Product.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Product> fetchProduct(int id) async {
    final response = await http.get(Uri.parse('$baseUrl/products/$id'));
    if (response.statusCode != 200) {
      throw Exception('Failed to load product');
    }
    return Product.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<List<String>> fetchCategories() async {
    final response = await http.get(Uri.parse('$baseUrl/products/categories'));
    if (response.statusCode != 200) {
      throw Exception('Failed to load categories');
    }
    final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
    return data.map((e) => e.toString()).toList();
  }
}
