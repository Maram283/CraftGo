import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http_parser/http_parser.dart';

class CloudinaryService {
  static const String cloudName = 'xg8rqryv';
  static const String uploadPreset = 'craftgo_preset';

// lib/services/cloudinary_service.dart

  static Future<String?> uploadImage(XFile imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      final fileName = imageFile.name;
      final extension = fileName.split('.').last.toLowerCase();

      String mimeType;
      switch (extension) {
        case 'jpg':
        case 'jpeg':
          mimeType = 'image/jpeg';
          break;
        case 'png':
          mimeType = 'image/png';
          break;
        case 'gif':
          mimeType = 'image/gif';
          break;
        case 'webp':
          mimeType = 'image/webp';
          break;
        default:
          mimeType = 'image/jpeg';
      }

      final formData = FormData.fromMap({
        'file': MultipartFile.fromBytes(
          bytes,
          filename: fileName,
          contentType: MediaType.parse(mimeType),
        ),
        'upload_preset': uploadPreset,
      });

      final dio = Dio();
      final response = await dio.post(
        'https://api.cloudinary.com/v1_1/$cloudName/image/upload',
        data: formData,
        // Removed explicit header to let Dio set boundary automatically
      );

      if (response.statusCode == 200) {
        return response.data['secure_url'] as String;
      }
      return null;
    } catch (e) {
      print('Cloudinary upload error: $e');
      return null;
    }
  }
  // static Future<String?> uploadImage(XFile imageFile) async {
  //   try {
  //     final bytes = await imageFile.readAsBytes();
  //     final fileName = imageFile.name;
  //     final extension = fileName.split('.').last.toLowerCase();

  //     String mimeType;
  //     switch (extension) {
  //       case 'jpg':
  //       case 'jpeg':
  //         mimeType = 'image/jpeg';
  //         break;
  //       case 'png':
  //         mimeType = 'image/png';
  //         break;
  //       case 'gif':
  //         mimeType = 'image/gif';
  //         break;
  //       case 'webp':
  //         mimeType = 'image/webp';
  //         break;
  //       default:
  //         mimeType = 'image/jpeg';
  //     }

  //     final formData = FormData.fromMap({
  //       'file': MultipartFile.fromBytes(
  //         bytes,
  //         filename: fileName,
  //         contentType: MediaType.parse(mimeType),
  //       ),
  //       'upload_preset': uploadPreset,
  //     });

  //     final dio = Dio();
  //     final response = await dio.post(
  //       'https://api.cloudinary.com/v1_1/$cloudName/image/upload',
  //       data: formData,
  //       options: Options(
  //         headers: {'Content-Type': 'multipart/form-data'},
  //       ),
  //     );

  //     if (response.statusCode == 200) {
  //       return response.data['secure_url'] as String;
  //     }
  //     return null;
  //   } catch (e) {
  //     print('Cloudinary upload error: $e');
  //     return null;
  //   }
  // }

  static Future<List<String>> uploadMultipleImages(List<XFile> images) async {
    List<String> urls = [];
    for (final image in images) {
      final url = await uploadImage(image);
      if (url != null) urls.add(url);
    }
    return urls;
  }
}
