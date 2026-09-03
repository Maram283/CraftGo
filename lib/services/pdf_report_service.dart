import 'package:flutter/material.dart';
import 'api_service.dart';
import 'session_service.dart';
import 'pdf_helper/pdf_downloader.dart';

class PdfReportService {
  static Future<void> downloadProductReport({
    required BuildContext context,
    required String productId,
    required String productName,
  }) async {
    await _downloadAndOpen(
      context: context,
      url: '${ApiService.baseUrl}/reports/product/$productId',
      fileName: 'product-report-$productId.pdf',
      label: productName,
    );
  }

  static Future<void> downloadArtisanReport({
    required BuildContext context,
    required String artisanId,
    required String artisanName,
  }) async {
    await _downloadAndOpen(
      context: context,
      url: '${ApiService.baseUrl}/reports/artisan/$artisanId',
      fileName: 'artisan-report-$artisanId.pdf',
      label: artisanName,
    );
  }

  static Future<void> _downloadAndOpen({
    required BuildContext context,
    required String url,
    required String fileName,
    required String label,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text('Generating AI Report for $label...')),
          ],
        ),
        duration: const Duration(seconds: 30),
        backgroundColor: const Color(0xFF1a1a2e),
      ),
    );

    try {
      final token = await SessionService.getToken() ?? '';

      await PdfDownloader.downloadAndOpen(
        url: url,
        fileName: fileName,
        token: token,
        onStatus: (message, isError) {
          messenger.hideCurrentSnackBar();
          messenger.showSnackBar(
            SnackBar(
              content: Text(message),
              backgroundColor: isError ? Colors.red : Colors.green,
              duration: const Duration(seconds: 4),
            ),
          );
        },
      );
    } catch (e) {
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          content: Text('Failed to generate report: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }
}
