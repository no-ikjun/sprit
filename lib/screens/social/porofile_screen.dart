import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:scaler/scaler.dart';
import 'package:sprit/widgets/scroll_edge_layout.dart';
import 'package:sprit/apis/services/article.dart';
import 'package:sprit/apis/services/follow.dart';
import 'package:sprit/apis/services/profile.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/screens/social/widgets/phrase_article.dart';
import 'package:sprit/screens/social/widgets/review_article.dart';
import 'package:sprit/screens/social/widgets/start_article.dart';
import 'package:sprit/widgets/custom_app_bar.dart';
import 'package:sprit/widgets/ios/native_components.dart';
import 'package:sprit/widgets/ios/native_control.dart';

Future<List<ArticleInfo>> getUserArticleList(
  String profileUuid,
  int page,
) async {
  try {
    return await ArticleService.getUserArticleList(profileUuid, page);
  } catch (e) {
    return [];
  }
}

Future<List<int>> getFollowCount(String profileUuid) async {
  try {
    return await FollowService.getFollowerCount(profileUuid);
  } catch (e) {
    return [0, 0];
  }
}

class UserProfileScreen extends StatefulWidget {
  final String profileUuid;

  const UserProfileScreen({super.key, required this.profileUuid});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  final ScrollController _scrollController = ScrollController();

  ProfileInfo? profileInfo;
  int followerCount = 0;
  int followingCount = 0;
  List<ArticleInfo> articleList = [];
  bool hasMore = true;
  int page = 2;
  bool isLoading = false;
  bool articleLoading = false;

  Future<void> _fetchData() async {
    if (isLoading) return;
    setState(() => isLoading = true);
    try {
      final id = widget.profileUuid;
      final (profile, articles, counts) = await (
        ProfileService.getProfileInfo(id),
        getUserArticleList(id, 1),
        getFollowCount(id),
      ).wait;
      if (!mounted) return;
      profileInfo = profile;
      followerCount = counts.firstOrNull ?? 0;
      followingCount = counts.elementAtOrNull(1) ?? 0;
      articleList = articles;
      hasMore = articles.length >= 10;
      page = 2;
    } catch (e) {
      debugPrint('프로필 정보 조회 실패 $e');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> _loadMore() async {
    if (articleLoading) return;
    setState(() {
      articleLoading = true;
    });
    try {
      final current = articleList;
      final newArticles = await getUserArticleList(widget.profileUuid, page);
      if (!mounted || current != articleList) return;
      articleList.addAll(newArticles);
      hasMore = newArticles.length >= 10;
      page++;
    } catch (e) {
      debugPrint('프로필 정보 조회 실패 $e');
    } finally {
      if (mounted) {
        setState(() {
          articleLoading = false;
        });
      }
    }
  }

  void _onScroll() {
    if (!hasMore || isLoading) return;
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent) {
      _loadMore();
    }
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _fetchData();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Keep the same native bar mounted while data loads or refreshes.
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: ColorSet.background,
      body: ScrollEdgeLayout(
          header: CustomAppBar(label: profileInfo?.nickname ?? '프로필'),
          body: (insets) => _buildBody(context, insets)),
    );
  }

  Widget _buildBody(BuildContext context, EdgeInsets insets) {
    if (profileInfo == null) {
      if (isLoading) return const Center(child: PlatformSpinner(radius: 18));
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('프로필을 불러오지 못했어요',
                style: TextStyles.myLibraryDescriptionStyle
                    .copyWith(color: ColorSet.textSecondary)),
            TextButton(
                onPressed: _fetchData,
                child: const Text('다시 시도',
                    style: TextStyle(color: ColorSet.textAction))),
          ],
        ),
      );
    }
    final scrollView = CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      controller: _scrollController,
      slivers: [
        if (usesUIKit)
          PlatformRefresh(onRefresh: _fetchData, indicatorOffset: insets.top),
        SliverToBoxAdapter(child: SizedBox(height: insets.top)),
        SliverToBoxAdapter(
          child: Column(
            children: [
              SizedBox(
                width: Scaler.width(0.85, context),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(50),
                      child: Image.network(
                        "https://d3ob3cint7tr3s.cloudfront.net/${profileInfo?.image}",
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            SvgPicture.asset(
                          'assets/images/default_profile.svg',
                          width: 100,
                          height: 100,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(
                      width: 20,
                    ),
                    Expanded(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 95),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              profileInfo?.nickname ?? '',
                              style: TextStyles.myLibraryNicknameStyle,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              profileInfo?.description ?? '',
                              style: TextStyles.myLibraryDescriptionStyle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Row(
                                  children: [
                                    Row(
                                      children: [
                                        const Text(
                                          "팔로워 ",
                                          style:
                                              TextStyles.myLibraryFollowerStyle,
                                        ),
                                        Text(
                                          "$followerCount명",
                                          style: TextStyles
                                              .myLibraryFollowerStyle
                                              .copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const Text(
                                      " · ",
                                      style: TextStyles.myLibraryFollowerStyle,
                                    ),
                                    Row(
                                      children: [
                                        const Text(
                                          "팔로잉 ",
                                          style:
                                              TextStyles.myLibraryFollowerStyle,
                                        ),
                                        Text(
                                          "$followingCount명",
                                          style: TextStyles
                                              .myLibraryFollowerStyle
                                              .copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                )),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(
                height: 20,
              ),
              SizedBox(
                width: Scaler.width(0.85, context),
                child: const Row(
                  children: [
                    Text('독서 활동', style: TextStyles.myLibrarySubTitleStyle),
                  ],
                ),
              ),
              const SizedBox(
                height: 8,
              ),
              Column(
                children: articleList.map((e) {
                  if (e.type == 'record') {
                    return StartArticle(
                      articleUuid: e.articleUuid,
                      userUuid: e.userUuid,
                      bookUuid: e.bookUuid,
                      createdAt: e.createdAt,
                      clickable: false,
                    );
                  } else if (e.type == 'review') {
                    return ReviewArticle(
                      articleUuid: e.articleUuid,
                      userUuid: e.userUuid,
                      bookUuid: e.bookUuid,
                      data: e.data,
                      createdAt: e.createdAt,
                      clickable: false,
                    );
                  } else if (e.type == 'phrase') {
                    return PhraseArticle(
                      articleUuid: e.articleUuid,
                      userUuid: e.userUuid,
                      bookUuid: e.bookUuid,
                      data: e.data,
                      createdAt: e.createdAt,
                      clickable: false,
                    );
                  } else {
                    return Container();
                  }
                }).toList(),
              ),
              const SizedBox(
                height: 30,
              ),
              if (articleLoading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: PlatformSpinner(radius: 15),
                ),
            ],
          ),
        ),
        SliverToBoxAdapter(child: SizedBox(height: insets.bottom)),
      ],
    );
    if (usesUIKit) return scrollView;
    return RefreshIndicator(
      onRefresh: _fetchData,
      color: ColorSet.primary,
      child: scrollView,
    );
  }
}
