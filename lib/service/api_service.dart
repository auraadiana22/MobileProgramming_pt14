import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import '../model/product.dart';

class ApiService {
  // Untuk Flutter Web / Chrome
  static const String baseUrl = 'http://127.0.0.1:8000/api';

  // Kalau nanti pakai emulator Android, ganti baseUrl jadi:
  // static const String baseUrl = 'http://10.0.2.2:8000/api';

  static const Duration timeoutDuration = Duration(seconds: 30);

  // =========================
  // GET PRODUCTS
  // =========================
  static Future<List<Product>> getProducts() async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/products'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          )
          .timeout(timeoutDuration);

      print('Get Products Status: ${response.statusCode}');
      print('Get Products Body: ${response.body}');

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);

        if (decoded is Map<String, dynamic>) {
          if (decoded.containsKey('data') && decoded['data'] is List) {
            final List data = decoded['data'];
            return data.map((item) => Product.fromJson(item)).toList();
          }

          if (decoded.containsKey('products') && decoded['products'] is List) {
            final List data = decoded['products'];
            return data.map((item) => Product.fromJson(item)).toList();
          }

          return [Product.fromJson(decoded)];
        }

        if (decoded is List) {
          return decoded.map((item) => Product.fromJson(item)).toList();
        }

        throw Exception('Format response tidak dikenali');
      }

      if (response.statusCode == 404) {
        throw Exception('Endpoint tidak ditemukan: $baseUrl/products');
      }

      throw Exception('Gagal mengambil data product: ${response.statusCode}');
    } catch (e) {
      print('Error getProducts: $e');
      throw Exception('Error: $e');
    }
  }

  // =========================
  // GET PRODUCT BY ID
  // =========================
  static Future<Product> getProductById(int id) async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/products/$id'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          )
          .timeout(timeoutDuration);

      print('Get Product By ID Status: ${response.statusCode}');
      print('Get Product By ID Body: ${response.body}');

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);

        if (decoded is Map<String, dynamic>) {
          if (decoded.containsKey('data') && decoded['data'] is Map) {
            return Product.fromJson(decoded['data']);
          }

          return Product.fromJson(decoded);
        }

        throw Exception('Format response tidak dikenali');
      }

      if (response.statusCode == 404) {
        throw Exception('Produk tidak ditemukan');
      }

      throw Exception('Gagal memuat produk: ${response.statusCode}');
    } catch (e) {
      print('Error getProductById: $e');
      throw Exception('Error: $e');
    }
  }

  // =========================
  // DELETE PRODUCT
  // =========================
  static Future<void> deleteProduct(int id) async {
    try {
      final response = await http
          .delete(
            Uri.parse('$baseUrl/products/$id'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          )
          .timeout(timeoutDuration);

      print('Delete Product Status: ${response.statusCode}');
      print('Delete Product Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 204) {
        return;
      }

      throw Exception('Gagal menghapus produk: ${response.statusCode}');
    } catch (e) {
      print('Error deleteProduct: $e');
      throw Exception('Error: $e');
    }
  }

  // =========================
  // CREATE PRODUCT
  // =========================
  static Future<Product> createProduct({
    required String name,
    required String description,
    required int price,
    required int stock,
    String? image,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/products'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({
              'name': name,
              'description': description,
              'price': price,
              'stock': stock,
              'image': image,
            }),
          )
          .timeout(timeoutDuration);

      print('Create Product Status: ${response.statusCode}');
      print('Create Product Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final decoded = jsonDecode(response.body);

        if (decoded is Map<String, dynamic>) {
          if (decoded.containsKey('data') && decoded['data'] is Map) {
            return Product.fromJson(decoded['data']);
          }

          return Product.fromJson(decoded);
        }

        throw Exception('Format response tidak dikenali');
      }

      try {
        final error = jsonDecode(response.body);
        throw Exception(error['message'] ?? 'Gagal membuat produk');
      } catch (_) {
        throw Exception('Gagal membuat produk: ${response.statusCode}');
      }
    } catch (e) {
      print('Error createProduct: $e');
      throw Exception('Error: $e');
    }
  }

  // =========================
  // UPDATE PRODUCT
  // =========================
  static Future<Product> updateProduct({
    required int id,
    String? name,
    String? description,
    int? price,
    int? stock,
    String? image,
  }) async {
    try {
      final Map<String, dynamic> body = {};

      if (name != null && name.isNotEmpty) {
        body['name'] = name;
      }

      if (description != null && description.isNotEmpty) {
        body['description'] = description;
      }

      if (price != null) {
        body['price'] = price;
      }

      if (stock != null) {
        body['stock'] = stock;
      }

      if (image != null && image.isNotEmpty) {
        body['image'] = image;
      }

      final response = await http
          .put(
            Uri.parse('$baseUrl/products/$id'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(body),
          )
          .timeout(timeoutDuration);

      print('Update Product Status: ${response.statusCode}');
      print('Update Product Body: ${response.body}');

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);

        if (decoded is Map<String, dynamic>) {
          if (decoded.containsKey('data') && decoded['data'] is Map) {
            return Product.fromJson(decoded['data']);
          }

          return Product.fromJson(decoded);
        }

        throw Exception('Format response tidak dikenali');
      }

      try {
        final error = jsonDecode(response.body);
        throw Exception(error['message'] ?? 'Gagal update produk');
      } catch (_) {
        throw Exception('Gagal update produk: ${response.statusCode}');
      }
    } catch (e) {
      print('Error updateProduct: $e');
      throw Exception('Error: $e');
    }
  }

  // =========================
  // UPLOAD IMAGE PRODUCT
  // =========================
  static Future<Product> uploadImagePath(int id, String imagePath) async {
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/products/$id/upload-image'),
      );

      request.headers.addAll({'Accept': 'application/json'});

      request.files.add(await http.MultipartFile.fromPath('image', imagePath));

      final streamedResponse = await request.send().timeout(timeoutDuration);
      final response = await http.Response.fromStream(streamedResponse);

      print('Upload Image Path Status: ${response.statusCode}');
      print('Upload Image Path Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final decoded = jsonDecode(response.body);

        if (decoded is Map<String, dynamic>) {
          if (decoded.containsKey('data') && decoded['data'] is Map) {
            return Product.fromJson(decoded['data']);
          }

          return Product.fromJson(decoded);
        }

        throw Exception('Format response upload gambar tidak dikenali');
      }

      throw Exception('Gagal upload gambar: ${response.statusCode}');
    } catch (e) {
      print('Error uploadImagePath: $e');
      throw Exception('Error: $e');
    }
  }

  static Future<Product> uploadImageBytes(
    int id,
    Uint8List imageBytes,
    String fileName,
  ) async {
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/products/$id/upload-image'),
      );

      request.headers.addAll({'Accept': 'application/json'});

      request.files.add(
        http.MultipartFile.fromBytes('image', imageBytes, filename: fileName),
      );

      final streamedResponse = await request.send().timeout(timeoutDuration);
      final response = await http.Response.fromStream(streamedResponse);

      print('Upload Image Bytes Status: ${response.statusCode}');
      print('Upload Image Bytes Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final decoded = jsonDecode(response.body);

        if (decoded is Map<String, dynamic>) {
          if (decoded.containsKey('data') && decoded['data'] is Map) {
            return Product.fromJson(decoded['data']);
          }

          return Product.fromJson(decoded);
        }

        throw Exception('Format response upload gambar tidak dikenali');
      }

      throw Exception('Gagal upload gambar: ${response.statusCode}');
    } catch (e) {
      print('Error uploadImageBytes: $e');
      throw Exception('Error: $e');
    }
  }

  // =========================
  // TEST API RESPONSE
  // =========================
  static Future<void> testApiResponse() async {
    try {
      print('Testing API Response...');

      final response = await http
          .get(
            Uri.parse('$baseUrl/products'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 10));

      print('Status Code: ${response.statusCode}');
      print('Response Type: ${response.headers['content-type']}');
      print('Response Body: ${response.body}');

      final decoded = jsonDecode(response.body);
      print('Decoded Type: ${decoded.runtimeType}');

      if (decoded is List) {
        print('Response adalah List dengan ${decoded.length} item');
      } else if (decoded is Map) {
        print('Response adalah Map dengan keys: ${decoded.keys}');

        if (decoded.containsKey('data')) {
          print(
            'Key data ditemukan dengan tipe: ${decoded['data'].runtimeType}',
          );
        }
      }
    } catch (e) {
      print('Error testApiResponse: $e');
    }
  }
}
