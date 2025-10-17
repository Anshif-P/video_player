import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'api_endpoints.dart';
import 'progress_multipart_request.dart';

class ApiClient {
  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Uri _uri(String path, [Map<String, dynamic>? query]) {
    return Uri.parse(ApiEndpoints.baseUrl + path).replace(
      queryParameters: query?.map((k, v) => MapEntry(k, v.toString())),
    );
  }

  Future<Map<String, dynamic>> postForm(
    String path, {
    Map<String, String>? fields,
    Map<String, String>? headers,
  }) async {
    final uri = _uri(path);
    final response = await _client.post(
      uri,
      headers: {
        HttpHeaders.acceptHeader: 'application/json',
        ...?headers,
      },
      body: fields,
    );
    _throwOnError(response);
    return _decode(response);
  }

  Future<Map<String, dynamic>> postMultipartForm(
    String path, {
    Map<String, String>? fields,
    Map<String, String>? headers,
  }) async {
    final uri = _uri(path);
    final req = http.MultipartRequest('POST', uri);
    if (headers != null) req.headers.addAll(headers);
    if (fields != null) req.fields.addAll(fields);
    final streamed = await _client.send(req);
    final response = await http.Response.fromStream(streamed);
    _throwOnError(response);
    return _decode(response);
  }

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? query,
    Map<String, String>? headers,
  }) async {
    final uri = _uri(path, query);
    final response = await _client.get(
      uri,
      headers: {
        HttpHeaders.acceptHeader: 'application/json',
        ...?headers,
      },
    );
    _throwOnError(response);
    return _decode(response);
  }

  Future<http.StreamedResponse> multipart(
    String path, {
      required String method,
      Map<String, String>? fields,
      Map<String, String>? headers,
      List<http.MultipartFile>? files,
  }) async {
    final uri = _uri(path);
    final req = http.MultipartRequest(method, uri);
    if (headers != null) req.headers.addAll(headers);
    if (fields != null) req.fields.addAll(fields);
    if (files != null) req.files.addAll(files);
    return _client.send(req);
  }

  Future<http.StreamedResponse> multipartWithProgress(
    String path, {
    required String method,
    Map<String, String>? fields,
    Map<String, String>? headers,
    List<http.MultipartFile>? files,
    required UploadProgress onProgress,
  }) async {
    final uri = _uri(path);
    final req = ProgressMultipartRequest(method, uri, onProgress: onProgress);
    if (headers != null) req.headers.addAll(headers);
    if (fields != null) req.fields.addAll(fields);
    if (files != null) req.files.addAll(files);
    return _client.send(req);
  }

  Map<String, dynamic> _decode(http.Response response) {
    if (response.body.isEmpty) return <String, dynamic>{};
    final jsonBody = json.decode(response.body);
    if (jsonBody is Map<String, dynamic>) return jsonBody;
    return {'data': jsonBody};
  }

  void _throwOnError(http.Response r) {
    final ok = r.statusCode >= 200 && r.statusCode < 300;
    if (!ok) {
      throw HttpException('HTTP ${r.statusCode}: ${r.body}');
    }
  }
}
