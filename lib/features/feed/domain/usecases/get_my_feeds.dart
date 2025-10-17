import '../../../../common/usecase/usecase.dart';
import '../entities/feed.dart';
import '../repository/feed_repository.dart';

class GetMyFeedsParams {
  final String token;
  final int page;
  const GetMyFeedsParams({required this.token, this.page = 1});
}

class GetMyFeedsUseCase implements UseCase<Future<PagedFeeds>, GetMyFeedsParams> {
  final FeedRepository repository;
  const GetMyFeedsUseCase(this.repository);

  @override
  Future<PagedFeeds> call(GetMyFeedsParams params) {
    return repository.fetchMyFeeds(token: params.token, page: params.page);
  }
}

