import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:video_player/video_player.dart';

import '../../domain/usecases/upload_feed.dart';

class UploadProvider extends ChangeNotifier {
  UploadProvider(this._upload, {required this.token});
  final UploadFeedUseCase _upload;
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
    final ext = p.extension(file.path).toLowerCase();
    if (ext != '.mp4') {
      error = 'Only MP4 videos are allowed';
      notifyListeners();
      return;
    }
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

      final ok = await _upload(UploadFeedParams(
        token: token,
        desc: desc,
        categoryIds: selectedCategories,
        videoPath: videoFile!.path,
        imagePath: imageFile!.path,
        onProgress: (sent, total) {
          if (total > 0) {
            progress = (sent / total).clamp(0.0, 1.0);
            notifyListeners();
          }
        },
      ));

      if (ok) {
        progress = 1.0;
        successMessage = 'Upload completed';
      } else {
        error = 'Upload failed';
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
