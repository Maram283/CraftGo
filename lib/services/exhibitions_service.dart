import 'package:flutter/foundation.dart';
// import 'dart:convert';
// import 'package:http/http.dart' as http;
// import 'api_service.dart';

// class ExhibitionsService {
//   static Future<List<dynamic>> getAllExhibitions() async {
//     try {
//       final response = await http.get(
//         Uri.parse('${ApiService.baseUrl}/exhibitions'),
//         headers: {'Content-Type': 'application/json'},
//       );

//       if (response.statusCode == 200) {
//         return jsonDecode(response.body);
//       }
//       return [];
//     } catch (e) {
//       debugPrint('Fetch exhibitions error: $e');
//       return [];
//     }
//   }

//   static Future<Map<String, dynamic>?> registerForExhibition(String exhibitionId, String craftsmanId) async {
//     try {
//       final response = await http.post(
//         Uri.parse('${ApiService.baseUrl}/exhibitions/$exhibitionId/register'),
//         headers: {'Content-Type': 'application/json'},
//         body: jsonEncode({'craftsmanId': craftsmanId}),
//       );

//       if (response.statusCode == 201) {
//         return jsonDecode(response.body);
//       }
//       return null;
//     } catch (e) {
//       debugPrint('Registration error: $e');
//       return null;
//     }
//   }
// }
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_service.dart';

class ExhibitionsService {
  static Future<List<dynamic>> getAllExhibitions() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiService.baseUrl}/exhibitions'),
        headers: {'Content-Type': 'application/json'},
      );
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return [];
    } catch (e) {
      debugPrint('Fetch exhibitions error: $e');
      return [];
    }
  }

  // MODIFIED: added additional registration fields
  static Future<Map<String, dynamic>?> registerForExhibition({
    required String exhibitionId,
    required String craftsmanId,
    required String craftCategory,
    required String boothId,
    required double boothPrice,
    required bool hasPaid,
    required String paymentReference,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiService.baseUrl}/exhibitions/$exhibitionId/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'craftsmanId': craftsmanId,
          'craftCategory': craftCategory,
          'boothId': boothId,
          'boothPrice': boothPrice,
          'hasPaid': hasPaid,
          'paymentReference': paymentReference,
        }),
      );
      if (response.statusCode == 201) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      debugPrint('Registration error: $e');
      return null;
    }
  }

  // NEW: Get craftsman registrations (mock for now)
  static Future<List<Map<String, dynamic>>> getCraftsmanRegistrations(
      String craftsmanId) async {
    // In real app, call API. For now, return mock data.
    await Future.delayed(const Duration(milliseconds: 500));
    // Use the mock data from earlier
    return [
      {
        "id": "reg-1",
        "status": "confirmed",
        "boothId": "A1",
        "boothPrice": 25.0,
        "hasPaid": true,
        "paymentReference": "TXN-98471203",
        "reportedAbsence": false,
        "Exhibition": {
          "id": "e1",
          "name": "����� ����� ������� ������",
          "nameEn": "Amman Handmade Week",
          "location": "�����",
          "locationEn": "Amman",
          "startDate": "2026-07-01",
          "endDate": "2026-07-15",
          "gradient": ["#1976D2", "#009688"],
          "maxCapacity": 30,
          "artisans": 15,
        }
      },
      {
        "id": "reg-2",
        "status": "standby",
        "boothId": null,
        "boothPrice": null,
        "hasPaid": false,
        "paymentReference": null,
        "reportedAbsence": false,
        "standbyRank": 3,
        "Exhibition": {
          "id": "e2",
          "name": "���� ����� ������",
          "nameEn": "Summer Craft Fair",
          "location": "�������",
          "locationEn": "Zarqa",
          "startDate": "2026-08-10",
          "endDate": "2026-08-20",
          "gradient": ["#E64A19", "#D32F2F"],
          "maxCapacity": 20,
          "artisans": 8,
        }
      },
      {
        "id": "reg-3",
        "status": "pending",
        "boothId": null,
        "boothPrice": null,
        "hasPaid": false,
        "paymentReference": null,
        "reportedAbsence": false,
        "Exhibition": {
          "id": "e3",
          "name": "���� ������ �������",
          "nameEn": "Folk Arts Fair",
          "location": "�������",
          "locationEn": "Zarqa",
          "startDate": "2026-08-10",
          "endDate": "2026-08-20",
          "gradient": ["#7B1FA2", "#3F51B5"],
          "maxCapacity": 15,
          "artisans": 4,
        }
      },
    ];
  }

  // NEW: Report absence (mock)
  static Future<bool> reportAbsence({
    required String exhibitionId,
    required String registrationId,
    required String reason,
    required String apologyText,
  }) async {
    // In real app, call API. For now, simulate success.
    await Future.delayed(const Duration(seconds: 1));
    return true;
  }
}
