import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../common/network/api_client.dart';
import '../../data/repository/feed_repository_impl.dart';
import '../../data/datasources/feed_remote_data_source.dart';
import '../../domain/usecases/get_categories.dart';
import '../../domain/usecases/get_home_feeds.dart';
import '../provider/category_provider.dart';
import '../../../auth/presentation/provider/auth_provider.dart';
import '../provider/home_feed_provider.dart';
import '../widgets/category_chips.dart';
import '../widgets/feed_tile.dart';
import '../../../../common/routes/app_router.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final FeedRepositoryImpl repo;

  @override
  void initState() {
    super.initState();
    final client = ApiClient();
    repo = FeedRepositoryImpl(FeedRemoteDataSource(client));
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthProvider?>();
    final token = auth?.token;
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => CategoryProvider(
            GetCategoriesUseCase(repo),
          )..fetch(),
        ),
        ChangeNotifierProvider(
          create: (_) => HomeFeedProvider(
            GetHomeFeedsUseCase(repo),
            token: token,
          )..fetch(),
        ),
      ],
      child: Builder(
        builder: (context) {
          final categories = context.watch<CategoryProvider>();
          final feedProv = context.watch<HomeFeedProvider>();

          return Scaffold(
            floatingActionButton: FloatingActionButton(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.addFeed),
              child: const Icon(Icons.add),
            ),
            body: RefreshIndicator(
              onRefresh: () async {
                await Future.wait([
                  context.read<CategoryProvider>().fetch(),
                  context.read<HomeFeedProvider>().fetch(),
                ]);
              },
              child: SafeArea(
                child: CustomScrollView(
                  slivers: [
                    SliverAppBar(
                      pinned: false,
                      floating: false,
                      snap: false,
                      automaticallyImplyLeading: false,
                      expandedHeight: 80,
                      flexibleSpace: FlexibleSpaceBar(
                        background: Padding(
                          padding: const EdgeInsets.only(
                            left: 16,
                            right: 16,
                            top: 10,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,

                                children: [
                                  Text(
                                    'Hello Maria',
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'Welcome back to Section',
                                    style: TextStyle(color: Colors.white70),
                                  ),
                                ],
                              ),

                              GestureDetector(
                                onTap: () => Navigator.pushNamed(
                                  context,
                                  AppRoutes.myFeeds,
                                ),
                                child: CircleAvatar(child: Icon(Icons.person)),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (!(feedProv.loading && feedProv.feeds.isEmpty))
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: categories.loading && categories.items.isEmpty
                              ? const SizedBox.shrink()
                              : CategoryChips(
                                  categories: categories.items,
                                  selectedIds: {...feedProv.categoryIds},
                                  onToggle: (id) => context.read<HomeFeedProvider>().toggleCategory(id),
                                ),
                        ),
                      ),
                    if (feedProv.loading && feedProv.feeds.isEmpty)
                      const SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (feedProv.error != null && feedProv.feeds.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Center(
                            child: Text(
                              'Failed to load feeds: ${feedProv.error}',
                              style: const TextStyle(color: Colors.redAccent),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      )
                    else if (!feedProv.loading && feedProv.feeds.isEmpty)
                      const SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(child: Text('No feeds available')),
                      )
                    else
                      SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) => FeedTile(
                            feed: feedProv.feeds[index],
                            index: index,
                          ),
                          childCount: feedProv.feeds.length,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
