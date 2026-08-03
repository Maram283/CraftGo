import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_service.dart';
import 'session_service.dart';

class NotificationService {
  static Future<List<dynamic>> getNotifications() async {
    final token = await SessionService.getToken();

    final response = await http.get(
      Uri.parse('${ApiService.baseUrl}/notifications'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    throw Exception('Failed to load notifications');
  }

  static Future<bool> markAsRead(String id) async {
    final token = await SessionService.getToken();

    final response = await http.patch(
      Uri.parse('${ApiService.baseUrl}/notifications/$id/read'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    return response.statusCode == 200;
  }

  static Future<bool> markAllAsRead() async {
    final token = await SessionService.getToken();

    final response = await http.patch(
      Uri.parse('${ApiService.baseUrl}/notifications/read-all'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    return response.statusCode == 200;
  }

  static Future<bool> deleteNotification(String id) async {
    final token = await SessionService.getToken();

    final response = await http.delete(
      Uri.parse('${ApiService.baseUrl}/notifications/$id'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    return response.statusCode == 200;
  }

  static Future<bool> deleteAllNotifications() async {
    final token = await SessionService.getToken();

    final response = await http.delete(
      Uri.parse('${ApiService.baseUrl}/notifications'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    return response.statusCode == 200;
  }
}