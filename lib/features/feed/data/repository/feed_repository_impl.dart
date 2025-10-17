import '../../domain/entities/feed.dart' as domain;
import '../../domain/repository/feed_repository.dart' as domain_repo;
import '../datasources/feed_remote_data_source.dart';
import '../models/category_model.dart';
import '../models/feed_model.dart';

class FeedRepositoryImpl implements domain_repo.FeedRepository {
  FeedRepositoryImpl(this._remote);
  final FeedRemoteDataSource _remote;

  @override
  Future<List<CategoryModel>> fetchCategories() async {
    return _remote.fetchCategories();
  }

  @override
  Future<List<FeedModel>> fetchHomeFeeds({String? token, List<int>? categoryIds}) async {
    return _remote.fetchHomeFeeds(token: token, categoryIds: categoryIds);
  }

  @override
  Future<domain.PagedFeeds> fetchMyFeeds({required String token, int page = 1}) async {
    return _remote.fetchMyFeeds(token: token, page: page);
  }

  @override
  Future<bool> uploadFeed({
    required String token,
    required String desc,
    required List<int> categoryIds,
    required String videoPath,
    required String imagePath,
    void Function(int sent, int total)? onProgress,
  }) async {
    return _remote.uploadFeed(
      token: token,
      desc: desc,
      categoryIds: categoryIds,
      videoPath: videoPath,
      imagePath: imagePath,
      onProgress: onProgress,
    );
  }
}
