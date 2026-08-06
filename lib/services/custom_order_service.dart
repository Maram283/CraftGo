import 'dart:convert';
import 'api_service.dart';

class CustomOrderService {
  // ── TEMPLATES ──────────────────────────────────────────────────────────────

  static Future<Map<String, dynamic>?> createTemplate({
    required String titleAr,
    required String titleEn,
    required String categoryAr,
    required String categoryEn,
    required String descriptionAr,
    required String descriptionEn,
    required double basePrice,
    required int estimatedDays,
    required List<Map<String, dynamic>> fields,
  }) async {
    try {
      final response = await ApiService.post('/custom-orders/templates', body: {
        'titleAr': titleAr,
        'titleEn': titleEn,
        'categoryAr': categoryAr,
        'categoryEn': categoryEn,
        'descriptionAr': descriptionAr,
        'descriptionEn': descriptionEn,
        'basePrice': basePrice,
        'estimatedDays': estimatedDays,
        'fields': fields,
      });
      if (response.statusCode == 201) {
        return jsonDecode(response.body)['template'];
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  static Future<List<dynamic>> getTemplatesByArtisan(String artisanId) async {
    try {
      final response = await ApiService.get('/custom-orders/templates/artisan/$artisanId');
      if (response.statusCode == 200) return jsonDecode(response.body);
      return [];
    } catch (e) {
      return [];
    }
  }

  static Future<Map<String, dynamic>?> getTemplateById(String templateId) async {
    try {
      final response = await ApiService.get('/custom-orders/templates/$templateId');
      if (response.statusCode == 200) return jsonDecode(response.body);
      return null;
    } catch (e) {
      return null;
    }
  }

  static Future<bool> updateTemplate(String templateId, Map<String, dynamic> fields) async {
    try {
      final response = await ApiService.put('/custom-orders/templates/$templateId', body: fields);
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  static Future<bool> deleteTemplate(String templateId) async {
    try {
      final response = await ApiService.delete('/custom-orders/templates/$templateId');
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // ── REQUESTS ───────────────────────────────────────────────────────────────

  static Future<Map<String, dynamic>?> submitRequest({
    required String templateId,
    required Map<String, dynamic> filledFields,
  }) async {
    try {
      final response = await ApiService.post('/custom-orders/requests', body: {
        'templateId': templateId,
        'filledFields': filledFields,
      });
      if (response.statusCode == 201) {
        return jsonDecode(response.body)['request'];
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  static Future<List<dynamic>> getRequestsByArtisan(String artisanId) async {
    try {
      final response = await ApiService.get('/custom-orders/requests/artisan/$artisanId');
      if (response.statusCode == 200) return jsonDecode(response.body);
      return [];
    } catch (e) {
      return [];
    }
  }

  static Future<List<dynamic>> getRequestsByCustomer(String customerId) async {
    try {
      final response = await ApiService.get('/custom-orders/requests/customer/$customerId');
      if (response.statusCode == 200) return jsonDecode(response.body);
      return [];
    } catch (e) {
      return [];
    }
  }

  static Future<bool> artisanRespond({
    required String requestId,
    required List<Map<String, dynamic>> breakdown,
    required List<String> tasks,
    required String deliveryDate,
    required String notesAr,
    required String notesEn,
  }) async {
    try {
      final response = await ApiService.post('/custom-orders/requests/$requestId/respond', body: {
        'breakdown': breakdown,
        'tasks': tasks,
        'deliveryDate': deliveryDate,
        'notesAr': notesAr,
        'notesEn': notesEn,
      });
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  static Future<bool> updateRequestStatus(String requestId, String status) async {
    try {
      final response = await ApiService.patch('/custom-orders/requests/$requestId/status', body: {'status': status});
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  static Future<bool> signContract(String requestId) async {
    try {
      final response = await ApiService.post('/custom-orders/requests/$requestId/sign');
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
