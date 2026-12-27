import 'package:flutter/material.dart';
import 'package:sprit/widgets/ios/library_sheet.dart';
import 'package:sprit/widgets/ios/native_control.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';
import 'package:scaler/scaler.dart';
import 'package:sprit/amplitude_service.dart';
import 'package:sprit/apis/services/book.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/common/util/functions.dart';
import 'package:sprit/apis/services/book_library.dart';
import 'package:sprit/common/value/amplitude_events.dart';
import 'package:sprit/popups/library/book_state.dart';
import 'package:sprit/providers/user_info.dart';
import 'package:sprit/widgets/book_thumbnail.dart';
import 'package:sprit/widgets/ios/native_components.dart';

Future<BookInfo> getBookInfo(
  BuildContext context,
  String bookUuid,
) async {
  return await BookInfoService.getBookInfoByUuid(bookUuid);
}

class MyBookInfoWidget extends StatefulWidget {
  final String bookUuid;
  final int count;
  final String state;
  final VoidCallback callback;
  const MyBookInfoWidget({
    super.key,
    required this.bookUuid,
    required this.count,
    required this.state,
    required this.callback,
  });

  @override
  State<MyBookInfoWidget> createState() => _MyBookInfoWidgetState();
}

class _MyBookInfoWidgetState extends State<MyBookInfoWidget> {
  bool isLoading = false;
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
  );

  bool _saving = false;
  bool _failed = false;

  Future<void> _getBookInfo() async {
    setState(() {
      isLoading = true;
      _failed = false;
    });
    try {
      final value = await getBookInfo(context, widget.bookUuid);
      if (mounted) {
        setState(() {
          bookInfo = value;
          isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          isLoading = false;
          _failed = true;
        });
      }
    }
  }

  void _logOpen() {
    AmplitudeService()
        .logEvent(AmplitudeEvent.libraryMyBookChoice, properties: {
      'userUuid': context.read<UserInfoState>().userInfo.userUuid,
      'bookUuid': widget.bookUuid,
      'bookTitle': bookInfo.title,
      'bookState': widget.state,
    });
  }

  Future<void> _changeState(String state) async {
    if (_saving || state == widget.state) return;
    setState(() => _saving = true);
    bool saved;
    try {
      saved =
          await BookLibraryService.updateBookLibrary(widget.bookUuid, state);
    } catch (_) {
      saved = false;
    }
    if (!mounted) return;
    setState(() => _saving = false);
    if (saved) {
      widget.callback();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('독서 상태를 변경하지 못했어요. 다시 시도해주세요.')));
    }
  }

  Widget _menu() {
    const states = LibrarySheet.states;
    const brief = {'BEFORE': '읽을 책', 'READING': '읽는 중', 'AFTER': '독서 완료'};
    final reading = widget.state == 'READING';
    final label = brief[widget.state] ?? '상태 선택';
    return SizedBox(
        width: 94,
        height: 44,
        child: _saving
            ? const Center(child: PlatformSpinner())
            : NativeControl('menu', properties: {
                'shortTitle': label,
                'label': '${bookInfo.title}, $label',
                'items': states.values.toList(),
                'index': states.keys.toList().indexOf(widget.state),
                'background': (reading
                        ? ColorSet.surfaceSelected
                        : ColorSet.surfaceControl)
                    .toARGB32(),
                'foreground':
                    (reading ? ColorSet.textAction : ColorSet.textBody)
                        .toARGB32(),
              }, onEvent: (event, index) {
                if (event == 'open') _logOpen();
                if (event == 'change' &&
                    index is int &&
                    index >= 0 &&
                    index < states.length) {
                  _changeState(states.keys.elementAt(index));
                }
              }));
  }

  @override
  void initState() {
    super.initState();
    _getBookInfo();
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) {
      return TextButton(onPressed: _getBookInfo, child: const Text('다시 불러오기'));
    }
    return isLoading
        ? SizedBox(
            width: Scaler.width(0.85, context),
            height: 110,
            child: const PlatformSpinner(radius: 15),
          )
        : Row(
            children: [
              BookThumbnail(
                imgUrl: bookInfo.thumbnail,
                width: 76.15,
                height: 110,
              ),
              const SizedBox(
                width: 15,
              ),
              SizedBox(
                width: Scaler.width(0.85, context) - 30 - 76.15 - 15,
                height: 110,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          bookInfo.title,
                          style: TextStyles.myLibraryBookTitleStyle,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '${bookInfo.authors.isNotEmpty ? bookInfo.authors[0] : ''} ${bookInfo.publisher.isNotEmpty ? '· ${bookInfo.publisher}' : ''}',
                          style: TextStyles.myLibraryBookAuthorStyle,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                            child: Text(
                          usesUIKit && MediaQuery.sizeOf(context).width < 360
                              ? '기록 ${widget.count}개'
                              : '독서 기록 ${widget.count}개',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyles.myLibraryBookRecordCountStyle,
                        )),
                        if (usesUIKit)
                          _menu()
                        else
                          InkWell(
                            onTap: () {
                              _logOpen();
                              showModal(
                                context,
                                BookStateChange(
                                  bookTitle: bookInfo.title,
                                  bookUuid: bookInfo.bookUuid,
                                  callback: widget.callback,
                                ),
                                false,
                              );
                            },
                            splashColor: Colors.transparent,
                            highlightColor: Colors.transparent,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                color: (widget.state == 'READING')
                                    ? ColorSet.primaryLight
                                    : (widget.state == 'AFTER')
                                        ? ColorSet.lightGrey
                                        : GrassColor.grassDefault,
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    (widget.state == 'READING')
                                        ? '읽는 중'
                                        : (widget.state == 'AFTER')
                                            ? '독서 완료'
                                            : '읽을 책',
                                    style: TextStyles
                                        .myLibraryBookRecordStateStyle
                                        .copyWith(
                                      color: (widget.state == 'READING')
                                          ? ColorSet.white
                                          : (widget.state == 'AFTER')
                                              ? ColorSet.white
                                              : ColorSet.darkGrey,
                                    ),
                                  ),
                                  const SizedBox(
                                    width: 3,
                                  ),
                                  SvgPicture.asset(
                                    (widget.state == 'READING' ||
                                            widget.state == 'AFTER')
                                        ? 'assets/images/show_more_white.svg'
                                        : 'assets/images/show_more_semi_dark_grey.svg',
                                    width: 21,
                                  )
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
  }
}
