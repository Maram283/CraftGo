import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'api_service.dart';

class StoryService {
  static String? lastError;

  // ── Feed ───────────────────────────────────────────────────────────────────
  static Future<List<dynamic>> getFeed() async {
    try {
      final response = await ApiService.get('/stories');

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        return decoded is List ? decoded : <dynamic>[];
      }

      lastError = 'GET /stories failed: ${response.statusCode} ${response.body}';
      return [];
    } catch (e) {
      lastError = 'GET /stories error: $e';
      return [];
    }
  }

  static Future<List<dynamic>> getByArtisan(String artisanId) async {
    try {
      final response =
      await ApiService.get('/stories/artisan/$artisanId');

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        return decoded is List ? decoded : <dynamic>[];
      }

      lastError =
      'GET /stories/artisan/$artisanId failed: ${response.statusCode} ${response.body}';
      return [];
    } catch (e) {
      lastError = 'GET artisan stories error: $e';
      return [];
    }
  }

  // ── Create ────────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>?> createStory({
    required String textAr,
    String textEn = '',
    String? imageUrl,
    String? artisanId,
  }) async {
    lastError = null;

    try {
      final body = <String, dynamic>{
        'textAr': textAr,
        'textEn': textEn.trim().isEmpty ? textAr : textEn,
        if (imageUrl != null && imageUrl.trim().isNotEmpty)
          'imageUrl': imageUrl.trim(),
        if (artisanId != null && artisanId.trim().isNotEmpty)
          'artisanId': artisanId.trim(),
      };

      final response = await ApiService.post('/stories', body: body);

      debugPrint(
        'Create Story Response: ${response.statusCode} ${response.body}',
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final decoded = jsonDecode(response.body);

        if (decoded is Map<String, dynamic>) {
          final story = decoded['story'];

          if (story is Map) {
            return Map<String, dynamic>.from(story);
          }

          return decoded;
        }

        lastError = 'Invalid response format from story API';
        return null;
      }

      lastError =
      'Create story failed: ${response.statusCode} ${response.body}';
      return null;
    } catch (e) {
      lastError = 'Create story error: $e';
      debugPrint(lastError);
      return null;
    }
  }

  // ── Like / Unlike ─────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>?> toggleLike(String storyId) async {
    try {
      final response = await ApiService.post('/stories/$storyId/like');

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        return decoded is Map<String, dynamic> ? decoded : null;
      }

      lastError =
      'Toggle like failed: ${response.statusCode} ${response.body}';
      return null;
    } catch (e) {
      lastError = 'Toggle like error: $e';
      return null;
    }
  }

  // ── Delete ────────────────────────────────────────────────────────────────
  static Future<bool> deleteStory(String storyId) async {
    try {
      final response = await ApiService.delete('/stories/$storyId');
      final ok = response.statusCode == 200 || response.statusCode == 204;

      if (!ok) {
        lastError =
        'Delete story failed: ${response.statusCode} ${response.body}';
      }

      return ok;
    } catch (e) {
      lastError = 'Delete story error: $e';
      return false;
    }
  }
}
