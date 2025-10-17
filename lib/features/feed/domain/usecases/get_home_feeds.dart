import '../../../../common/usecase/usecase.dart';
import '../entities/feed.dart';
import '../repository/feed_repository.dart';

class GetHomeFeedsParams {
  final String? token;
  final List<int>? categoryIds;
  const GetHomeFeedsParams({this.token, this.categoryIds});
}

class GetHomeFeedsUseCase implements UseCase<Future<List<Feed>>, GetHomeFeedsParams> {
  final FeedRepository repository;
  const GetHomeFeedsUseCase(this.repository);

  @override
  Future<List<Feed>> call(GetHomeFeedsParams params) {
    return repository.fetchHomeFeeds(
      token: params.token,
      categoryIds: params.categoryIds,
    );
  }
}
