Future<void> downloadPdf({
  required String url,
  required String fileName,
  required String token,
  required void Function(String message, bool isError) onStatus,
}) async {
  throw UnsupportedError('Platform not supported');
}
