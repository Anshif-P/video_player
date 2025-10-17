import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../../../common/network/api_client.dart';
import '../../../../common/network/api_endpoints.dart';
import '../../domain/entities/feed.dart' as domain;
import '../models/category_model.dart';
import '../models/feed_model.dart';
import '../models/upload_feed_request.dart';

class FeedRemoteDataSource {
  FeedRemoteDataSource(this._client);

  final ApiClient _client;

  Future<List<CategoryModel>> fetchCategories() async {
    final json = await _client.get(ApiEndpoints.categoryList);
    final list = (json['data'] ?? json['categories'] ?? json) as dynamic;
    if (list is List) {
      return list
          .map((e) => CategoryModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }
    return [];
  }

  Future<List<FeedModel>> fetchHomeFeeds({String? token, List<int>? categoryIds}) async {
    final headers = token != null && token.isNotEmpty
        ? {HttpHeaders.authorizationHeader: 'Bearer $token'}
        : null;
    final query = <String, dynamic>{};
    if (categoryIds != null && categoryIds.isNotEmpty) {
      // Support multiple possible API formats for category-based filtering.
      query['category'] = jsonEncode(categoryIds);
      query['category_id'] = categoryIds.join(',');
      query['category_ids'] = categoryIds.join(',');
    }
    final json = await _client.get(
      ApiEndpoints.home,
      headers: headers,
      query: query.isEmpty ? null : query,
    );

    List<dynamic>? list;
    if (json is Map<String, dynamic>) {
      list = _pickList(json, const [
        'results',
        'feeds',
        'feed',
        'videos',
        'items',
        'list',
      ]);
      if (list == null) {
        final data = json['data'];
        if (data is Map<String, dynamic>) {
          list = _pickList(data, const [
            'results',
            'feeds',
            'feed',
            'videos',
            'items',
            'list',
          ]);
        }
      }
    }

    if (list != null) {
      final result = <FeedModel>[];
      for (final e in list) {
        if (e is Map<String, dynamic>) {
          result.add(FeedModel.fromJson(e));
        } else if (e is Map) {
          result.add(FeedModel.fromJson(Map<String, dynamic>.from(e)));
        }
      }
      return result;
    }
    return [];
  }

  Future<domain.PagedFeeds> fetchMyFeeds({required String token, int page = 1}) async {
    final json = await _client.get(
      ApiEndpoints.myFeed,
      query: {'page': page},
      headers: {HttpHeaders.authorizationHeader: 'Bearer $token'},
    );

    List<dynamic>? list;
    if (json is Map<String, dynamic>) {
      list = json['results'] as List<dynamic>?;
      list ??= json['feeds'] as List<dynamic>?;
      list ??= (json['data'] is Map<String, dynamic>)
          ? (json['data'] as Map<String, dynamic>)['results'] as List<dynamic>?
          : null;
      list ??= json['data'] as List<dynamic>?;
    }

    final items = <FeedModel>[];
    if (list != null) {
      for (final e in list) {
        if (e is Map<String, dynamic>) {
          items.add(FeedModel.fromJson(e));
        } else if (e is Map) {
          items.add(FeedModel.fromJson(Map<String, dynamic>.from(e)));
        }
      }
    }

    bool hasMore = false;
    int? nextPage;
    final nextVal = json['next'];
    if (nextVal is String && nextVal.isNotEmpty) {
      hasMore = true;
      try {
        final uri = Uri.parse(nextVal);
        final pageStr = uri.queryParameters['page'];
        if (pageStr != null) nextPage = int.tryParse(pageStr);
      } catch (_) {}
    } else if (nextVal is bool) {
      hasMore = nextVal;
    }

    return domain.PagedFeeds(items: items, hasMore: hasMore, nextPage: nextPage);
  }

  Future<bool> uploadFeed({
    required String token,
    required String desc,
    required List<int> categoryIds,
    required String videoPath,
    required String imagePath,
    void Function(int sent, int total)? onProgress,
  }) async {
    final request = UploadFeedRequest(
      video: File(videoPath),
      image: File(imagePath),
      description: desc,
      categoryIds: categoryIds,
    );
    final files = <http.MultipartFile>[];
    files.add(await http.MultipartFile.fromPath('video', request.video.path));
    files.add(await http.MultipartFile.fromPath('image', request.image.path));
    final fields = request.toJson();

    http.StreamedResponse resp;
    if (onProgress != null) {
      resp = await _client.multipartWithProgress(
        ApiEndpoints.myFeed,
        method: 'POST',
        headers: {
          HttpHeaders.authorizationHeader: 'Bearer $token',
          HttpHeaders.acceptHeader: 'application/json',
        },
        fields: fields,
        files: files,
        onProgress: (b, t) => onProgress(b, t),
      );
    } else {
      resp = await _client.multipart(
        ApiEndpoints.myFeed,
        method: 'POST',
        headers: {
          HttpHeaders.authorizationHeader: 'Bearer $token',
          HttpHeaders.acceptHeader: 'application/json',
        },
        fields: fields,
        files: files,
      );
    }

    final response = await http.Response.fromStream(resp);
    return response.statusCode >= 200 && response.statusCode < 300;
  }
}

List<dynamic>? _pickList(Map<String, dynamic> map, List<String> keys) {
  for (final k in keys) {
    final v = map[k];
    if (v is List) return v;
  }
  return null;
}
