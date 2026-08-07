import 'dart:convert';
import 'api_service.dart';

class ProductsService {
  // Get all products (public)
  static Future<List<dynamic>> getAllProducts() async {
    try {
      final response = await ApiService.get('/products');
      if (response.statusCode == 200) return jsonDecode(response.body);
      return [];
    } catch (e) {
      return [];
    }
  }

  // Get products for a specific craftsman
  static Future<List<dynamic>> getProductsByCraftsman(String craftsmanId) async {
    try {
      final response = await ApiService.get('/products/craftsman/$craftsmanId');
      if (response.statusCode == 200) return jsonDecode(response.body);
      return [];
    } catch (e) {
      return [];
    }
  }

  // Create a new product
  static Future<Map<String, dynamic>?> createProduct({
    required String craftsmanId,
    required String titleAr,
    required String titleEn,
    required String description,
    required String materials,
    required String dimensions,
    required String colors,
    required double price,
    required String category,
    required bool isPublic,
    String? imageUrl,
  }) async {
    try {
      final response = await ApiService.post('/products', body: {
        'craftsmanId': craftsmanId,
        'titleAr': titleAr,
        'titleEn': titleEn,
        'description': description,
        'materials': materials,
        'dimensions': dimensions,
        'colors': colors,
        'price': price,
        'category': category,
        'isPublic': isPublic,
        if (imageUrl != null && imageUrl.isNotEmpty)
          'imageUrl': imageUrl,
      });

      if (response.statusCode == 201) {
        final decoded = jsonDecode(response.body);
        final product = decoded['product'];

        if (product is Map) {
          return Map<String, dynamic>.from(product);
        }
      }

      return null;
    } catch (e) {
      return null;
    }
  }

  // Update a product
  static Future<Map<String, dynamic>?> updateProduct(
      String productId,
      Map<String, dynamic> fields,
      ) async {
    try {
      final response =
      await ApiService.put('/products/$productId', body: fields);

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        final product = decoded['product'];

        if (product is Map) {
          return Map<String, dynamic>.from(product);
        }
      }

      return null;
    } catch (e) {
      return null;
    }
  }

  // Delete a product
  static Future<bool> deleteProduct(String productId) async {
    try {
      final response = await ApiService.delete('/products/$productId');
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // Place a product order (standard)
  static Future<Map<String, dynamic>?> placeOrder({
    required String productId,
    required String interactionId,
    required int quantity,
    required String deliveryAddress,
    required String paymentMethod,
  }) async {
    try {
      final response = await ApiService.post('/orders', body: {
        'items': [
          {
            'productId': productId,
            'interactionId': interactionId,
            'quantity': quantity
          }
        ],
        'deliveryAddress': deliveryAddress,
        'paymentMethod': paymentMethod
      });
      if (response.statusCode == 201) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Get craftsman orders (standard product orders) — uses /orders/artisan with token auth
  static Future<List<dynamic>> getCraftsmanOrders(String craftsmanId) async {
    try {
      // /orders/artisan uses the JWT token to identify the artisan automatically
      final response = await ApiService.get('/orders/artisan');
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        if (body is Map && body['orders'] != null) {
          return List<dynamic>.from(body['orders']);
        } else if (body is List) {
          return body;
        }
        return [];
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  // Update order status
  static Future<bool> updateOrderStatus(String orderId, String status) async {
    try {
      final response = await ApiService.patch('/orders/$orderId/status', body: {'status': status});
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
