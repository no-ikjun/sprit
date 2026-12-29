import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';
import 'package:scaler/scaler.dart';
import 'package:sprit/amplitude_service.dart';
import 'package:sprit/apis/services/book.dart';
import 'package:sprit/apis/services/book_library.dart';
import 'package:sprit/apis/services/record.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/common/util/functions.dart';
import 'package:sprit/common/value/amplitude_events.dart';
import 'package:sprit/common/value/router.dart';
import 'package:sprit/popups/read/record_alert.dart';
import 'package:sprit/providers/user_info.dart';
import 'package:sprit/screens/read/widgets/reading_controls.dart';
import 'package:sprit/screens/read/widgets/selected_book_by_info.dart';
import 'package:sprit/widgets/book_thumbnail.dart';
import 'package:sprit/screens/read/widgets/reading_action_bar.dart';
import 'package:sprit/widgets/custom_app_bar.dart';
import 'package:sprit/widgets/scroll_edge_layout.dart';
import 'package:sprit/widgets/custom_button.dart';
import 'package:sprit/widgets/ios/native_components.dart';
import 'package:sprit/widgets/ios/native_control.dart';
import 'package:sprit/widgets/ios/native_input.dart';
import 'package:sprit/widgets/remove_glow.dart';
import 'package:sprit/widgets/toggle_button.dart';

class AddRecordScreen extends StatefulWidget {
  final String bookUuid;
  const AddRecordScreen({super.key, required this.bookUuid});

  @override
  State<AddRecordScreen> createState() => _AddRecordScreenState();
}

class _AddRecordScreenState extends State<AddRecordScreen> {
  bool isBookInfoLoading = true;
  bool isBookSelected = false;
  BookInfo? bookInfo;

  Future<void> selectBook(String bookUuid) async {
    setState(() {
      isBookInfoLoading = true;
    });
    BookInfo result = await BookInfoService.getBookInfoByUuid(bookUuid);
    if (!mounted) return;
    setState(() {
      bookInfo = result;
      isBookSelected = true;
      isBookInfoLoading = false;
    });
  }

  String state = 'READING';
  String goalType = 'TIME';

  List<BookInfo> bookInfoList = [];

  DateTime selectedDate = DateTime.now();
  TimeOfDay selectedTime = TimeOfDay.now();
  bool isDateSelected = false;
  bool isTimeSelected = false;

  String _formattedStartTime(TimeOfDay time) {
    final pm = usesUIKit ? time.period == DayPeriod.pm : time.hour > 13;
    final hour = usesUIKit && time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    return "${pm ? '오후' : '오전'} $hour시 ${time.minute}분";
  }

  int startPage = 0;
  int endPage = 0;

  int readTime = 0;

  Widget _durationLabel() {
    final separator = usesUIKit ? ' ' : '\n';
    final label = Text(
      readTime >= 60
          ? '${readTime ~/ 60}시간$separator${readTime % 60}분'
          : '$readTime분',
      style: TextStyles.readRecordTimeStyle,
      textAlign: TextAlign.center,
    );
    return usesUIKit ? FittedBox(fit: BoxFit.scaleDown, child: label) : label;
  }

  Widget _durationControls(BuildContext context) {
    Widget increment(int minutes, double width) => CustomButton(
          role: ButtonRole.secondary,
          width: width,
          height: usesUIKit ? 44 : 40,
          color: ColorSet.superLightGrey,
          borderColor: ColorSet.superLightGrey,
          onPressed: () {
            HapticFeedback.lightImpact();
            setState(() => readTime += minutes);
          },
          child: Text(minutes == 60 ? '+ 1시간' : '+ $minutes분',
              style: TextStyles.readRecordButtonLabelStyle),
        );

    if (usesUIKit) {
      return Column(
        children: [
          Row(
            children: [
              Text('독서 시간',
                  style: TextStyles.readRecordEndingTextButtonStyle
                      .copyWith(fontSize: 14)),
              const SizedBox(width: 12),
              Expanded(
                  child: Align(
                      alignment: Alignment.centerLeft,
                      child: _durationLabel())),
              const SizedBox(width: 8),
              NativeButton(
                title: '초기화',
                label: '독서 시간 초기화',
                symbol: 'arrow.counterclockwise',
                color: ColorSet.surfaceControl,
                foregroundColor: ColorSet.textBody,
                compact: true,
                radius: 15,
                fontSize: 12,
                width: 72,
                onPressed: _resetTime,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(children: [
            for (final minutes in const [5, 15, 30, 60]) ...[
              if (minutes != 5) const SizedBox(width: 6),
              Expanded(child: increment(minutes, double.infinity)),
            ],
          ]),
        ],
      );
    }

    final width = Scaler.width(0.5, context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        SizedBox(
          width: Scaler.width(0.3, context),
          child: Column(children: [
            Text('독서 시간', style: TextStyles.readRecordEndingTextButtonStyle),
            const SizedBox(height: 5),
            _durationLabel(),
          ]),
        ),
        SizedBox(
          width: width,
          child: Column(children: [
            for (final pair in const [
              [5, 15],
              [30, 60]
            ]) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (final minutes in pair)
                    increment(minutes, width * 0.5 - 2.5),
                ],
              ),
              const SizedBox(height: 5),
            ],
            CustomButton(
              role: ButtonRole.secondary,
              onPressed: _resetTime,
              width: width,
              height: 40,
              color: ColorSet.superLightGrey,
              borderColor: ColorSet.superLightGrey,
              child: Text('초기화', style: TextStyles.readRecordButtonLabelStyle),
            ),
          ]),
        ),
      ],
    );
  }

  void _resetTime() {
    HapticFeedback.lightImpact();
    setState(() => readTime = 0);
  }

  bool _submitting = false;

  Future<void> _loadBooks(String filter) async {
    setState(() {
      state = filter;
      isBookInfoLoading = true;
    });
    final books = await BookLibraryService.getBookLibrary(filter);
    if (!mounted || state != filter) return;
    setState(() {
      bookInfoList = books;
      isBookInfoLoading = false;
    });
  }

  Widget _inlineSubmitButton() => CustomButton(
        onPressed: _submit,
        width: Scaler.width(1, context),
        height: 45,
        child: const Text('독서 기록 추가', style: TextStyles.loginButtonStyle),
      );

  void _alert(String description) {
    showModal(context,
        RecordAlert(title: '기록을 시작할 수 없음', description: description), false);
  }

  Future<void> _submit() async {
    if (_submitting) return;
    AmplitudeService().logEvent(AmplitudeEvent.recordAddButton, properties: {
      'userUuid': context.read<UserInfoState>().userInfo.userUuid,
      'goalType': goalType,
      'startPage': startPage,
    });
    final book = bookInfo;
    final byPage = goalType == 'PAGE';
    if (!isBookSelected || book == null) {
      _alert('독서를 시작하려면\n읽을 책을 선택해야 해요');
      return;
    }
    if (byPage && (startPage == 0 || endPage == 0)) {
      _alert('페이지를 입력해주세요');
      return;
    }
    if (!byPage && readTime == 0) {
      _alert('독서량을 입력해주세요');
      return;
    }
    if (!isDateSelected || !isTimeSelected) {
      _alert('날짜와 시간을 입력해주세요');
      return;
    }
    if (byPage && startPage >= endPage) {
      _alert('페이지를 정확히 입력해주세요');
      return;
    }
    final start = DateTime(selectedDate.year, selectedDate.month,
        selectedDate.day, selectedTime.hour, selectedTime.minute);
    // Preserve the existing page-mode end time and reported duration.
    final pages = endPage - startPage;
    final end = start.add(Duration(minutes: byPage ? pages * 3 : readTime));
    if (end.isAfter(DateTime.now())) {
      _alert('종료 시간이 현재 시간을 넘을 수 없어요');
      return;
    }
    _submitting = true;
    try {
      await RecordService.addRecordAfterRead(book.bookUuid, goalType,
          byPage ? pages * 2 : readTime, startPage, endPage, start, end);
    } catch (_) {
      _submitting = false;
      if (mounted) _alert('기록 추가에 실패했어요');
      return;
    }
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(
        context, RouteName.home, (route) => false);
    showModal(
        context,
        const RecordAlert(
            title: '기록 추가 완료',
            description: '정상적으로 추가되었어요.\n기록 탭에서 독서 기록을 확인하세요.'),
        false);
  }

  @override
  void initState() {
    super.initState();
    _loadBooks(state);
    if (widget.bookUuid != '') {
      selectBook(widget.bookUuid);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: ColorSet.background,
      body: ScrollEdgeLayout(
        header: const CustomAppBar(label: '기록 추가'),
        footer: usesUIKit
            ? ReadingActionBar(title: '독서 기록 추가', onPressed: _submit)
            : null,
        body: (insets) => ScrollConfiguration(
          behavior: RemoveGlow(),
          child: SingleChildScrollView(
            padding: insets,
            child: Column(
              children: [
                const SizedBox(
                  height: 10,
                ),
                SizedBox(
                  width: Scaler.width(0.85, context),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Text(
                        isBookSelected ? '책이 선택되었어요 📘' : '책을 선택해주세요 📕',
                        style: TextStyles.readRecordTitleStyle,
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: usesUIKit ? 5 : 10,
                ),
                !isBookSelected
                    ? Column(
                        children: [
                          ReadingFilters(
                              state: state,
                              manual: true,
                              onChanged: _loadBooks),
                          bookInfoList.isEmpty && !isBookInfoLoading
                              ? Container(
                                  width: Scaler.width(0.85, context),
                                  height: 150,
                                  alignment: Alignment.center,
                                  child: Text(
                                    state == 'READING'
                                        ? '읽는 중인 책이 없어요 🥲'
                                        : '읽을 책목록이 비어있어요 😢',
                                    style: TextStyles.readBookSettingMentStyle
                                        .copyWith(
                                      color: ColorSet.secondary(
                                          ColorSet.semiDarkGrey),
                                    ),
                                  ),
                                )
                              : SizedBox(
                                  width: Scaler.width(1, context),
                                  height: 150,
                                  child: ScrollConfiguration(
                                    behavior: RemoveGlow(),
                                    child: SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      child: ListView.builder(
                                        shrinkWrap: true,
                                        scrollDirection: Axis.horizontal,
                                        physics:
                                            const NeverScrollableScrollPhysics(),
                                        itemCount: bookInfoList.length,
                                        itemBuilder: (context, index) {
                                          return Row(
                                            children: [
                                              (index == 0)
                                                  ? SizedBox(
                                                      width: Scaler.width(
                                                          0.075, context),
                                                    )
                                                  : const SizedBox(
                                                      width: 0,
                                                    ),
                                              InkWell(
                                                onTap: () async {
                                                  setState(() {
                                                    isBookSelected = true;
                                                  });
                                                  await selectBook(
                                                      bookInfoList[index]
                                                          .bookUuid);
                                                },
                                                splashColor: Colors.transparent,
                                                highlightColor:
                                                    Colors.transparent,
                                                child: BookThumbnail(
                                                    imgUrl: bookInfoList[index]
                                                        .thumbnail),
                                              ),
                                              (index == bookInfoList.length - 1)
                                                  ? SizedBox(
                                                      width: Scaler.width(
                                                          0.075, context),
                                                    )
                                                  : const SizedBox(
                                                      width: 10,
                                                    ),
                                            ],
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                ),
                        ],
                      )
                    : SizedBox(
                        width: Scaler.width(0.85, context),
                        child: Stack(
                          alignment: Alignment.topRight,
                          children: [
                            bookInfo != null
                                ? SelectedBookByInfo(
                                    reserveCloseButton: true,
                                    isLoading: isBookInfoLoading,
                                    selectedBookInfo: bookInfo!,
                                  )
                                : Container(),
                            Container(
                              padding: EdgeInsets.all(usesUIKit ? 2 : 8),
                              child: InkWell(
                                onTap: () {
                                  setState(() {
                                    isBookSelected = false;
                                  });
                                },
                                splashColor: Colors.transparent,
                                highlightColor: Colors.transparent,
                                child: SvgPicture.asset(
                                  'assets/images/cancel_icon.svg',
                                  width: 25,
                                ),
                              ).platformButton(symbol: 'xmark', label: '선택 해제'),
                            ),
                          ],
                        ),
                      ),
                SizedBox(
                  height: usesUIKit ? 10 : 23,
                ),
                SizedBox(
                  width: Scaler.width(0.85, context),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Text(
                        '독서 날짜와 시간을 입력하세요 ⏰',
                        style: TextStyles.readRecordTitleStyle,
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: usesUIKit ? 7 : 10,
                ),
                SizedBox(
                  width: Scaler.width(0.85, context),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CustomButton(
                        role: ButtonRole.selection,
                        width: Scaler.width(0.85, context) * 0.5 - 5,
                        height: 40,
                        pickerSymbol: 'calendar',
                        nativeTitle: isDateSelected ? '날짜 변경' : '날짜 선택',
                        color: isDateSelected
                            ? ColorSet.lightGrey
                            : ColorSet.primary.withValues(alpha: 0.8),
                        borderColor: isDateSelected
                            ? ColorSet.lightGrey
                            : ColorSet.primary.withValues(alpha: 0.8),
                        onPressed: () async {
                          DateTime selected = DateTime.now();
                          if (!usesUIKit) {
                            selected = await showAndroidDatePicker(context) ??
                                DateTime.now();
                          } else {
                            final result = await showNativePicker(selectedDate);
                            if (!mounted || result == null) return;
                            selected = result;
                          }
                          setState(() {
                            selectedDate = selected;
                            isDateSelected = true;
                          });
                        },
                        child: const Text(
                          '날짜 선택',
                          style: TextStyles.buttonLabelStyle,
                        ),
                      ),
                      CustomButton(
                        role: ButtonRole.selection,
                        width: Scaler.width(0.85, context) * 0.5 - 5,
                        height: 40,
                        pickerSymbol: 'clock',
                        nativeTitle: isTimeSelected ? '시간 변경' : '시간 선택',
                        color: isTimeSelected
                            ? ColorSet.lightGrey
                            : ColorSet.primary.withValues(alpha: 0.8),
                        borderColor: isTimeSelected
                            ? ColorSet.lightGrey
                            : ColorSet.primary.withValues(alpha: 0.8),
                        onPressed: () async {
                          TimeOfDay selected = TimeOfDay.now();
                          if (!usesUIKit) {
                            selected = await showAndroidTimePicker(context) ??
                                TimeOfDay.now();
                          } else {
                            final result = await showNativePicker(
                              DateTime(2000, 1, 1, selectedTime.hour,
                                  selectedTime.minute),
                              time: true,
                            );
                            if (!mounted || result == null) return;
                            selected = TimeOfDay.fromDateTime(result);
                          }
                          setState(() {
                            selectedTime = selected;
                            isTimeSelected = true;
                          });
                        },
                        child: const Text(
                          '시간 선택',
                          style: TextStyles.buttonLabelStyle,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: usesUIKit ? 7 : 10,
                ),
                SizedBox(
                  width: Scaler.width(0.85, context),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            '독서 날짜',
                            style: TextStyles.readRecordSubTitleStyle,
                          ),
                          const SizedBox(
                            width: 10,
                          ),
                          Text(
                            isDateSelected
                                ? '${selectedDate.year}년  ${selectedDate.month}월  ${selectedDate.day}일'
                                : '-',
                            style: TextStyles.readRecordDateStyle,
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 5,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            '시작 시간',
                            style: TextStyles.readRecordSubTitleStyle,
                          ),
                          const SizedBox(
                            width: 10,
                          ),
                          Text(
                            isTimeSelected
                                ? _formattedStartTime(selectedTime)
                                : '-',
                            style: TextStyles.readRecordDateStyle,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: usesUIKit ? 14 : 23,
                ),
                SizedBox(
                  width: Scaler.width(0.85, context),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Text(
                        '독서량을 입력하세요 🌟',
                        style: TextStyles.readRecordTitleStyle,
                      ),
                    ],
                  ),
                ),
                const SizedBox(
                  height: 5,
                ),
                CustomToggleButton(
                  width: Scaler.width(0.85, context),
                  height: 40,
                  padding: 3,
                  radius: 8,
                  onLeftTap: () {
                    AmplitudeService().logEvent(
                      AmplitudeEvent.recordGoalType,
                      properties: {
                        'userUuid':
                            context.read<UserInfoState>().userInfo.userUuid,
                        'goalType': 'TIME',
                      },
                    );
                    setState(() {
                      goalType = 'TIME';
                      if (usesUIKit) {
                        startPage = 0;
                        endPage = 0;
                      }
                    });
                  },
                  onRightTap: () {
                    AmplitudeService().logEvent(
                      AmplitudeEvent.recordGoalType,
                      properties: {
                        'userUuid':
                            context.read<UserInfoState>().userInfo.userUuid,
                        'goalType': 'PAGE',
                      },
                    );
                    setState(() {
                      goalType = 'PAGE';
                    });
                  },
                  leftText: const Text(
                    '시간 기준',
                    style: TextStyles.toggleButtonLabelStyle,
                  ),
                  rightText: const Text(
                    '페이지 수 기준',
                    style: TextStyles.toggleButtonLabelStyle,
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),
                if (usesUIKit && goalType == 'PAGE')
                  Container(
                      width: Scaler.width(.85, context),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                          color: ColorSet.surfaceCard,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: const [
                            BoxShadow(color: Color(0x0D000000), blurRadius: 4)
                          ]),
                      child: ReadingPageFields(
                          first: ReadingPageField.start,
                          second: ReadingPageField.end,
                          onFirst: (v) => setState(() => startPage = v),
                          onSecond: (v) => setState(() => endPage = v)))
                else
                  goalType == 'PAGE'
                      ? Container(
                          width: Scaler.width(0.85, context),
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            color: ColorSet.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                spreadRadius: 0,
                                blurRadius: 4,
                                offset: const Offset(0, 0),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  SizedBox(
                                    width: Scaler.width(0.3, context),
                                    height: usesUIKit ? 44 : 40,
                                    child: TextField(
                                      autofocus: true,
                                      textAlign: TextAlign.center,
                                      keyboardType: TextInputType.number,
                                      inputFormatters: [
                                        FilteringTextInputFormatter.allow(
                                          RegExp('[0-9]'),
                                        ),
                                      ],
                                      style: TextStyles.textFieldStyle.copyWith(
                                        fontSize: 16,
                                      ),
                                      onChanged: (value) => setState(() {
                                        startPage = int.tryParse(value) ?? 0;
                                      }),
                                      decoration: InputDecoration(
                                        hintText: '시작 페이지',
                                        hintStyle:
                                            TextStyles.textFieldStyle.copyWith(
                                          color:
                                              ColorSet.secondary(ColorSet.grey),
                                        ),
                                        focusedBorder: const OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: ColorSet.primary,
                                            width: 2.0,
                                          ),
                                          borderRadius: BorderRadius.all(
                                            Radius.circular(8),
                                          ),
                                        ),
                                        contentPadding: const EdgeInsets.all(5),
                                        filled: true,
                                        fillColor: Colors.white,
                                        enabledBorder: const OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: ColorSet.border,
                                            width: 1.0,
                                          ),
                                          borderRadius: BorderRadius.all(
                                            Radius.circular(8),
                                          ),
                                        ),
                                      ),
                                    ).platformInput(),
                                  ),
                                  Text(
                                    '부터',
                                    style: TextStyles.readBookSettingMentStyle
                                        .copyWith(
                                      color: ColorSet.secondary(
                                          ColorSet.semiDarkGrey),
                                    ),
                                  ),
                                  SizedBox(
                                    width: Scaler.width(0.3, context),
                                    height: usesUIKit ? 44 : 40,
                                    child: TextField(
                                      textAlign: TextAlign.center,
                                      keyboardType: TextInputType.number,
                                      inputFormatters: [
                                        FilteringTextInputFormatter.allow(
                                          RegExp('[0-9]'),
                                        ),
                                      ],
                                      style: TextStyles.textFieldStyle.copyWith(
                                        fontSize: 16,
                                      ),
                                      onChanged: (value) => setState(() {
                                        endPage = int.tryParse(value) ?? 0;
                                      }),
                                      decoration: InputDecoration(
                                        hintText: '끝 페이지',
                                        hintStyle:
                                            TextStyles.textFieldStyle.copyWith(
                                          color:
                                              ColorSet.secondary(ColorSet.grey),
                                        ),
                                        focusedBorder: const OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: ColorSet.primary,
                                            width: 2.0,
                                          ),
                                          borderRadius: BorderRadius.all(
                                            Radius.circular(8),
                                          ),
                                        ),
                                        contentPadding: const EdgeInsets.all(5),
                                        filled: true,
                                        fillColor: Colors.white,
                                        enabledBorder: const OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: ColorSet.border,
                                            width: 1.0,
                                          ),
                                          borderRadius: BorderRadius.all(
                                            Radius.circular(8),
                                          ),
                                        ),
                                      ),
                                    ).platformInput(),
                                  ),
                                  Text(
                                    '까지',
                                    style: TextStyles.readBookSettingMentStyle
                                        .copyWith(
                                      color: ColorSet.secondary(
                                          ColorSet.semiDarkGrey),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(
                                height: 10,
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SvgPicture.asset(
                                    'assets/images/information_grey_icon.svg',
                                    width: 12,
                                  ),
                                  const SizedBox(
                                    width: 5,
                                  ),
                                  Text(
                                    '시작 페이지와 끝 페이지를 입력해주세요',
                                    style:
                                        TextStyles.readBookSettingWarningStyle,
                                  ),
                                ],
                              ),
                              if (!usesUIKit) ...[
                                const SizedBox(height: 12),
                                _inlineSubmitButton(),
                              ],
                            ],
                          ),
                        )
                      : Container(
                          width: Scaler.width(0.85, context),
                          padding: usesUIKit
                              ? const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 12)
                              : const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            color: ColorSet.white,
                            borderRadius:
                                BorderRadius.circular(usesUIKit ? 14 : 12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                spreadRadius: 0,
                                blurRadius: 4,
                                offset: const Offset(0, 0),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              _durationControls(context),
                              SizedBox(
                                height: usesUIKit ? 6 : 10,
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SvgPicture.asset(
                                    'assets/images/information_grey_icon.svg',
                                    width: 12,
                                  ),
                                  const SizedBox(
                                    width: 5,
                                  ),
                                  Text(
                                    '버튼을 눌러 독서 시간을 입력해주세요',
                                    style:
                                        TextStyles.readBookSettingWarningStyle,
                                  ),
                                ],
                              ),
                              if (!usesUIKit) ...[
                                const SizedBox(height: 12),
                                _inlineSubmitButton(),
                              ],
                            ],
                          ),
                        ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Future<DateTime?> showAndroidDatePicker(BuildContext context) async {
  return showDatePicker(
    context: context,
    initialDate: DateTime.now(),
    firstDate: DateTime(2000),
    lastDate: DateTime.now(),
    helpText: '날짜 선택',
    cancelText: '취소',
    confirmText: '확인',
    builder: (BuildContext context, Widget? widget) => Theme(
      data: ThemeData(
        colorScheme: const ColorScheme.light(primary: ColorSet.primary),
        datePickerTheme: const DatePickerThemeData(
          backgroundColor: Colors.white,
          dividerColor: ColorSet.primaryLight,
          headerBackgroundColor: ColorSet.primaryLight,
          headerForegroundColor: Colors.white,
        ),
      ),
      child: widget!,
    ),
  );
}

Future<TimeOfDay?> showAndroidTimePicker(BuildContext context) async {
  return showTimePicker(
    context: context,
    initialTime: TimeOfDay.now(),
    helpText: '시간 선택',
    cancelText: '취소',
    confirmText: '확인',
    builder: (BuildContext context, Widget? widget) => Theme(
      data: ThemeData(
        colorScheme: const ColorScheme.light(primary: ColorSet.primary),
        timePickerTheme: const TimePickerThemeData(
          backgroundColor: Colors.white,
          dialBackgroundColor: ColorSet.primaryLight,
          hourMinuteColor: ColorSet.primaryLight,
          hourMinuteTextColor: Colors.white,
        ),
      ),
      child: widget!,
    ),
  );
}
