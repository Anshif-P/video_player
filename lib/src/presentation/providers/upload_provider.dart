import 'dart:async';
import 'dart:io';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:video_player/video_player.dart';
import 'package:http/http.dart' as http;

import '../../data/repositories/feed_repository.dart';

class UploadProvider extends ChangeNotifier {
  UploadProvider(this._repo, {required this.token});
  final FeedRepository _repo;
  final String token;

  File? imageFile;
  File? videoFile;
  Duration? videoDuration;
  String desc = '';
  List<int> selectedCategories = [];

  double progress = 0.0; // 0..1
  bool uploading = false;
  String? error;
  String? successMessage;

  void setDesc(String value) {
    desc = value;
    notifyListeners();
  }

  void toggleCategory(int id) {
    if (selectedCategories.contains(id)) {
      selectedCategories.remove(id);
    } else {
      selectedCategories.add(id);
    }
    notifyListeners();
  }

  Future<void> setVideo(File file) async {
    // Validate extension
    final ext = p.extension(file.path).toLowerCase();
    if (ext != '.mp4') {
      error = 'Only MP4 videos are allowed';
      notifyListeners();
      return;
    }
    // Validate duration
    final controller = VideoPlayerController.file(file);
    await controller.initialize();
    final dur = controller.value.duration;
    await controller.dispose();
    if (dur.inSeconds > 300) {
      error = 'Video must be 5 minutes or less';
      notifyListeners();
      return;
    }
    videoFile = file;
    videoDuration = dur;
    error = null;
    notifyListeners();
  }

  void setImage(File file) {
    imageFile = file;
    notifyListeners();
  }

  bool get isValid =>
      imageFile != null &&
      videoFile != null &&
      desc.trim().isNotEmpty &&
      selectedCategories.isNotEmpty &&
      videoDuration != null &&
      (videoDuration!.inSeconds <= 300);

  Future<bool> upload() async {
    if (!isValid) {
      error = 'Please complete all fields correctly';
      notifyListeners();
      return false;
    }
    try {
      uploading = true;
      progress = 0.0;
      successMessage = null;
      error = null;
      notifyListeners();

      final resp = await _repo.uploadFeed(
        token: token,
        video: videoFile!,
        image: imageFile!,
        desc: desc,
        categoryIds: selectedCategories,
        onProgress: (sent, total) {
          if (total > 0) {
            progress = (sent / total).clamp(0.0, 1.0);
            notifyListeners();
          }
        },
      );
      // Convert the streamed response to a normal Response so we can read body
      final response = await http.Response.fromStream(resp);
      final ok = response.statusCode >= 200 && response.statusCode < 300;
      if (ok) {
        progress = 1.0;
        successMessage = 'Upload completed';
        // Debug info: show returned video/image if available
        try {
          final body = response.body.isNotEmpty ? json.decode(response.body) : null;
          if (body is Map<String, dynamic>) {
            final data = body['data'] is Map<String, dynamic> ? body['data'] as Map<String, dynamic> : body;
            final v = data['video'] ?? (data['result'] is Map ? (data['result'] as Map)['video'] : null);
            final img = data['image'] ?? (data['result'] is Map ? (data['result'] as Map)['image'] : null);
            if (v != null || img != null) {
              debugPrint('Upload response media -> video: $v, image: $img');
            }
          } else {
            debugPrint('Upload response (non-JSON): ${response.body}');
          }
        } catch (_) {
          // Ignore JSON parse errors; body might not be JSON
        }
      } else {
        error = 'Upload failed: HTTP ${response.statusCode}';
      }
      uploading = false;
      notifyListeners();
      return ok;
    } catch (e) {
      error = e.toString();
      uploading = false;
      notifyListeners();
      return false;
    }
  }
}
