import 'dart:convert';
import 'api_service.dart';

class AiService {
  // Generate professional apology letter using Gemini AI
  static Future<String?> generateApology({
    required String craftsmanName,
    required String exhibitionName,
    required String reason,
  }) async {
    try {
      final response = await ApiService.post('/ai/generate-apology', body: {
        'craftsmanName': craftsmanName,
        'exhibitionName': exhibitionName,
        'reason': reason,
      });
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['message'];
      }
      return null;
    } catch (e) {
      print('AI Error (Apology): $e');
      return null;
    }
  }

  // AI Standby Matching - find best replacement
  static Future<Map<String, dynamic>?> matchStandby(String exhibitionId) async {
    try {
      final response = await ApiService.get('/ai/match-standby/$exhibitionId');
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('AI Error (Standby): $e');
      return null;
    }
  }

  // AI Bio Validation - check if bio is appropriate and professional
  static Future<Map<String, dynamic>?> validateBio({
    required String bio,
    required String craftCategory,
  }) async {
    try {
      final response = await ApiService.post('/ai/validate-bio', body: {
        'bio': bio,
        'craftCategory': craftCategory,
      });
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('AI Error (Validate Bio): $e');
      return null;
    }
  }

  // AI Generate Bio - Generate a professional bio based on category and skills
  static Future<String?> generateBio({
    required String craftCategory,
    String? experience,
    List<String>? specializations,
    String language = 'ar',
  }) async {
    try {
      final response = await ApiService.post('/ai/generate-bio', body: {
        'craftCategory': craftCategory,
        'experience': experience,
        'specializations': specializations,
        'language': language,
      });
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['bio'];
      }
      return null;
    } catch (e) {
      print('AI Error (Generate Bio): $e');
      return null;
    }
  }

  // Analyze Custom Order using AI
  static Future<Map<String, dynamic>?> analyzeOrder({
    required String text,
    required bool hasImage,
    required bool hasDrawing,
    String imageDescription = '',
  }) async {
    try {
      final response = await ApiService.post('/ai/analyze-order', body: {
        'text': text,
        'hasImage': hasImage,
        'hasDrawing': hasDrawing,
        'imageDescription': imageDescription,
      });
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('AI Error (Analyze Order): $e');
      return null;
    }
  }

// AI Exhibition Predictor
  static Future<Map<String, dynamic>?> predictExhibition(
      String exhibitionId) async {
    try {
      final response =
          await ApiService.get('/ai/predict-exhibition/$exhibitionId');
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('AI Error (Predictor): $e');
      return null;
    }
  }

  // AI Trust Score Analysis
  static Future<Map<String, dynamic>?> analyzeTrustScore(
      String exhibitionId) async {
    try {
      final response = await ApiService.get('/ai/trust-score/$exhibitionId');
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('AI Error (Trust Analysis): $e');
      return null;
    }
  }

// AI Delivery Estimation
  static Future<Map<String, dynamic>?> estimateDeliveryInfo({
    required String pickupAddress,
    required String dropoffAddress,
    required double distanceKm,
    required double weightKg,
    required bool isFragile,
    required String productName,
  }) async {
    try {
      final response = await ApiService.post('/ai/estimate-delivery', body: {
        'pickupAddress': pickupAddress,
        'dropoffAddress': dropoffAddress,
        'distanceKm': distanceKm,
        'weightKg': weightKg,
        'isFragile': isFragile,
        'productName': productName,
      });
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['estimation'];
      }
      return null;
    } catch (e) {
      print('AI Error (Estimate Delivery): $e');
      return null;
    }
  }
}
