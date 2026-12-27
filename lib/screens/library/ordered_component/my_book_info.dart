import 'dart:math' as math;
import 'package:sprit/widgets/ios/native_components.dart';
import 'package:flutter/material.dart';
import 'package:sprit/widgets/ios/library_sheet.dart';
import 'package:sprit/widgets/ios/native_control.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';
import 'package:scaler/scaler.dart';
import 'package:sprit/amplitude_service.dart';
import 'package:sprit/apis/services/book_library.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/common/util/functions.dart';
import 'package:sprit/common/value/amplitude_events.dart';
import 'package:sprit/common/value/router.dart';
import 'package:sprit/popups/library/state_select.dart';
import 'package:sprit/providers/library_book_state.dart';
import 'package:sprit/providers/user_info.dart';
import 'package:sprit/screens/library/widgets/my_book_info.dart';

Future<BookLibraryByStateListCallback> getBookLibraryByState(
  BuildContext context,
  List<LibraryBookState> stateList,
  int page,
) async {
  return await BookLibraryService.getBookLibraryByState(
    stateList,
    page,
  );
}

class MyBookInfoComponent extends StatefulWidget {
  const MyBookInfoComponent({super.key, required this.onBookChanged});
  final VoidCallback onBookChanged;

  @override
  State<MyBookInfoComponent> createState() => _MyBookInfoComponentState();
}

class _MyBookInfoComponentState extends State<MyBookInfoComponent> {
  List<BookLibraryByStateList> bookLibraryByStateList = [];
  bool bookLibraryByStateListMoreAvailable = false;
  int bookLibraryByStateListCurrentPage = 1;

  int _request = 0;
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool more = false}) async {
    if (more && _loading) return;
    final current = ++_request;
    final page = more ? bookLibraryByStateListCurrentPage + 1 : 1;
    setState(() {
      _loading = true;
      _failed = false;
      if (!more) {
        bookLibraryByStateList = [];
        bookLibraryByStateListMoreAvailable = false;
      }
    });
    try {
      final result = await getBookLibraryByState(context,
          context.read<LibraryBookListState>().getLibraryBookState, page);
      if (!mounted || current != _request) return;
      setState(() {
        bookLibraryByStateList = [
          ...bookLibraryByStateList,
          ...result.bookLibraryByStateList
        ];
        bookLibraryByStateListMoreAvailable = result.moreAvailable;
        bookLibraryByStateListCurrentPage = page;
        _loading = false;
      });
    } catch (_) {
      if (!mounted || current != _request) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  Future<void> _filter() async {
    final uuid = context.read<UserInfoState>().userInfo.userUuid;
    AmplitudeService().logEvent(AmplitudeEvent.libraryMyBookChoiceButton,
        properties: {'userUuid': uuid});
    final model = context.read<LibraryBookListState>();
    if (!usesUIKit) {
      showModal(
          context,
          LibraryStateSelect(
              libraryBookState: model.getLibraryBookState, callback: _load),
          false);
      return;
    }
    final applied = await LibrarySheet.filter(model);
    if (!mounted || !applied) return;
    AmplitudeService().logEvent(AmplitudeEvent.libraryMyBookState, properties: {
      'userUuid': uuid,
      'state': model.getLibraryBookState.toString()
    });
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final filters = context.watch<LibraryBookListState>().getLibraryBookState;
    final label = filters.length == 1 && usesUIKit
        ? LibrarySheet.states[filters.single.name.toUpperCase()]!
        : getSelectedKindString(filters);
    return Column(
      children: [
        SizedBox(
          width: Scaler.width(0.85, context),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Text(
                '나의 책 정보',
                style: TextStyles.myLibrarySubTitleStyle,
              ),
              const SizedBox(
                width: 15,
              ),
              if (usesUIKit)
                Flexible(
                    child: NativeButton(
                        title: label,
                        label: '표시할 책, $label',
                        width: 114,
                        symbol: 'chevron.down',
                        fontSize: 14,
                        plain: true,
                        foregroundColor: ColorSet.textAction,
                        onPressed: _filter))
              else
                InkWell(
                  onTap: _filter,
                  splashColor: Colors.transparent,
                  highlightColor: Colors.transparent,
                  child: Row(
                    children: [
                      Text(
                        label,
                        style: TextStyles.myLibraryMyBookStyle,
                      ),
                      SvgPicture.asset(
                        'assets/images/show_more_semi_dark_grey.svg',
                        width: 21,
                      )
                    ],
                  ),
                )
            ],
          ),
        ),
        const SizedBox(
          height: 8,
        ),
        if (_loading && bookLibraryByStateList.isEmpty)
          const SizedBox(height: 120, child: Center(child: PlatformSpinner()))
        else if (_failed && bookLibraryByStateList.isEmpty)
          TextButton(onPressed: _load, child: const Text('책 정보를 다시 불러오기'))
        else
          bookLibraryByStateList.isNotEmpty
              ? Container(
                  width: Scaler.width(0.85, context),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 20,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: ColorSet.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 4,
                        offset: const Offset(0, 0),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      ListView.builder(
                        padding: usesUIKit ? EdgeInsets.zero : null,
                        primary: false,
                        itemCount: bookLibraryByStateList.length,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemBuilder: (context, index) {
                          return Column(
                            children: [
                              MyBookInfoWidget(
                                bookUuid:
                                    bookLibraryByStateList[index].bookUuid,
                                count: bookLibraryByStateList[index].count,
                                state: bookLibraryByStateList[index].state,
                                key: ValueKey(
                                    bookLibraryByStateList[index].bookUuid),
                                callback: () {
                                  if (!mounted) return;
                                  widget.onBookChanged();
                                  _load();
                                },
                              ),
                              index != bookLibraryByStateList.length - 1
                                  ? const SizedBox(
                                      height: 12,
                                    )
                                  : Container(),
                            ],
                          );
                        },
                      ),
                      bookLibraryByStateListMoreAvailable
                          ? Column(
                              children: [
                                const SizedBox(
                                  height: 15,
                                ),
                                InkWell(
                                  onTap: () async {
                                    AmplitudeService().logEvent(
                                      AmplitudeEvent.libraryMyBookShowMore,
                                      properties: {
                                        'userUuid': context
                                            .read<UserInfoState>()
                                            .userInfo
                                            .userUuid,
                                      },
                                    );
                                    await _load(more: true);
                                  },
                                  splashColor: Colors.transparent,
                                  highlightColor: Colors.transparent,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        _failed ? '다시 시도' : '더보기',
                                        style:
                                            TextStyles.myLibraryShowMoreStyle,
                                      ),
                                      SvgPicture.asset(
                                        'assets/images/show_more_grey.svg',
                                        width: 21,
                                      )
                                    ],
                                  ),
                                ),
                              ],
                            )
                          : bookLibraryByStateList.length > 3
                              ? Column(
                                  children: [
                                    const SizedBox(
                                      height: 15,
                                    ),
                                    InkWell(
                                      onTap: () async {
                                        setState(() {
                                          bookLibraryByStateList =
                                              bookLibraryByStateList.sublist(
                                                  0, 3);
                                          bookLibraryByStateListMoreAvailable =
                                              true;
                                          bookLibraryByStateListCurrentPage = 1;
                                        });
                                      },
                                      splashColor: Colors.transparent,
                                      highlightColor: Colors.transparent,
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            '숨기기',
                                            style: TextStyles
                                                .myLibraryShowMoreStyle,
                                          ),
                                          Transform.rotate(
                                            angle: 180 * math.pi / 180,
                                            child: SvgPicture.asset(
                                              'assets/images/show_more_grey.svg',
                                              width: 21,
                                            ),
                                          )
                                        ],
                                      ),
                                    ),
                                  ],
                                )
                              : Container(),
                    ],
                  ),
                )
              : Container(
                  width: Scaler.width(0.85, context),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 20,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: ColorSet.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 4,
                        offset: const Offset(0, 0),
                      ),
                    ],
                  ),
                  child: SizedBox(
                    width: Scaler.width(0.85, context),
                    height: 80,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '등록된 책 정보가 없어요',
                            style: TextStyles.myLibraryWarningStyle.copyWith(
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(
                            height: 8,
                          ),
                          InkWell(
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                RouteName.search,
                              );
                            },
                            child: Container(
                              height: 40,
                              decoration: BoxDecoration(
                                color: ColorSet.white,
                                borderRadius: BorderRadius.circular(14),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.1),
                                    offset: const Offset(0, 0),
                                    blurRadius: 4,
                                    spreadRadius: 0,
                                  ),
                                ],
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    '책 검색하고 등록하기 ',
                                    style:
                                        TextStyles.myLibraryBookMarkEmptyStyle,
                                  ),
                                  Icon(
                                    Icons.search,
                                    size: 16,
                                    color: ColorSet.darkGrey,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
      ],
    );
  }
}
