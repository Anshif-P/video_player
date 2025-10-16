import 'user.dart';

class FeedModel {
  final int id;
  final String description;
  final String thumbnailUrl;
  final String videoUrl;
  final UserModel? user;

  FeedModel({
    required this.id,
    required this.description,
    required this.thumbnailUrl,
    required this.videoUrl,
    required this.user,
  });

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

