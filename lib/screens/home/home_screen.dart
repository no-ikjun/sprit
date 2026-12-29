import 'dart:async';

import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:scaler/scaler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sprit/amplitude_service.dart';
import 'package:sprit/apis/services/banner.dart';
import 'package:sprit/apis/services/book.dart';
import 'package:sprit/apis/services/book_library.dart';
import 'package:sprit/apis/services/notice.dart';
import 'package:sprit/apis/services/record.dart';
import 'package:sprit/apis/services/user_info.dart';
import 'package:sprit/apis/services/version.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/common/util/functions.dart';
import 'package:sprit/common/value/amplitude_events.dart';
import 'package:sprit/common/value/router.dart';
import 'package:sprit/popups/book/home_book_select.dart';
import 'package:sprit/popups/home/version_check.dart';
import 'package:sprit/providers/new_notice.dart';
import 'package:sprit/providers/user_info.dart';
import 'package:sprit/screens/analytics/widgets/grass_widget.dart';
import 'package:sprit/screens/home/widgets/home_actions.dart';
import 'package:sprit/screens/home/widgets/popular_book.dart';
import 'package:sprit/screens/search/search_screen.dart';
import 'package:sprit/widgets/book_thumbnail.dart';
import 'package:sprit/widgets/custom_app_bar.dart';
import 'package:sprit/widgets/loader.dart';
import 'package:sprit/widgets/native_ad.dart';
import 'package:sprit/widgets/nav_drawer.dart';
import 'package:sprit/widgets/scalable_inkwell.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:sprit/widgets/tab_scroll_layout.dart';
import 'package:sprit/widgets/ios/native_components.dart';
import 'package:sprit/widgets/ios/window_layout.dart';

// A failed home section should not prevent the others from rendering.
Future<T> _loadOr<T>(Future<T> request, T fallback) async {
  try {
    return await request;
  } catch (_) {
    return fallback;
  }
}

Future<PopularBookResponse> _popularBooks(int page) => _loadOr(
    BookInfoService.getPopularBook(page),
    const PopularBookResponse(books: [], moreAvailable: false));

Future<void> _checkVersion(BuildContext context) async {
  try {
    final package = await PackageInfo.fromPlatform();
    final version = await VersionService.getLatestVersion();
    if (!context.mounted || !version.updateRequired) return;
    if (package.version == version.versionNumber &&
        package.buildNumber == version.buildNumber) {
      return;
    }
    showModal(context, VersionCheck(functions: version.description.split('&&')),
        false);
  } catch (_) {
    // Version checks are optional when offline.
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _isLoading = false;
  int _generation = 0;
  List<BookInfo> bookInfo = [];

  int bannerCurrent = 0;
  List<BannerInfo> bannerInfo = [];

  List<BookInfo> popularBookInfo = [];
  bool moreAvailable = false;
  int currentPage = 1;
  bool isLoadingPopularBook = false;

  final ScrollController _scrollController = ScrollController();

  Future<void> _onRefresh() async {
    final generation = ++_generation;
    final (reading, user, banners, popular, latestNotice, _) = await (
      _loadOr(BookLibraryService.getBookLibrary('READING'), <BookInfo>[]),
      _loadOr(UserInfoService.getUserInfo(), null),
      _loadOr(BannerInfoService.getBannerInfo(), <BannerInfo>[]),
      _popularBooks(1),
      _loadOr(NoticeService.getlatestNoticeUuid(), ''),
      _checkVersion(context),
    ).wait;
    final prefs = await SharedPreferences.getInstance();
    if (!mounted || generation != _generation) return;
    setState(() {
      bannerCurrent = 0;
      currentPage = 1;
      isLoadingPopularBook = false;
      bookInfo = reading;
      bannerInfo = banners;
      popularBookInfo = popular.books;
      moreAvailable = popular.moreAvailable;
    });
    if (user != null) {
      context.read<UserInfoState>().updateUserInfo(user);
      unawaited(RecordService.refreshWidget());
    }
    final previous = prefs.getString('noticeUuid') ?? '';
    context.read<NewNoticeState>().updateNewNotice(previous != latestNotice);
    await prefs.setString('noticeUuid', latestNotice);
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _onRefresh();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent) {
      _loadMoreData();
    }
  }

  Future<void> _loadMoreData() async {
    if (!moreAvailable || isLoadingPopularBook) return;
    final generation = _generation;
    setState(() => isLoadingPopularBook = true);
    final page = await _popularBooks(currentPage + 1);
    if (!mounted || generation != _generation) return;
    setState(() {
      popularBookInfo.addAll(page.books);
      moreAvailable = page.moreAvailable;
      currentPage++;
      isLoadingPopularBook = false;
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _log(String name, [Map<String, dynamic> properties = const {}]) {
    AmplitudeService().logEvent(name, properties: {
      'userUuid': context.read<UserInfoState>().userInfo.userUuid,
      ...properties,
    });
  }

  void _openSearch() {
    _log(AmplitudeEvent.homeBookAddButton);
    Navigator.pushNamed(context, RouteName.search, arguments: '');
  }

  void _selectBook(BookInfo book) {
    _log(AmplitudeEvent.homeReadingBook, {'book_uuid': book.bookUuid});
    showModal(
        context,
        HomeBookSelect(
          bookTitle: book.title,
          bookUuid: book.bookUuid,
          onDelete: () async {
            final deleted = await _loadOr(
                BookLibraryService.deleteBookLibrary(book.bookUuid), false);
            if (mounted && deleted) await _onRefresh();
            return deleted;
          },
        ),
        false);
  }

  void _addRecord() {
    _log(AmplitudeEvent.homeSearchButton);
    Navigator.pushNamed(context, RouteName.addRecordScreen, arguments: '');
  }

  void _startReading() {
    _log(AmplitudeEvent.homeNotificationButton);
    Navigator.pushNamed(context, RouteName.recordSetting, arguments: '');
  }

  void _openBanner(BannerInfo banner) {
    _log(AmplitudeEvent.homeBannerClick, {'banner_url': banner.clickUrl});
    launchUrl(Uri.parse(banner.clickUrl));
  }

  Future<void> _openPopular(BookInfo book) async {
    if (_isLoading) return;
    _log(AmplitudeEvent.homePopularBookClick, {'book_uuid': book.bookUuid});
    setState(() => _isLoading = true);
    try {
      await showBookInfo(
          context, book.isbn.trim().split(' ')[0], book.isbn, '');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    void openMenu() {
      AmplitudeService().logEvent(
        AmplitudeEvent.homeHamburgerClick,
        properties: {
          'userUuid': context.read<UserInfoState>().userInfo.userUuid
        },
      );
      final scaffold = Scaffold.of(context);
      if (scaffold.hasDrawer) {
        scaffold.openDrawer();
      } else {
        scaffold.openEndDrawer();
      }
    }

    return TabScrollLayout(
      controller: _scrollController,
      onRefresh: _onRefresh,
      refreshColor: ColorSet.primary,
      behavior: const ScrollBehavior(),
      overlay: _isLoading ? const Loader() : null,
      header: CustomAppBar(
        isHomeScreen: true,
        rightIcons: [HomeDrawerButton(onPressed: openMenu)],
      ),
      child: TabSections(
        leading: [
          const SizedBox(
            height: 10,
          ),
          SizedBox(
            width: Scaler.width(0.85, context),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Flexible(
                  child: ConstrainedBox(
                    constraints:
                        BoxConstraints(maxWidth: Scaler.width(0.3, context)),
                    child: Text(
                      context.watch<UserInfoState>().userInfo.userNickname,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyles.homeNameStyle,
                    ),
                  ),
                ),
                Text(
                  bookInfo.isNotEmpty ? '님이 읽고있는 책이에요 📚' : '님, 독서를 시작하세요 📚',
                  style: TextStyles.homeNameStyle,
                ),
              ],
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              SizedBox(
                height: 160,
                child: bookInfo.isEmpty
                    ? SizedBox(
                        child: Row(
                          children: [
                            SizedBox(
                              width: Scaler.width(0.075, context),
                            ),
                            InkWell(
                              onTap: _openSearch,
                              splashColor: Colors.transparent,
                              highlightColor: Colors.transparent,
                              child: Container(
                                width: 90,
                                height: 130,
                                clipBehavior: Clip.hardEdge,
                                decoration: BoxDecoration(
                                  color: ColorSet.white,
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: Image.asset(
                                  'assets/images/home_plus.png',
                                  semanticLabel: '도서 추가',
                                  width: 90,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    : SizedBox(
                        width: Scaler.width(1, context),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: ListView.builder(
                            shrinkWrap: true,
                            scrollDirection: Axis.horizontal,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: bookInfo.length,
                            itemBuilder: (context, index) {
                              return Row(
                                children: [
                                  (index == 0)
                                      ? Row(
                                          children: [
                                            SizedBox(
                                              width:
                                                  Scaler.width(0.075, context),
                                            ),
                                            InkWell(
                                              onTap: _openSearch,
                                              splashColor: Colors.transparent,
                                              highlightColor:
                                                  Colors.transparent,
                                              child: Container(
                                                width: 90,
                                                height: 130,
                                                clipBehavior: Clip.hardEdge,
                                                decoration: BoxDecoration(
                                                  color: ColorSet.white,
                                                  borderRadius:
                                                      BorderRadius.circular(5),
                                                ),
                                                child: Image.asset(
                                                  'assets/images/home_plus.png',
                                                  semanticLabel: '도서 추가',
                                                  width: 90,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(
                                              width: 8,
                                            ),
                                          ],
                                        )
                                      : const SizedBox(
                                          width: 0,
                                        ),
                                  InkWell(
                                    onTap: () => _selectBook(bookInfo[index]),
                                    splashColor: Colors.transparent,
                                    highlightColor: Colors.transparent,
                                    child: BookThumbnail(
                                        imgUrl: bookInfo[index].thumbnail),
                                  ),
                                  (index == bookInfo.length - 1)
                                      ? SizedBox(
                                          width: Scaler.width(0.075, context),
                                        )
                                      : const SizedBox(
                                          width: 8,
                                        ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
              ),
            ],
          ),
          const SizedBox(
            height: 10,
          ),
          HomeActions(onAdd: _addRecord, onStart: _startReading),
          const SizedBox(
            height: 12,
          ),
          SizedBox(
            width: Scaler.width(1, context),
            child: bannerInfo.isNotEmpty
                ? CarouselSlider.builder(
                    itemCount: bannerInfo.length,
                    options: CarouselOptions(
                      viewportFraction: 0.87,
                      aspectRatio: Scaler.width(0.85, context) / 55,
                      autoPlay: true,
                      autoPlayInterval: const Duration(seconds: 10),
                      enlargeCenterPage: false,
                      enableInfiniteScroll: false,
                      onPageChanged: (index, reason) => {
                        setState(() {
                          bannerCurrent = index;
                        })
                      },
                    ),
                    itemBuilder: (context, index, realIndex) => ScalableInkWell(
                      onTap: () => _openBanner(bannerInfo[index]),
                      child: Container(
                        width: Scaler.width(0.85, context),
                        clipBehavior: Clip.hardEdge,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: Colors.transparent,
                        ),
                        child: Image.network(
                          bannerInfo[index].bannerUrl,
                          width: Scaler.width(0.85, context),
                        ),
                      ),
                    ),
                  )
                : Container(),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              bannerInfo.length,
              (index) => Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.symmetric(
                  vertical: 8,
                  horizontal: 3,
                ),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: bannerCurrent == index
                      ? ColorSet.grey
                      : ColorSet.lightGrey,
                ),
              ),
            ),
          ),
          const SizedBox(
            height: 12,
          ),
          const GrassWidget(),
        ],
        trailing: [
          const SizedBox(
            height: 15,
          ),
          SizedBox(
            width: Scaler.width(0.85, context),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(
                  '요즘 인기있는 책이에요 📖',
                  style: TextStyles.homeNameStyle,
                ),
              ],
            ),
          ),
          const SizedBox(
            height: 12,
          ),
          popularBookInfo.isNotEmpty
              ? Container(
                  width: Scaler.width(0.85, context),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 18,
                  ),
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color:
                              const Color(0xFF000000).withValues(alpha: 0.05),
                          offset: const Offset(0, 0),
                          blurRadius: 3,
                          spreadRadius: 0,
                        ),
                      ]),
                  child: Column(
                    children: [
                      ListView.builder(
                          // The outer tab already handles the safe area.
                          padding: EdgeInsets.zero,
                          primary: false,
                          itemCount: popularBookInfo.length,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemBuilder: (context, index) {
                            return Column(
                              children: [
                                index % 9 == 0 && index != 0
                                    ? const Column(
                                        children: [
                                          NativeAdTemplate(),
                                          SizedBox(
                                            height: 10,
                                          ),
                                        ],
                                      )
                                    : Container(),
                                PopularBookWidget(
                                  bookInfo: popularBookInfo[index],
                                  onTap: () =>
                                      _openPopular(popularBookInfo[index]),
                                ),
                              ],
                            );
                          }),
                      isLoadingPopularBook
                          ? const SizedBox(
                              height: 30,
                              child: Center(
                                child: PlatformSpinner(radius: 10),
                              ),
                            )
                          : Container(),
                    ],
                  ),
                )
              : Container(),
          const SizedBox(
            height: 25,
          ),
        ],
      ),
    );
  }
}
