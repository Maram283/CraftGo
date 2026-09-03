import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_filex/open_filex.dart';

Future<void> downloadPdf({
  required String url,
  required String fileName,
  required String token,
  required void Function(String message, bool isError) onStatus,
}) async {
  final dir = await getTemporaryDirectory();
  final filePath = '${dir.path}/$fileName';

  final dio = Dio();
  final headers = <String, dynamic>{
    'Accept': 'application/pdf',
  };
  if (token.isNotEmpty) {
    headers['Authorization'] = 'Bearer $token';
  }

  final response = await dio.download(
    url,
    filePath,
    options: Options(
      headers: headers,
      responseType: ResponseType.bytes,
    ),
  );

  if (response.statusCode == 200) {
    onStatus('Report downloaded successfully!', false);
    final result = await OpenFilex.open(filePath);
    if (result.type != ResultType.done) {
      onStatus('Saved to: $filePath', false);
    }
  } else {
    final err = 'Server error: ${response.statusCode}';
    onStatus(err, true);
    throw Exception(err);
  }
}
