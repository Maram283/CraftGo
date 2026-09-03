import 'pdf_downloader_stub.dart'
    if (dart.library.html) 'pdf_downloader_web.dart'
    if (dart.library.io) 'pdf_downloader_io.dart';

abstract class PdfDownloader {
  static Future<void> downloadAndOpen({
    required String url,
    required String fileName,
    required String token,
    required void Function(String message, bool isError) onStatus,
  }) async {
    return downloadPdf(
      url: url,
      fileName: fileName,
      token: token,
      onStatus: onStatus,
    );
  }
}
