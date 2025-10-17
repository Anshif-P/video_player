import '../../../../common/usecase/usecase.dart';
import '../entities/feed.dart';
import '../repository/feed_repository.dart';

class GetHomeFeedsParams {
  final String? token;
  const GetHomeFeedsParams({this.token});
}

class GetHomeFeedsUseCase implements UseCase<Future<List<Feed>>, GetHomeFeedsParams> {
  final FeedRepository repository;
  const GetHomeFeedsUseCase(this.repository);

  @override
  Future<List<Feed>> call(GetHomeFeedsParams params) {
    return repository.fetchHomeFeeds(token: params.token);
  }
}

