import 'dart:convert';
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:url_launcher/url_launcher.dart';

import 'api_service.dart';

class CraftGoPaymentResult {
  final double total;
  final double adminCommission;
  final double artisanAmount;

  const CraftGoPaymentResult({
    required this.total,
    required this.adminCommission,
    required this.artisanAmount,
  });
}

class PaymentService {
  static Future<CraftGoPaymentResult> payHireOrder({
    required String hireRequestId,
    required bool darkMode,
  }) async {
    if (kIsWeb) {
      return _payHireOrderOnWeb(hireRequestId);
    }

    final intentResponse = await ApiService.post(
      '/payments/hire/$hireRequestId/intent',
    );
    final intentBody = _decode(intentResponse.body);
    if (intentResponse.statusCode != 201) {
      throw Exception(intentBody['error'] ?? 'Could not start payment');
    }

    final publishableKey = intentBody['publishableKey']?.toString() ?? '';
    final clientSecret =
        intentBody['paymentIntentClientSecret']?.toString() ?? '';
    if (publishableKey.isEmpty || clientSecret.isEmpty) {
      throw Exception('Stripe payment configuration is incomplete');
    }

    Stripe.publishableKey = publishableKey;
    await Stripe.instance.applySettings();
    await Stripe.instance.initPaymentSheet(
      paymentSheetParameters: SetupPaymentSheetParameters(
        paymentIntentClientSecret: clientSecret,
        merchantDisplayName: 'CraftGo',
        style: darkMode ? ThemeMode.dark : ThemeMode.light,
        appearance: const PaymentSheetAppearance(
          colors: PaymentSheetAppearanceColors(primary: Color(0xFFD4A017)),
          shapes: PaymentSheetShape(borderRadius: 16),
        ),
      ),
    );
    await Stripe.instance.presentPaymentSheet();

    final confirmResponse = await ApiService.post(
      '/payments/hire/$hireRequestId/confirm',
    );
    final confirmBody = _decode(confirmResponse.body);
    if (confirmResponse.statusCode != 200) {
      throw Exception(confirmBody['error'] ?? 'Could not confirm payment');
    }

    final transaction = Map<String, dynamic>.from(
      confirmBody['transaction'] as Map? ?? const {},
    );
    return CraftGoPaymentResult(
      total: _number(transaction['grossAmount']),
      adminCommission: _number(transaction['adminCommission']),
      artisanAmount: _number(transaction['artisanAmount']),
    );
  }

  static Future<CraftGoPaymentResult> _payHireOrderOnWeb(
      String hireRequestId) async {
    final response = await ApiService.post(
      '/payments/hire/$hireRequestId/checkout',
    );
    final body = _decode(response.body);
    if (response.statusCode != 201) {
      throw Exception(body['error'] ?? 'Could not start Stripe Checkout');
    }

    final checkoutUrl = body['checkoutUrl']?.toString() ?? '';
    if (checkoutUrl.isEmpty) throw Exception('Stripe Checkout URL is missing');
    final opened = await launchUrl(
      Uri.parse(checkoutUrl),
      mode: LaunchMode.platformDefault,
      webOnlyWindowName: '_blank',
    );
    if (!opened) throw Exception('Could not open Stripe Checkout');

    // The Checkout success page verifies Stripe on the backend. Keep watching
    // the shared ledger so the original CraftGo tab updates automatically.
    for (var attempt = 0; attempt < 120; attempt++) {
      await Future.delayed(const Duration(seconds: 2));
      final statusResponse = await ApiService.get(
        '/payments/hire/$hireRequestId',
      );
      if (statusResponse.statusCode != 200) continue;
      final transaction = _decode(statusResponse.body);
      if (transaction['paymentStatus'] == 'succeeded') {
        return CraftGoPaymentResult(
          total: _number(transaction['grossAmount']),
          adminCommission: _number(transaction['adminCommission']),
          artisanAmount: _number(transaction['artisanAmount']),
        );
      }
      if (transaction['paymentStatus'] == 'failed') {
        throw Exception(transaction['failureMessage'] ?? 'Payment failed');
      }
    }
    throw Exception('Payment confirmation timed out. Refresh the order to check its status.');
  }

  static Map<String, dynamic> _decode(String body) {
    try {
      return Map<String, dynamic>.from(jsonDecode(body) as Map);
    } catch (_) {
      return {};
    }
  }

  static double _number(dynamic value) =>
      double.tryParse(value?.toString() ?? '') ?? 0;
}
