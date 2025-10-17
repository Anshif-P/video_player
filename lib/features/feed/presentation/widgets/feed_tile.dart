import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../common/style/app_colors.dart';
import '../../domain/entities/feed.dart';
import '../provider/home_feed_provider.dart';
import 'video_player_box.dart';

class FeedTile extends StatelessWidget {
  const FeedTile({super.key, required this.feed, required this.index});
  final Feed feed;
  final int index;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HomeFeedProvider>();
    final playing = provider.playingIndex == index;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            leading: CircleAvatar(
              backgroundImage:
                  feed.user?.avatarUrl != null &&
                      feed.user!.avatarUrl!.isNotEmpty
                  ? NetworkImage(feed.user!.avatarUrl!)
                  : null,
              child: feed.user?.avatarUrl == null
                  ? const Icon(Icons.person)
                  : null,
            ),
            title: Text(feed.user?.name ?? 'Unknown User'),
            subtitle: const Text(
              '5 days ago',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          AspectRatio(
            aspectRatio: 16 / 9,
            child: playing
                ? VideoPlayerBox(url: feed.videoUrl, autoplay: true)
                : Stack(
                    fit: StackFit.expand,
                    children: [
                      if (feed.thumbnailUrl.isNotEmpty)
                        Image.network(feed.thumbnailUrl, fit: BoxFit.cover)
                      else
                        Container(color: Colors.black12),
                      Center(
                        child: InkWell(
                          onTap: () => provider.setPlaying(index),
                          child: Container(
                            width: 60,
                            height: 60,
                            decoration: const BoxDecoration(
                              color: Colors.white24,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.play_arrow,
                              color: Colors.red,
                              size: 36,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Text(
              feed.description,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
