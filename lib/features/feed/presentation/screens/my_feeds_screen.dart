import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../common/network/api_client.dart';
import '../../../../common/storage/token_storage.dart';
import '../../data/repository/feed_repository_impl.dart';
import '../../data/datasources/feed_remote_data_source.dart';
import '../provider/my_feeds_provider.dart';
import '../provider/home_feed_provider.dart';
import '../widgets/feed_tile.dart';
import '../../domain/usecases/get_my_feeds.dart';
import '../../domain/usecases/get_home_feeds.dart';

class MyFeedsScreen extends StatefulWidget {
  const MyFeedsScreen({super.key});

  @override
  State<MyFeedsScreen> createState() => _MyFeedsScreenState();
}

class _MyFeedsScreenState extends State<MyFeedsScreen> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    final prov = context.read<MyFeedsProvider?>();
    if (prov == null) return;
    if (_scrollController.position.pixels >
        _scrollController.position.maxScrollExtent - 200) {
      prov.fetchMore();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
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
                create: (_) => MyFeedsProvider(
                  GetMyFeedsUseCase(FeedRepositoryImpl(FeedRemoteDataSource(ApiClient()))),
                  token: token,
                )..refresh(),
              ),
              ChangeNotifierProvider(
                create: (_) => HomeFeedProvider(
                  GetHomeFeedsUseCase(FeedRepositoryImpl(FeedRemoteDataSource(ApiClient()))),
                ),
              ),
            ],
            child: Consumer<MyFeedsProvider>(
              builder: (context, prov, _) {
                return CustomScrollView(
                  controller: _scrollController,
                  slivers: [
                    SliverAppBar(
                      automaticallyImplyLeading: false,
                      pinned: true,
                      title: Row(
                        children: [
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 1,
                                ),
                              ),
                              child: Icon(Icons.chevron_left, size: 30),
                            ),
                          ),
                          SizedBox(width: 15),
                          Text('My Feed'),
                        ],
                      ),
                    ),
                    if (prov.loading && prov.items.isEmpty)
                      const SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else
                      SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            if (index >= prov.items.length) {
                              return const Padding(
                                padding: EdgeInsets.all(16.0),
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            }
                            return FeedTile(
                              feed: prov.items[index],
                              index: index,
                            );
                          },
                          childCount:
                              prov.items.length + (prov.loadingMore ? 1 : 0),
                        ),
                      ),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }
}
