import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';
import 'package:provider/provider.dart';

import '../../../../common/network/api_client.dart';
import '../../../../common/storage/token_storage.dart';
import '../../data/repository/feed_repository_impl.dart';
import '../../data/datasources/feed_remote_data_source.dart';
import '../../../../common/style/app_colors.dart';
import '../provider/category_provider.dart';
import '../provider/upload_provider.dart';
import '../widgets/dashed_border_container.dart';
import '../../domain/usecases/get_categories.dart';
import '../../domain/usecases/upload_feed.dart';

class AddFeedScreen extends StatefulWidget {
  const AddFeedScreen({super.key});

  @override
  State<AddFeedScreen> createState() => _AddFeedScreenState();
}

class _AddFeedScreenState extends State<AddFeedScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descCtrl = TextEditingController();
  final _picker = ImagePicker();

  @override
  void dispose() {
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<String?>(
        future: TokenStorage().read(),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final token = snap.data ?? '';
          return MultiProvider(
            providers: [
              ChangeNotifierProvider(
                create: (_) => CategoryProvider(
                  GetCategoriesUseCase(FeedRepositoryImpl(FeedRemoteDataSource(ApiClient()))),
                )..fetch(),
              ),
              ChangeNotifierProvider(
                create: (_) => UploadProvider(
                  UploadFeedUseCase(FeedRepositoryImpl(FeedRemoteDataSource(ApiClient()))),
                  token: token,
                ),
              ),
            ],
            child: Builder(builder: (context) {
              final categories = context.watch<CategoryProvider>();
              final upload = context.watch<UploadProvider>();
              return SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            _circleButton(context, onTap: () => Navigator.pop(context), icon: Icons.chevron_left),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: Text('Add Feeds', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
                            ),
                            _outlinedSmallButton(
                              context,
                              label: 'Share Post',
                              onTap: upload.uploading
                                  ? null
                                  : () async {
                                      if (!_formKey.currentState!.validate()) return;
                                      final ok = await upload.upload();
                                      if (ok && context.mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(const SnackBar(content: Text('Upload success')));
                                      } else if (upload.error != null && context.mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(SnackBar(content: Text(upload.error!)));
                                      }
                                    },
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        DashedBorderContainer(
                          height: 220,
                          child: upload.videoFile == null
                              ? _DashedInner(
                                  icon: Icons.video_library_outlined,
                                  label: 'Select a video from Gallery',
                                  onTap: () async {
                                    final x = await _picker.pickVideo(
                                        source: ImageSource.gallery,
                                        maxDuration: const Duration(minutes: 5));
                                    if (x != null) await upload.setVideo(File(x.path));
                                    if (upload.error != null && context.mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(SnackBar(content: Text(upload.error!)));
                                    }
                                  },
                                )
                              : _LocalVideoPreview(file: upload.videoFile!),
                        ),
                        const SizedBox(height: 16),
                        DashedBorderContainer(
                          height: 140,
                          child: upload.imageFile == null
                              ? _DashedInner(
                                  icon: Icons.image_outlined,
                                  label: 'Add a Thumbnail',
                                  onTap: () async {
                                    final x = await _picker.pickImage(source: ImageSource.gallery);
                                    if (x != null) upload.setImage(File(x.path));
                                  },
                                )
                              : ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      Image.file(upload.imageFile!, fit: BoxFit.cover),
                                      Positioned(
                                        right: 8,
                                        top: 8,
                                        child: Material(
                                          color: Colors.black45,
                                          shape: const CircleBorder(),
                                          child: InkWell(
                                            customBorder: const CircleBorder(),
                                            onTap: () async {
                                              final x = await _picker.pickImage(source: ImageSource.gallery);
                                              if (x != null) upload.setImage(File(x.path));
                                            },
                                            child: const Padding(
                                              padding: EdgeInsets.all(6.0),
                                              child: Icon(Icons.edit, size: 18, color: Colors.white),
                                            ),
                                          ),
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                        ),
                        const SizedBox(height: 20),
                        const Text('Add Description', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _descCtrl,
                          maxLines: 4,
                          onChanged: upload.setDesc,
                          decoration: const InputDecoration(
                            hintText:
                                'Lorem ipsum dolor sit amet consectetur. Congue nec lectus eget fringilla urna viverra integer justo vitae...'
                          ),
                          validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                        ),
                        const SizedBox(height: 12),
                        const Divider(color: AppColors.border),
                        const SizedBox(height: 8),
                        Row(
                          children: const [
                            Expanded(
                                child: Text('Categories This Project',
                                    style: TextStyle(fontWeight: FontWeight.w600))),
                            Text('View All', style: TextStyle(color: AppColors.textSecondary)),
                            SizedBox(width: 6),
                            Icon(Icons.info_outline, size: 16, color: AppColors.textSecondary),
                          ],
                        ),
                        const SizedBox(height: 8),
                        if (categories.loading && categories.items.isEmpty) const LinearProgressIndicator(),
                        Wrap(
                          spacing: 8,
                          runSpacing: -6,
                          children: [
                            for (final c in categories.items)
                              FilterChip(
                                label: Text(c.name),
                                selected: upload.selectedCategories.contains(c.id),
                                onSelected: (_) => upload.toggleCategory(c.id),
                                backgroundColor: AppColors.chipBg,
                                side: const BorderSide(color: AppColors.border),
                                selectedColor: AppColors.accentRed.withOpacity(.15),
                                checkmarkColor: Colors.white,
                              ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        if (upload.uploading)
                          LinearProgressIndicator(value: upload.progress == 0 ? null : upload.progress),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              );
            }),
          );
        },
      ),
    );
  }
}

Widget _outlinedSmallButton(BuildContext context, {required String label, VoidCallback? onTap}) {
  return InkWell(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.accentRed.withOpacity(0.4)),
      ),
      child: Text(label, style: const TextStyle(color: Colors.white)),
    ),
  );
}

Widget _circleButton(BuildContext context, {required VoidCallback onTap, required IconData icon}) {
  return InkWell(
    onTap: onTap,
    child: Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: AppColors.border),
      ),
      child: Icon(icon, color: Colors.white),
    ),
  );
}

class _DashedInner extends StatelessWidget {
  const _DashedInner({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white70, size: 36),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

class _LocalVideoPreview extends StatefulWidget {
  const _LocalVideoPreview({required this.file});
  final File file;

  @override
  State<_LocalVideoPreview> createState() => _LocalVideoPreviewState();
}

class _LocalVideoPreviewState extends State<_LocalVideoPreview> {
  VideoPlayerController? _controller;
  bool _initialized = false;
  bool _playing = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void didUpdateWidget(covariant _LocalVideoPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.file.path != widget.file.path) {
      _disposeController();
      _init();
    }
  }

  Future<void> _init() async {
    final c = VideoPlayerController.file(widget.file);
    _controller = c;
    await c.initialize();
    if (!mounted) return;
    setState(() => _initialized = true);
  }

  void _disposeController() {
    _controller?.dispose();
    _controller = null;
    _initialized = false;
  }

  @override
  void dispose() {
    _disposeController();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_initialized || _controller == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final controller = _controller!;
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Stack(
        fit: StackFit.expand,
        children: [
          FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(
              width: controller.value.size.width,
              height: controller.value.size.height,
              child: VideoPlayer(controller),
            ),
          ),
          Align(
            alignment: Alignment.center,
            child: InkWell(
              onTap: () async {
                if (!controller.value.isPlaying) {
                  await controller.play();
                } else {
                  await controller.pause();
                }
                if (mounted) setState(() => _playing = controller.value.isPlaying);
              },
              child: Container(
                width: 60,
                height: 60,
                decoration: const BoxDecoration(
                  color: Colors.white70,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _playing ? Icons.pause : Icons.play_arrow,
                  color: Colors.black,
                  size: 36,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
