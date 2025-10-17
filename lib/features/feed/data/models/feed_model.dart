import '../../domain/entities/feed.dart' as domain;
import 'user_model.dart';

class FeedModel extends domain.Feed {
  FeedModel({
    required super.id,
    required super.description,
    required super.thumbnailUrl,
    required super.videoUrl,
    UserModel? user,
  }) : super(user: user);

  factory FeedModel.fromJson(Map<String, dynamic> json) {
    final userJson = json['user'];
    return FeedModel(
      id: (json['id'] ?? 0) as int,
      description: (json['desc'] ?? json['description'] ?? '').toString(),
      thumbnailUrl: (json['thumbnail'] ?? json['thumb'] ?? json['image'] ?? '').toString(),
      videoUrl: (json['video'] ?? json['video_url'] ?? '').toString(),
      user: userJson is Map<String, dynamic> ? UserModel.fromJson(userJson) : null,
    );
  }
}

