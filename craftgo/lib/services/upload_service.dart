import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import 'api_service.dart';
import 'session_service.dart';

/// Handles image uploads to the backend.
class UploadService {
  /// Uploads one image and returns its public URL.
  static Future<String?> uploadImage(
      File imageFile, {
        String field = 'image',
      }) async {
    try {
      final token = await SessionService.getToken();

      final request = http.MultipartRequest(
        'POST',
        Uri.parse('${ApiService.baseUrl}/upload/image'),
      );

      if (token != null && token.isNotEmpty) {
        request.headers['Authorization'] = 'Bearer $token';
      }

      final extension = imageFile.path.split('.').last.toLowerCase();

      MediaType mediaType;
      if (extension == 'png') {
        mediaType = MediaType('image', 'png');
      } else if (extension == 'webp') {
        mediaType = MediaType('image', 'webp');
      } else if (extension == 'gif') {
        mediaType = MediaType('image', 'gif');
      } else {
        mediaType = MediaType('image', 'jpeg');
      }

      request.files.add(
        await http.MultipartFile.fromPath(
          field,
          imageFile.path,
          contentType: mediaType,
        ),
      );

      final streamedResponse = await request.send();
      final responseBody = await streamedResponse.stream.bytesToString();

      if (streamedResponse.statusCode == 200 ||
          streamedResponse.statusCode == 201) {
        final decoded = jsonDecode(responseBody);

        if (decoded is Map<String, dynamic>) {
          return decoded['url']?.toString();
        }

        return null;
      }

      print(
        'Upload failed: ${streamedResponse.statusCode} - $responseBody',
      );
      return null;
    } catch (e) {
      print('Upload error: $e');
      return null;
    }
  }

  /// Uploads several images one by one and returns successful URLs.
  static Future<List<String>> uploadImages(List<File> files) async {
    final uploadedUrls = <String>[];

    for (final file in files) {
      final url = await uploadImage(file);

      if (url != null && url.isNotEmpty) {
        uploadedUrls.add(url);
      }
    }

    return uploadedUrls;
  }
}
