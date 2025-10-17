import 'user.dart';

class Feed {
  final int id;
  final String description;
  final String thumbnailUrl;
  final String videoUrl;
  final User? user;
  const Feed({
    required this.id,
    required this.description,
    required this.thumbnailUrl,
    required this.videoUrl,
    this.user,
  });
}

class PagedFeeds {
  final List<Feed> items;
  final bool hasMore;
  final int? nextPage;
  const PagedFeeds({required this.items, required this.hasMore, this.nextPage});
}

