import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../models/product_model.dart';
import '../models/category_model.dart';
import '../models/order_model.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  static const String _envApiUrl = String.fromEnvironment('API_URL', defaultValue: '');

  static String get defaultBaseUrl {
    if (_envApiUrl.isNotEmpty) return _envApiUrl;
    if (kIsWeb) {
      final host = Uri.base.host.toLowerCase();
      if (host == 'localhost' || host == '127.0.0.1') {
        return 'http://localhost:5000';
      }
      if (Uri.base.origin.isNotEmpty) {
        return Uri.base.origin;
      }
      return '';
    }
    try {
      if (Platform.isAndroid) return 'http://10.0.2.2:5000';
    } catch (_) {}
    return 'http://localhost:5000';
  }

  String _baseUrl = defaultBaseUrl;
  String get baseUrl => _baseUrl;

  Future<void> initBaseUrl() async {
    if (_envApiUrl.isNotEmpty) {
      _baseUrl = _envApiUrl;
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('custom_api_base_url');
    if (saved != null && saved.isNotEmpty) {
      _baseUrl = saved;
    }
  }

  Future<void> setBaseUrl(String url) async {
    final cleaned = url.trim().replaceAll(RegExp(r'/+$'), '');
    _baseUrl = cleaned;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('custom_api_base_url', cleaned);
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  Future<void> clearAuth() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_data');
  }

  Future<void> saveUserData(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_data', jsonEncode(user.toJson()));
  }

  Future<UserModel?> getSavedUser() async {
    final prefs = await SharedPreferences.getInstance();
    final str = prefs.getString('user_data');
    if (str != null) {
      try {
        return UserModel.fromJson(jsonDecode(str));
      } catch (_) {}
    }
    return null;
  }

  Future<Map<String, String>> _headers({bool needsAuth = true}) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (needsAuth) {
      final token = await getToken();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  // --- AUTH ---
  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/api/auth/login'),
      headers: await _headers(needsAuth: false),
      body: jsonEncode({'email': email, 'password': password}),
    );
    final data = jsonDecode(response.body);
    if (response.statusCode == 200 && data['success'] == true) {
      final token = data['data']['token'];
      final user = UserModel.fromJson(data['data']['user']);
      await saveToken(token);
      await saveUserData(user);
      return {'success': true, 'user': user};
    }
    return {'success': false, 'message': data['message'] ?? 'Login gagal'};
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    String? phone,
    required String role,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/api/auth/register'),
      headers: await _headers(needsAuth: false),
      body: jsonEncode({
        'name': name,
        'email': email,
        'password': password,
        'phone': phone,
        'role': role,
      }),
    );
    final data = jsonDecode(response.body);
    if (response.statusCode == 201 && data['success'] == true) {
      final token = data['data']['token'];
      final user = UserModel.fromJson(data['data']['user']);
      await saveToken(token);
      await saveUserData(user);
      return {'success': true, 'user': user};
    }
    return {'success': false, 'message': data['message'] ?? 'Registrasi gagal'};
  }

  Future<UserModel?> getMe() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/api/auth/me'),
      headers: await _headers(needsAuth: true),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final user = UserModel.fromJson(data['data']);
      await saveUserData(user);
      return user;
    }
    return null;
  }

  Future<Map<String, dynamic>> updateProfile({
    required String name,
    required String phone,
  }) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/api/auth/profile'),
      headers: await _headers(needsAuth: true),
      body: jsonEncode({
        'name': name,
        'phone': phone,
      }),
    );
    final data = jsonDecode(response.body);
    if (response.statusCode == 200 && data['success'] == true) {
      await getMe();
    }
    return data;
  }

  Future<void> saveShippingAddress(String address) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_shipping_address', address);
  }

  Future<String> getShippingAddress() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_shipping_address') ?? 'Jl. Melati No. 12, Sukmajaya, Depok';
  }

  Future<Map<String, dynamic>> forgotPassword(String email) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/api/auth/forgot-password'),
      headers: await _headers(needsAuth: false),
      body: jsonEncode({'email': email}),
    );
    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> resetPassword(String email, String newPassword) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/api/auth/reset-password'),
      headers: await _headers(needsAuth: false),
      body: jsonEncode({'email': email, 'new_password': newPassword}),
    );
    return jsonDecode(response.body);
  }

  // --- CATEGORIES ---
  Future<List<CategoryModel>> getCategories() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/api/categories'),
      headers: await _headers(needsAuth: false),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return (data['data'] as List).map((i) => CategoryModel.fromJson(i)).toList();
    }
    return [];
  }

  // --- PRODUCTS (BUYER / PUBLIC) ---
  Future<List<ProductModel>> getProducts({String? category, String? search}) async {
    final queryParams = <String, String>{};
    if (category != null && category.isNotEmpty && category != 'Semua') {
      queryParams['category'] = category;
    }
    if (search != null && search.isNotEmpty) {
      queryParams['search'] = search;
    }

    final uri = Uri.parse('$_baseUrl/api/products').replace(queryParameters: queryParams);
    final response = await http.get(uri, headers: await _headers(needsAuth: false));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return (data['data'] as List).map((i) => ProductModel.fromJson(i)).toList();
    }
    return [];
  }

  Future<ProductModel?> getProductById(int id) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/api/products/detail/$id'),
      headers: await _headers(needsAuth: false),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return ProductModel.fromJson(data['data']);
    }
    return null;
  }

  // --- PRODUCTS (SELLER CRUD) ---
  Future<List<ProductModel>> getMyProducts({String? status}) async {
    final uri = Uri.parse('$_baseUrl/api/products/my-products').replace(
      queryParameters: status != null ? {'status': status} : null,
    );
    final response = await http.get(uri, headers: await _headers(needsAuth: true));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return (data['data'] as List).map((i) => ProductModel.fromJson(i)).toList();
    }
    return [];
  }

  Future<Map<String, dynamic>> createProduct({
    required String name,
    required double price,
    required int stock,
    required int categoryId,
    String? description,
    File? imageFile,
    Uint8List? imageBytes,
    String? imageName,
  }) async {
    final token = await getToken();
    final uri = Uri.parse('$_baseUrl/api/products');
    final request = http.MultipartRequest('POST', uri);

    request.headers['Authorization'] = 'Bearer $token';
    request.fields['name'] = name;
    request.fields['price'] = price.toString();
    request.fields['stock'] = stock.toString();
    request.fields['category_id'] = categoryId.toString();
    if (description != null) request.fields['description'] = description;

    if (imageBytes != null) {
      request.files.add(http.MultipartFile.fromBytes(
        'image',
        imageBytes,
        filename: imageName ?? 'product_${DateTime.now().millisecondsSinceEpoch}.jpg',
      ));
    } else if (imageFile != null && !kIsWeb) {
      request.files.add(await http.MultipartFile.fromPath('image', imageFile.path));
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> updateProduct({
    required int id,
    String? name,
    double? price,
    int? stock,
    int? categoryId,
    String? description,
    bool? isActive,
    File? imageFile,
    Uint8List? imageBytes,
    String? imageName,
  }) async {
    final token = await getToken();
    final uri = Uri.parse('$_baseUrl/api/products/$id');
    final request = http.MultipartRequest('PUT', uri);

    request.headers['Authorization'] = 'Bearer $token';
    if (name != null) request.fields['name'] = name;
    if (price != null) request.fields['price'] = price.toString();
    if (stock != null) request.fields['stock'] = stock.toString();
    if (categoryId != null) request.fields['category_id'] = categoryId.toString();
    if (description != null) request.fields['description'] = description;
    if (isActive != null) request.fields['is_active'] = isActive ? '1' : '0';

    if (imageBytes != null) {
      request.files.add(http.MultipartFile.fromBytes(
        'image',
        imageBytes,
        filename: imageName ?? 'product_${DateTime.now().millisecondsSinceEpoch}.jpg',
      ));
    } else if (imageFile != null && !kIsWeb) {
      request.files.add(await http.MultipartFile.fromPath('image', imageFile.path));
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> deleteProduct(int id) async {
    final response = await http.delete(
      Uri.parse('$_baseUrl/api/products/$id'),
      headers: await _headers(needsAuth: true),
    );
    return jsonDecode(response.body);
  }

  // --- SELLER DASHBOARD & ORDERS ---
  Future<Map<String, dynamic>?> getSellerDashboard() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/api/dashboard/seller'),
      headers: await _headers(needsAuth: true),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['data'];
    }
    return null;
  }

  Future<List<OrderModel>> getStoreOrders({String? status}) async {
    final uri = Uri.parse('$_baseUrl/api/orders/store-orders').replace(
      queryParameters: status != null && status != 'Semua' ? {'status': status.toLowerCase()} : null,
    );
    final response = await http.get(uri, headers: await _headers(needsAuth: true));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return (data['data'] as List).map((i) => OrderModel.fromJson(i)).toList();
    }
    return [];
  }

  Future<Map<String, dynamic>> updateOrderStatus(int id, String status) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/api/orders/$id/status'),
      headers: await _headers(needsAuth: true),
      body: jsonEncode({'status': status}),
    );
    return jsonDecode(response.body);
  }

  // --- BUYER ORDERS & CHECKOUT ---
  Future<Map<String, dynamic>> createOrder({
    required List<Map<String, dynamic>> items,
    required String shippingAddress,
    String? paymentMethod,
    String? notes,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/api/orders'),
      headers: await _headers(needsAuth: true),
      body: jsonEncode({
        'items': items,
        'shipping_address': shippingAddress,
        'payment_method': paymentMethod ?? 'qris',
        'notes': notes,
      }),
    );
    return jsonDecode(response.body);
  }

  Future<List<OrderModel>> getMyBuyerOrders({String? status}) async {
    final uri = Uri.parse('$_baseUrl/api/orders/my-orders').replace(
      queryParameters: status != null && status != 'Semua' ? {'status': status.toLowerCase()} : null,
    );
    final response = await http.get(uri, headers: await _headers(needsAuth: true));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return (data['data'] as List).map((i) => OrderModel.fromJson(i)).toList();
    }
    return [];
  }

  Future<OrderModel?> getOrderDetail(int id) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/api/orders/$id'),
      headers: await _headers(needsAuth: true),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return OrderModel.fromJson(data['data']);
    }
    return null;
  }

  // --- STORE ---
  Future<StoreModel?> getMyStore() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/api/store/my-store'),
      headers: await _headers(needsAuth: true),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return StoreModel.fromJson(data['data']);
    }
    return null;
  }

  Future<Map<String, dynamic>> updateMyStore({
    required String name,
    String? slogan,
    String? description,
    String? address,
    String? phone,
  }) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/api/store/my-store'),
      headers: await _headers(needsAuth: true),
      body: jsonEncode({
        'name': name,
        'slogan': slogan,
        'description': description,
        'address': address,
        'phone': phone,
      }),
    );
    return jsonDecode(response.body);
  }
}

