import '../../../../common/usecase/usecase.dart';
import '../repository/feed_repository.dart';

class UploadFeedParams {
  final String token;
  final String desc;
  final List<int> categoryIds;
  final String videoPath;
  final String imagePath;
  final void Function(int sent, int total)? onProgress;

  const UploadFeedParams({
    required this.token,
    required this.desc,
    required this.categoryIds,
    required this.videoPath,
    required this.imagePath,
    this.onProgress,
  });
}

class UploadFeedUseCase implements UseCase<Future<bool>, UploadFeedParams> {
  final FeedRepository repository;
  const UploadFeedUseCase(this.repository);

  @override
  Future<bool> call(UploadFeedParams params) {
    return repository.uploadFeed(
      token: params.token,
      desc: params.desc,
      categoryIds: params.categoryIds,
      videoPath: params.videoPath,
      imagePath: params.imagePath,
      onProgress: params.onProgress,
    );
  }
}

