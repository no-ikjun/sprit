import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:scaler/scaler.dart';
import 'package:sprit/apis/services/book.dart';
import 'package:sprit/apis/services/book_library.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/common/util/functions.dart';
import 'package:sprit/common/value/router.dart';
import 'package:sprit/popups/book/register_book_library.dart';
import 'package:sprit/screens/read/widgets/reading_action_bar.dart';
import 'package:sprit/widgets/ios/native_control.dart';
import 'package:sprit/widgets/ios/window_layout.dart';
import 'package:sprit/widgets/book_thumbnail.dart';
import 'package:sprit/widgets/custom_app_bar.dart';
import 'package:sprit/widgets/scroll_edge_layout.dart';
import 'package:sprit/widgets/custom_button.dart';
import 'package:sprit/widgets/remove_glow.dart';
import 'package:sprit/widgets/star_row.dart';
import 'package:sprit/screens/search/widgets/search_feedback.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:sprit/widgets/ios/native_components.dart';

Future<BookInfo> getBookInfoByUuid(
  BuildContext context,
  String uuid,
) async {
  return await BookInfoService.getBookInfoByUuid(uuid);
}

Future<bool> setBookLibrary(
  String bookUuid,
  String state,
) async {
  try {
    return await BookLibraryService.setBookLibrary(bookUuid, state);
  } catch (e) {
    return false;
  }
}

class BookDetailScreen extends StatefulWidget {
  final String bookUuid;

  const BookDetailScreen({super.key, required this.bookUuid});

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  BookInfo bookInfo = const BookInfo(
    bookUuid: '',
    isbn: '',
    title: '',
    authors: [],
    publisher: '',
    translators: [],
    searchUrl: '',
    thumbnail: '',
    content: '',
    publishedAt: '',
    updatedAt: '',
    score: 0,
    star: 0,
    starCount: 0,
  );
  bool isLoading = false;

  final ScrollController _scrollController = ScrollController();
  bool _showButton = true;

  bool _failed = false;
  Future<void> getBookInfo() async {
    setState(() {
      isLoading = true;
      _failed = false;
    });
    try {
      final info = await getBookInfoByUuid(context, widget.bookUuid);
      if (!mounted) return;
      setState(() {
        bookInfo = info;
        _failed = info.bookUuid.isEmpty;
        isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        isLoading = false;
        _failed = true;
      });
    }
  }

  void _reviews() => Navigator.pushNamed(context, RouteName.review,
      arguments: bookInfo.bookUuid);

  Widget _details() {
    final score = '(${bookInfo.star.toStringAsFixed(1)}/5.0)';
    final count = bookInfo.starCount;
    final reviewButton = usesUIKit
        ? NativeButton(
            title: '모두 보기 ($count)',
            symbol: 'chevron.right',
            plain: true,
            fontSize: 14,
            width: 122,
            foregroundColor: ColorSet.textAction,
            onPressed: _reviews)
        : InkWell(
            onTap: _reviews,
            child: Text('모두 보기 ($count) >',
                style: TextStyles.bookDeatilReviewScoreStyle.copyWith(
                    color: ColorSet.semiDarkGrey, letterSpacing: -.8)));
    final sections = [
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('도서 정보', style: TextStyles.bookDeatilSubTitleStyle),
        const SizedBox(height: 8),
        for (final entry in {
          '출판사': bookInfo.publisher,
          '출판일': bookInfo.publicationDate,
          'ISBN': bookInfo.isbn.trim().split(' ').first,
        }.entries)
          Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child:
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                SizedBox(
                    width: usesUIKit ? 62 : 54,
                    child: Text(entry.key,
                        style: TextStyles.bookDeatilLabelStyle)),
                Expanded(
                    child: Text(entry.value.isEmpty ? '—' : entry.value,
                        style: TextStyles.bookDeatilLabelStyle.copyWith(
                            color: ColorSet.secondary(ColorSet.semiDarkGrey)))),
              ])),
      ]),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('리뷰', style: TextStyles.bookDeatilSubTitleStyle),
          if (usesUIKit && count > 0) reviewButton,
        ]),
        if (!usesUIKit || count == 0) const SizedBox(height: 8),
        if (usesUIKit && count == 0)
          Text('아직 등록된 리뷰가 없어요.',
              style: TextStyles.bookDeatilLabelStyle
                  .copyWith(color: ColorSet.textSecondary))
        else
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Flexible(
                child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      StarRowWidget(star: bookInfo.star, size: 18, gap: 5),
                      const SizedBox(width: 7),
                      Text(score, style: TextStyles.bookDeatilReviewScoreStyle),
                    ]))),
            if (!usesUIKit) reviewButton,
          ]),
      ]),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('도서 소개', style: TextStyles.bookDeatilSubTitleStyle),
        const SizedBox(height: 8),
        Text(bookInfo.content.isNotEmpty ? bookInfo.content : '도서 소개가 없습니다',
            style: TextStyles.bookDeatilContentStyle),
      ]),
    ];
    if (!usesUIKit) {
      return Column(children: [
        for (final section in sections) ...[
          if (section != sections.first) const SizedBox(height: 8),
          Container(
              width: double.infinity,
              color: ColorSet.white,
              padding: const EdgeInsets.symmetric(vertical: 15),
              alignment: Alignment.center,
              child:
                  SizedBox(width: Scaler.width(.85, context), child: section)),
        ],
      ]);
    }
    return Container(
        width: Scaler.width(.85, context),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
            color: ColorSet.surfaceCard,
            borderRadius: BorderRadius.circular(14)),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          sections.first,
          const Divider(height: 22, color: ColorSet.borderSubtle),
          sections[1],
          const SizedBox(height: 18),
          sections.last,
        ]));
  }

  @override
  void initState() {
    super.initState();
    if (!usesUIKit) _scrollController.addListener(_scrollListener);
    getBookInfo();
  }

  void _startReading() {
    Navigator.pushNamed(context, RouteName.recordSetting,
        arguments: bookInfo.bookUuid);
  }

  void _scrollListener() {
    if (_scrollController.offset >=
        _scrollController.position.maxScrollExtent) {
      setState(() {
        _showButton = false;
      });
    } else {
      setState(() {
        _showButton = true;
      });
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_scrollListener);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final layout = WindowLayout.of(context);
    final showAction = usesUIKit && !isLoading && !_failed;
    final compactFooter = showAction &&
        (layout.regular || layout.guide != null || layout.division != null);
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: ColorSet.background,
      body: ScrollEdgeLayout(
        header: const CustomAppBar(label: '상세 정보'),
        footerFollowsContent: compactFooter,
        footer: showAction
            ? ReadingActionBar(
                title: '독서 시작하기',
                onPressed: _startReading,
                separated: !compactFooter)
            : null,
        body: (insets) => isLoading
            ? Padding(
                padding: insets,
                child: const Column(
                  children: [
                    SizedBox(height: 100),
                    PlatformSpinner(radius: 15),
                  ],
                ),
              )
            : _failed
                ? Center(
                    child: SearchFeedback(
                        title: '책 정보를 불러오지 못했어요', retry: getBookInfo))
                : Stack(
                    alignment: usesUIKit
                        ? Alignment.topCenter
                        : Alignment.bottomCenter,
                    children: [
                      ScrollConfiguration(
                        behavior: RemoveGlow(),
                        child: SingleChildScrollView(
                          padding: insets,
                          physics: const BouncingScrollPhysics(),
                          controller: _scrollController,
                          child: Column(
                            children: [
                              SizedBox(
                                width: Scaler.width(0.85, context),
                                child: Column(
                                  children: [
                                    BookThumbnail(
                                      imgUrl: bookInfo.thumbnail,
                                      width: usesUIKit ? 116 : 150,
                                      height: usesUIKit ? 168 : 216.67,
                                    ),
                                    const SizedBox(
                                      height: 15,
                                    ),
                                    Text(
                                      bookInfo.title,
                                      style: TextStyles.bookDeatilTitleStyle,
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(
                                      height: 5,
                                    ),
                                    if (usesUIKit)
                                      Text(
                                          [
                                            bookInfo.authors.join(', '),
                                            bookInfo.publisher
                                          ]
                                              .where((t) => t.isNotEmpty)
                                              .join(' · '),
                                          style: TextStyles
                                              .bookDeatilAuthorStyle
                                              .copyWith(
                                                  color:
                                                      ColorSet.textSecondary),
                                          textAlign: TextAlign.center,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis)
                                    else
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            '저자 ',
                                            style: TextStyles
                                                .bookDeatilAuthorStyle
                                                .copyWith(
                                              color: ColorSet.secondary(
                                                  ColorSet.grey),
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                          Container(
                                            constraints: BoxConstraints(
                                              maxWidth:
                                                  Scaler.width(0.85, context) -
                                                      30,
                                            ),
                                            child: Text(
                                              bookInfo.authors.join(', '),
                                              style: TextStyles
                                                  .bookDeatilAuthorStyle,
                                              textAlign: TextAlign.center,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                  ],
                                ),
                              ),
                              const SizedBox(
                                height: 18,
                              ),
                              SizedBox(
                                width: Scaler.width(0.85, context),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    CustomButton(
                                      role: ButtonRole.secondary,
                                      onPressed: () async {
                                        final response = await setBookLibrary(
                                          bookInfo.bookUuid,
                                          'BEFORE',
                                        );
                                        if (!context.mounted) return;
                                        showModal(
                                          context,
                                          RegisterBookLibraryConfirm(
                                            result: response,
                                            state: 'BEFORE',
                                          ),
                                          false,
                                        );
                                      },
                                      width: Scaler.width(0.41, context),
                                      height: 48,
                                      borderRadius: 12,
                                      color: ColorSet.superLightGrey,
                                      borderColor: ColorSet.superLightGrey,
                                      child: Text(
                                        '읽을 예정이에요',
                                        style: TextStyles.bookDetailButtonStyle
                                            .copyWith(
                                          color: ColorSet.darkGrey,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                    CustomButton(
                                      role: ButtonRole.secondary,
                                      onPressed: () async {
                                        final response = await setBookLibrary(
                                          bookInfo.bookUuid,
                                          'AFTER',
                                        );
                                        if (!context.mounted) return;
                                        showModal(
                                          context,
                                          RegisterBookLibraryConfirm(
                                            result: response,
                                            state: 'AFTER',
                                          ),
                                          false,
                                        );
                                      },
                                      width: Scaler.width(0.41, context),
                                      height: 48,
                                      borderRadius: 12,
                                      color: ColorSet.superLightGrey,
                                      borderColor: ColorSet.superLightGrey,
                                      child: Text(
                                        '이미 읽었어요',
                                        style: TextStyles.bookDetailButtonStyle
                                            .copyWith(
                                          color: ColorSet.darkGrey,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(
                                height: 15,
                              ),
                              _details(),
                              if (!compactFooter ||
                                  bookInfo.searchUrl.isNotEmpty)
                                const SizedBox(height: 24),
                              if (bookInfo.searchUrl.isNotEmpty)
                                InkWell(
                                  onTap: () async {
                                    await launchUrl(
                                        Uri.parse(bookInfo.searchUrl));
                                  },
                                  splashColor: Colors.transparent,
                                  highlightColor: Colors.transparent,
                                  child: Container(
                                    width: Scaler.width(0.85, context),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 21,
                                      vertical: 14,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF3D3D3D),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          children: [
                                            Image.asset(
                                              'assets/images/daum_logo.png',
                                              height: 22,
                                            ),
                                            const SizedBox(
                                              width: 10,
                                            ),
                                            Image.asset(
                                              'assets/images/kakao_text_logo.png',
                                              height: 18,
                                            ),
                                          ],
                                        ),
                                        Flexible(
                                            child: FittedBox(
                                                fit: BoxFit.scaleDown,
                                                child: Text(
                                                  '상세 정보 검색  >',
                                                  style: TextStyles
                                                      .bookDeatilLabelStyle
                                                      .copyWith(
                                                    color: ColorSet.white,
                                                  ),
                                                ))),
                                      ],
                                    ),
                                  ),
                                ),
                              // The unseparated action bar adds 12 pt above
                              // the button, leaving 16 pt after the last item.
                              SizedBox(height: compactFooter ? 4 : 18),
                            ],
                          ),
                        ),
                      ),
                      if (!usesUIKit)
                        AnimatedPositioned(
                          duration: const Duration(milliseconds: 200),
                          bottom: _showButton ? 10.0 : -60.0,
                          child: InkWell(
                            onTap: _startReading,
                            splashColor: Colors.transparent,
                            highlightColor: Colors.transparent,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 23,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: ColorSet.primary,
                                borderRadius: const BorderRadius.all(
                                  Radius.circular(28),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color:
                                        ColorSet.primary.withValues(alpha: 0.3),
                                    spreadRadius: 0,
                                    blurRadius: 4,
                                    offset: const Offset(
                                      0,
                                      4,
                                    ), // changes position of shadow
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  const Text(
                                    '독서 시작하기',
                                    style: TextStyles.bookDetailButtonStyle,
                                  ),
                                  const SizedBox(
                                    width: 10,
                                  ),
                                  SvgPicture.asset(
                                    'assets/images/white_right_arrow.svg',
                                    width: 6,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
      ),
    );
  }
}
