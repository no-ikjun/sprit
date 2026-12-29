import 'package:barcode_scan2/barcode_scan2.dart';
import 'package:flutter/material.dart';
import 'package:scaler/scaler.dart';
import 'package:sprit/apis/services/book.dart';
import 'package:sprit/apis/services/book_search.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/common/util/platform.dart';
import 'package:sprit/common/value/router.dart';
import 'package:sprit/screens/search/widgets/search_result.dart';
import 'package:sprit/screens/search/widgets/search_feedback.dart';
import 'package:sprit/widgets/custom_app_bar.dart';
import 'package:sprit/widgets/scroll_edge_layout.dart';
import 'package:sprit/widgets/ios/native_components.dart';
import 'package:sprit/widgets/ios/window_layout.dart';
import 'package:sprit/widgets/ios/native_input.dart';
import 'package:sprit/widgets/loader.dart';
import 'package:sprit/widgets/native_ad.dart';
import 'package:sprit/widgets/remove_glow.dart';

Future<void> showBookInfo(
  BuildContext context,
  String isbn,
  String isbnAll,
  String redirect,
) async {
  BookInfo? bookInfo;
  try {
    bookInfo = await BookInfoService.getBookInfoByISBN(isbnAll);
    if (!context.mounted || ModalRoute.of(context)?.isCurrent == false) return;
    if (bookInfo == null && isbn.isNotEmpty) {
      await BookInfoService.registerBook(isbn);
      if (!context.mounted) return;
      bookInfo = await BookInfoService.getBookInfoByISBN(isbnAll);
    }
  } catch (_) {
    bookInfo = null;
  }
  if (!context.mounted || ModalRoute.of(context)?.isCurrent == false) return;
  if (bookInfo == null || bookInfo.bookUuid.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('책 정보를 불러오지 못했어요. 다시 시도해주세요.')));
    return;
  }
  if (redirect == 'newRecord' || redirect == 'addRecord') {
    Navigator.pushNamedAndRemoveUntil(
        context,
        redirect == 'newRecord'
            ? RouteName.recordSetting
            : RouteName.addRecordScreen,
        ModalRoute.withName(RouteName.home),
        arguments: bookInfo.bookUuid);
  } else {
    Navigator.pushNamed(context, RouteName.bookDetail,
        arguments: bookInfo.bookUuid);
  }
}

class SearchScreen extends StatefulWidget {
  final bool isHome;
  final String redirect;
  const SearchScreen({super.key, this.isHome = false, this.redirect = ''});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen>
    with AutomaticKeepAliveClientMixin {
  final _scrollController = ScrollController(keepScrollOffset: false);
  final _input = TextEditingController();
  String _submitted = '';
  int _request = 0;
  int _page = 0;
  List<BookSearchInfo> searchResult = [];
  bool _loading = false;
  bool _failed = false;
  bool _hasMore = false;
  bool isBookInfoLoading = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_hasMore &&
          !_loading &&
          !_failed &&
          _scrollController.position.extentAfter < 120) {
        _search(_submitted, more: true);
      }
    });
  }

  void _changed(String value) {
    if (_submitted.isEmpty || value.trim() == _submitted) return;
    setState(() {
      _request++;
      _submitted = '';
      searchResult = [];
      _failed = _loading = _hasMore = false;
    });
  }

  Future<void> _search(String text, {bool more = false}) async {
    final query = text.trim();
    if (query.isEmpty) return _changed('');
    if (_loading && _submitted == query) return;
    final request = ++_request;
    final page = more ? _page + 1 : 1;
    setState(() {
      _loading = true;
      _failed = false;
      _submitted = query;
      if (!more) {
        searchResult = [];
        _hasMore = false;
      }
    });
    try {
      final response = await BookSearchService.searchBook(query, page);
      if (!mounted || request != _request) return;
      final books = response['search_list'] as List<BookSearchInfo>;
      setState(() {
        searchResult.addAll(books);
        _hasMore = books.isNotEmpty && response['is_end'] == false;
        _page = page;
        _loading = false;
      });
    } catch (_) {
      if (!mounted || request != _request) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  Future<void> _scan() async {
    try {
      final result = await BarcodeScanner.scan();
      if (!mounted || result.type == ResultType.Cancelled) return;
      final isbn = result.rawContent.trim();
      if (result.type != ResultType.Barcode || isbn.isEmpty) {
        throw const FormatException();
      }
      _input.text = isbn;
      await _search(isbn);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('바코드를 읽지 못했어요. ISBN을 직접 입력해 보세요.')));
      }
    }
  }

  Future<void> _open(BookSearchInfo book) async {
    if (isBookInfoLoading) return;
    setState(() => isBookInfoLoading = true);
    try {
      await showBookInfo(context, book.isbn.trim().split(' ').first, book.isbn,
          widget.redirect);
    } finally {
      if (mounted) setState(() => isBookInfoLoading = false);
    }
  }

  Widget _feedback(EdgeInsets insets) {
    final first = _submitted.isEmpty;
    return CustomScrollView(slivers: [
      SliverPadding(
          padding: insets,
          sliver: SliverFillRemaining(
              hasScrollBody: false,
              child: Align(
                alignment: const Alignment(0, -.42),
                child: _loading
                    ? const PlatformSpinner(radius: 15)
                    : _failed
                        ? SearchFeedback(
                            title: '검색 결과를 불러오지 못했어요',
                            retry: () => _search(_submitted))
                        : usesUIKit
                            ? SearchFeedback(
                                title: first ? '어떤 책을 찾고 있나요?' : '검색 결과가 없어요',
                                message: first
                                    ? '책 제목을 입력하거나 바코드를 스캔해 보세요.'
                                    : '제목이나 저자 이름을 바꿔서 검색해 보세요.',
                              )
                            : Column(mainAxisSize: MainAxisSize.min, children: [
                                Image.asset('assets/images/no_search.png',
                                    height: 100),
                                Text('검색 결과가 없습니다',
                                    style: TextStyles.appBarLabel.copyWith(
                                        color: ColorSet.text
                                            .withValues(alpha: .4))),
                              ]),
              )))
    ]);
  }

  @override
  void dispose() {
    _input.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final scannerRect = WindowLayout.of(context).action(widget.isHome ? 0 : 1);
    return Scaffold(
      resizeToAvoidBottomInset: usesUIKit,
      backgroundColor: ColorSet.background,
      body: ScrollEdgeLayout(
        headerHeight: kToolbarHeight + 48 + 10,
        header: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomAppBar(
              label: '도서 검색',
              onlyLabel: widget.isHome,
              rightIcons: [
                if (scannerRect != null)
                  NativeButton(
                      symbol: 'barcode.viewfinder',
                      label: '바코드 스캔',
                      barAction: true,
                      onPressed: _scan),
              ],
            ),
            SizedBox(
              width: Scaler.width(0.85, context),
              child: Row(
                children: [
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                          right:
                              scannerRect != null ? 0 : (usesUIKit ? 10 : 15)),
                      child: TextField(
                        textInputAction: TextInputAction.search,
                        controller: _input,
                        onChanged: _changed,
                        onSubmitted: _search,
                        style: usesUIKit
                            ? TextStyles.textFieldStyle.copyWith(fontSize: 15)
                            : null,
                        autofocus: true,
                        decoration: InputDecoration(
                          hintText:
                              usesUIKit ? '제목, 저자 또는 ISBN 검색' : '검색어를 입력해주세요',
                          hintStyle: TextStyles.textFieldStyle.copyWith(
                            color: ColorSet.secondary(ColorSet.grey),
                          ),
                          focusedBorder: const OutlineInputBorder(
                            borderSide:
                                BorderSide(color: ColorSet.grey, width: 1.0),
                            borderRadius: BorderRadius.all(
                              Radius.circular(12),
                            ),
                          ),
                          contentPadding: const EdgeInsets.all(10),
                          filled: true,
                          fillColor: Colors.white,
                          enabledBorder: const OutlineInputBorder(
                            borderSide:
                                BorderSide(color: ColorSet.border, width: 1.0),
                            borderRadius: BorderRadius.all(
                              Radius.circular(12),
                            ),
                          ),
                          prefixIcon: const Icon(
                            Icons.search,
                            color: ColorSet.grey,
                          ),
                        ),
                      ).platformInput(),
                    ),
                  ),
                  if (scannerRect == null)
                    InkWell(
                      onTap: _scan,
                      child: Image.asset(
                        'assets/images/barcode_icon.png',
                        width: 30,
                      ),
                    ).platformButton(
                        symbol: 'barcode.viewfinder', label: '바코드 스캔'),
                ],
              ),
            ),
            const SizedBox(
              height: 10,
            ),
          ],
        ),
        overlay: isBookInfoLoading ? const Loader() : null,
        body: (insets) => Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: Scaler.width(.85, context),
            child: searchResult.isEmpty
                ? _feedback(insets)
                : ScrollEdgeScrollbar(
                    insets: insets,
                    controller: _scrollController,
                    child: ScrollConfiguration(
                      behavior: RemoveGlow(),
                      child: ListView.builder(
                        padding: insets,
                        controller: _scrollController,
                        itemCount: searchResult.length + (_hasMore ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index == searchResult.length) {
                            return _loading
                                ? const Padding(
                                    padding: EdgeInsets.all(12),
                                    child: Center(child: PlatformSpinner()))
                                : TextButton(
                                    onPressed: () =>
                                        _search(_submitted, more: true),
                                    child: Text(_failed ? '다시 시도' : '더보기',
                                        style: const TextStyle(
                                            color: ColorSet.textAction)));
                          }
                          final book = searchResult[index];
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
                              SearchResultWidget(
                                bookInfo: book,
                                onTap: () => _open(book),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
