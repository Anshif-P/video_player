import 'dart:io';
import 'dart:convert';

class UploadFeedRequest {
  final File video;
  final File image;
  final String description;
  final List<int> categoryIds;

  const UploadFeedRequest({
    required this.video,
    required this.image,
    required this.description,
    required this.categoryIds,
  });

  Map<String, String> toJson() => {
        'desc': description,
        'description': description,
        'category': jsonEncode(categoryIds),
      };
}
