import 'dart:convert';
import 'api_service.dart';
import 'session_service.dart';

class AuthService {
  // Send OTP to email
  static Future<bool> sendOtp(String email) async {
    try {
      final response =
          await ApiService.post('/auth/send-otp', body: {'email': email});
      return response.statusCode == 200;
    } catch (e) {
      print('Error sending OTP: $e');
      return false;
    }
  }

  // Verify OTP
  static Future<bool> verifyOtp(String email, String otp) async {
    try {
      final response = await ApiService.post('/auth/verify-otp',
          body: {'email': email, 'otp': otp});
      return response.statusCode == 200;
    } catch (e) {
      print('Error verifying OTP: $e');
      return false;
    }
  }

  // Signup – now accepts List<String> roles
  static Future<Map<String, dynamic>?> signup({
    required String name,
    required String email,
    required String password,
    required List<String> roles, // changed from single role
    required String city,
    required String phone,
    required String category,
    required int experienceYears,
    required String bio,
    String? priceRange,
    List<String>? specializations,
    bool trustedHands = false,
  }) async {
    try {
      final response = await ApiService.post('/auth/signup', body: {
        'name': name,
        'email': email,
        'password': password,
        'roles': roles, // send array
        'city': city,
        'phone': phone,
        'category': category,
        'experienceYears': experienceYears,
        'bio': bio,
        'priceRange': priceRange,
        'specializations': specializations ?? [],
        'trustedHands': trustedHands,
      });

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        final user = data['user'];
        // user now has 'roles' array
        await SessionService.saveSession(
          userId: user['id']?.toString() ?? '',
          name: user['name'] ?? '',
          email: user['email'] ?? '',
          roles: List<String>.from(user['roles'] ?? []),
          token: data['token'] ?? '',
        );
        return user;
      }
      return null;
    } catch (e) {
      print('Error during signup: $e');
      return null;
    }
  }

// Login – now expects roles array in response
  static Future<Map<String, dynamic>?> login(
      String email, String password) async {
    try {
      final response = await ApiService.post('/auth/login', body: {
        'email': email,
        'password': password,
      });

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final user = data['user'];
        await SessionService.saveSession(
          userId: user['id']?.toString() ?? '',
          name: user['name'] ?? '',
          email: user['email'] ?? '',
          roles: List<String>.from(user['roles'] ?? []),
          token: data['token'] ?? '',
        );
        return user;
      }
      return null;
    } catch (e) {
      print('Login error: $e');
      return null;
    }
  }

  // Get current user profile
  static Future<Map<String, dynamic>?> getProfile() async {
    try {
      final response = await ApiService.get('/auth/me');
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('Error getting profile: $e');
      return null;
    }
  }

  static Future<void> logout() async {
    await SessionService.clearSession();
  }
}
