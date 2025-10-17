import '../entities/category.dart';
import '../entities/feed.dart';

abstract class FeedRepository {
  Future<List<Category>> fetchCategories();
  Future<List<Feed>> fetchHomeFeeds({String? token, List<int>? categoryIds});
  Future<PagedFeeds> fetchMyFeeds({required String token, int page = 1});
  Future<bool> uploadFeed({
    required String token,
    required String desc,
    required List<int> categoryIds,
    required String videoPath,
    required String imagePath,
    void Function(int sent, int total)? onProgress,
  });
}
