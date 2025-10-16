import 'package:http/http.dart' as http;

typedef UploadProgress = void Function(int bytes, int totalBytes);

class ProgressMultipartRequest extends http.MultipartRequest {
  ProgressMultipartRequest(String method, Uri uri, {required this.onProgress})
      : super(method, uri);

  final UploadProgress onProgress;

  @override
  http.ByteStream finalize() {
    final byteStream = super.finalize();
    final total = contentLength;
    var bytesSent = 0;
    final stream = byteStream.map((chunk) {
      bytesSent += chunk.length;
      onProgress(bytesSent, total);
      return chunk;
    });
    return http.ByteStream(stream);
  }
}

