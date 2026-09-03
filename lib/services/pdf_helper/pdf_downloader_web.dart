// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

Future<void> downloadPdf({
  required String url,
  required String fileName,
  required String token,
  required void Function(String message, bool isError) onStatus,
}) async {
  final request = html.HttpRequest();
  request.open('GET', url, async: true);
  if (token.isNotEmpty) {
    request.setRequestHeader('Authorization', 'Bearer $token');
  }
  request.setRequestHeader('Accept', 'application/pdf');
  request.responseType = 'blob';

  bool done = false;
  String? error;

  request.onLoad.listen((_) {
    if (request.status == 200) {
      final blob = request.response as html.Blob;
      final blobUrl = html.Url.createObjectUrlFromBlob(blob);
      html.AnchorElement(href: blobUrl)
        ..setAttribute('download', fileName)
        ..click();
      html.Url.revokeObjectUrl(blobUrl);
      onStatus('AI Report download started! Check your downloads.', false);
    } else {
      error = 'Server error: ${request.status}';
      onStatus(error!, true);
    }
    done = true;
  });

  request.onError.listen((_) {
    error = 'Network connection error';
    onStatus(error!, true);
    done = true;
  });

  request.send();

  while (!done) {
    await Future.delayed(const Duration(milliseconds: 100));
  }

  if (error != null) throw Exception(error);
}
