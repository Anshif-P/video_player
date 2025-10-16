import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../core/network/api_client.dart';
import '../../core/network/api_endpoints.dart';
import '../models/category.dart';
import '../models/feed.dart';

class FeedRepository {
  FeedRepository(this._client);
  final ApiClient _client;

  Future<List<CategoryModel>> fetchCategories() async {
    final json = await _client.get(ApiEndpoints.categoryList);
    final list = (json['data'] ?? json['categories'] ?? json) as dynamic;
    if (list is List) {
      return list.map((e) => CategoryModel.fromJson(Map<String, dynamic>.from(e))).toList();
    }
    return [];
  }

  Future<List<FeedModel>> fetchHomeFeeds({String? token}) async {
    final headers = token != null && token.isNotEmpty
        ? {HttpHeaders.authorizationHeader: 'Bearer $token'}
        : null;
    final json = await _client.get(ApiEndpoints.home, headers: headers);

    List<dynamic>? list;
    if (json is Map<String, dynamic>) {
      list = _pickList(json, const ['results', 'feeds', 'feed', 'videos', 'items', 'list']);
      if (list == null) {
        final data = json['data'];
        if (data is Map<String, dynamic>) {
          list = _pickList(data, const ['results', 'feeds', 'feed', 'videos', 'items', 'list']);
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

  Future<PagedFeeds> fetchMyFeeds({required String token, int page = 1}) async {
    final json = await _client.get(
      ApiEndpoints.myFeed,
      query: {'page': page},
      headers: {HttpHeaders.authorizationHeader: 'Bearer $token'},
    );

    List<dynamic>? list;
    if (json is Map<String, dynamic>) {
      // Primary: typical paginated shape
      list = json['results'] as List<dynamic>?;
      // Fallbacks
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
      } catch (_) {
        // ignore parse errors
      }
    } else if (nextVal is bool) {
      hasMore = nextVal;
    }

    return PagedFeeds(items: items, hasMore: hasMore, nextPage: nextPage);
  }

  Future<http.StreamedResponse> uploadFeed({
    required String token,
    required File video,
    required File image,
    required String desc,
    required List<int> categoryIds,
    void Function(int sent, int total)? onProgress,
  }) async {
    final files = <http.MultipartFile>[];
    files.add(await http.MultipartFile.fromPath('video', video.path));
    files.add(await http.MultipartFile.fromPath('image', image.path));

    final fields = <String, String>{
      // Some backends expect `description`; others accept `desc`.
      // Send both to maximize compatibility.
      'desc': desc,
      'description': desc,
      // Send categories as JSON string
      'category': jsonEncode(categoryIds),
    };

    if (onProgress != null) {
      return _client.multipartWithProgress(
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
      return _client.multipart(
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
  }
}

class PagedFeeds {
  PagedFeeds({required this.items, required this.hasMore, this.nextPage});
  final List<FeedModel> items;
  final bool hasMore;
  final int? nextPage;
}

List<dynamic>? _pickList(Map<String, dynamic> map, List<String> keys) {
  for (final k in keys) {
    final v = map[k];
    if (v is List) return v;
  }
  return null;
}
