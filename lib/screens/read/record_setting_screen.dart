import 'package:dropdown_button2/dropdown_button2.dart';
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
import 'package:sprit/providers/selected_book.dart';
import 'package:sprit/providers/selected_record.dart';
import 'package:sprit/providers/user_info.dart';
import 'package:sprit/screens/read/widgets/reading_controls.dart';
import 'package:sprit/screens/read/widgets/selected_book.dart';
import 'package:sprit/widgets/book_thumbnail.dart';
import 'package:sprit/widgets/custom_app_bar.dart';
import 'package:sprit/widgets/custom_button.dart';
import 'package:sprit/widgets/ios/native_components.dart';
import 'package:sprit/widgets/ios/native_control.dart';
import 'package:sprit/widgets/loader.dart';
import 'package:sprit/screens/read/widgets/reading_action_bar.dart';
import 'package:sprit/widgets/scroll_edge_layout.dart';
import 'package:sprit/widgets/remove_glow.dart';
import 'package:sprit/widgets/toggle_button.dart';

Future<String> setRecord(
  String bookUuid,
  String goalType,
  int goalScale,
  int startPage,
) async {
  return await RecordService.setNewRecord(
    bookUuid,
    goalType,
    goalScale,
    startPage,
  );
}

Future<RecordInfo> getRecordInfoByUuid(String recordUuid) async {
  try {
    return await RecordService.getRecordByRecordUuid(recordUuid);
  } catch (e) {
    return const RecordInfo(
      recordUuid: '',
      bookUuid: '',
      userUuid: '',
      goalType: '',
      goalScale: 0,
      pageStart: 0,
      pageEnd: 0,
      totalTime: 0,
      start: '',
      end: null,
      goalAchieved: false,
      createdAt: '',
    );
  }
}

Future<BookInfo> getBookInfoByUuid(
  BuildContext context,
  String uuid,
) async {
  return await BookInfoService.getBookInfoByUuid(uuid);
}

Future<List<BookInfo>> getBookList(BuildContext context, String state) async {
  try {
    return await BookLibraryService.getBookLibrary(state);
  } catch (e) {
    return [];
  }
}

Future<bool> updateBookLibrary(
  String bookUuid,
  String state,
) async {
  try {
    try {
      final BookLibraryInfo bookLibraryInfo =
          await BookLibraryService.findBookLibrary(bookUuid);
      if (bookLibraryInfo.libraryRegisterUuid != '') {
        await BookLibraryService.updateBookLibrary(bookUuid, state);
      } else {
        await BookLibraryService.setBookLibrary(bookUuid, state);
      }
    } catch (e) {
      return await BookLibraryService.setBookLibrary(bookUuid, state);
    }
    return true;
  } catch (e) {
    rethrow;
  }
}

Future<int> getLastPage(
  String bookUuid,
  bool isBeforeRecord,
) async {
  try {
    return await RecordService.getLastPage(bookUuid, isBeforeRecord);
  } catch (e) {
    return 0;
  }
}

class RecordSettingScreen extends StatefulWidget {
  final String bookUuid;
  const RecordSettingScreen({super.key, required this.bookUuid});

  @override
  State<RecordSettingScreen> createState() => _RecordSettingScreenState();
}

class _RecordSettingScreenState extends State<RecordSettingScreen> {
  bool isBookInfoLoading = true;
  bool startingRecord = false;

  String state = 'READING';
  String goalType = 'TIME';
  int goalTime = 0;
  int goalPage = 0;
  int startPage = 0;

  bool isBookSelected = false;

  List<BookInfo> bookInfoList = [];

  int lastPage = 0;

  String? _selectedUuid;
  @override
  void initState() {
    super.initState();
    _loadBooks(state);
    if (widget.bookUuid.isNotEmpty) _selectBook(widget.bookUuid);
  }

  Future<void> _loadBooks(String filter) async {
    setState(() {
      state = filter;
      isBookInfoLoading = true;
    });
    final books = await getBookList(context, filter);
    if (!mounted || state != filter) return;
    setState(() {
      bookInfoList = books;
      isBookInfoLoading = false;
    });
  }

  Future<void> _selectBook(String uuid, [BookInfo? book]) async {
    _selectedUuid = uuid;
    try {
      final info = book ?? await getBookInfoByUuid(context, uuid);
      if (!mounted || _selectedUuid != uuid) return;
      context.read<SelectedBookInfoState>().updateSelectedBookUuid(info);
      setState(() {
        isBookSelected = true;
        lastPage = 0;
      });
    } catch (_) {
      if (mounted && _selectedUuid == uuid) {
        _alert('책 정보를 불러오지 못했어요. 다시 선택해주세요.');
      }
      return;
    }
    final page = await getLastPage(uuid, true);
    if (mounted && _selectedUuid == uuid) setState(() => lastPage = page);
  }

  void _alert(String description) {
    showModal(context,
        RecordAlert(title: '기록을 시작할 수 없음', description: description), false);
  }

  Future<void> _start() async {
    if (startingRecord) return;
    final byPage = goalType == 'PAGE';
    final target = byPage ? goalPage : goalTime;
    AmplitudeService().logEvent(AmplitudeEvent.recordStartButton, properties: {
      'userUuid': context.read<UserInfoState>().userInfo.userUuid,
      'goalType': goalType,
      if (byPage) ...{'goalPage': goalPage, 'startPage': startPage} else
        'goalTime': goalTime,
    });
    if (!isBookSelected) return _alert('독서를 시작하려면\n읽을 책을 선택해야 해요');
    if (target == 0) return _alert('독서를 시작하려면\n목표 독서량을 입력해야 해요');
    if (byPage && startPage == 0) return _alert('시작 페이지를 입력해주세요');
    if (byPage && goalPage > 500) {
      return _alert('독서 기록은 한 번에\n최대 500페이지까지만 가능해요');
    }
    final uuid =
        context.read<SelectedBookInfoState>().getSelectedBookInfo.bookUuid;
    setState(() => startingRecord = true);
    try {
      final id =
          await setRecord(uuid, goalType, target, byPage ? startPage : 0);
      if (!mounted) return;
      if (id.isEmpty) return _alert('다시 시도해주세요');
      final record = await getRecordInfoByUuid(id);
      if (!mounted) return;
      if (record.recordUuid.isEmpty) return _alert('기록을 불러오지 못했어요');
      context.read<SelectedRecordInfoState>().updateSelectedRecord(record);
      Navigator.pushNamed(context, RouteName.readTimer);
      updateBookLibrary(uuid, 'READING');
    } catch (_) {
      if (mounted) _alert('다시 시도해주세요');
    } finally {
      if (mounted) setState(() => startingRecord = false);
    }
  }

  Widget _goalCard() {
    final pages = goalType == 'PAGE';
    return Container(
      width: Scaler.width(.85, context),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
          color: ColorSet.surfaceCard,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(color: Color(0x0D000000), blurRadius: 4)
          ]),
      child: Column(children: [
        if (pages)
          ReadingPageFields(
              first: ReadingPageField.goal,
              second: ReadingPageField.start,
              onFirst: (v) => setState(() => goalPage = v),
              onSecond: (v) => setState(() => startPage = v))
        else
          ReadingGoalRow(
            label: '목표 시간',
            control: NativeMenu<int>(
                hint: '목표 시간 선택',
                value: goalTime,
                outlined: true,
                items: const {
                  10: '10분',
                  30: '30분',
                  60: '1시간',
                  90: '1시간 30분',
                  120: '2시간',
                  150: '2시간 30분'
                },
                onChanged: (value) => setState(() => goalTime = value)),
          ),
        if (pages && startPage > 0 && startPage < lastPage)
          Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text('저번에 $lastPage쪽까지 읽지 않으셨나요?',
                  style: TextStyles.endReadingPageValidationStyle)),
        const SizedBox(height: 10),
        Text('독서가 끝나면 타이머를 멈춰주세요.',
            style: TextStyles.readBookSettingWarningStyle
                .copyWith(fontSize: 13, color: ColorSet.textSecondary)),
      ]),
    );
  }

  Widget _inlineStart() => CustomButton(
      onPressed: _start,
      width: Scaler.width(1, context),
      height: 45,
      child: const Text('독서 시작', style: TextStyles.loginButtonStyle));
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: ColorSet.background,
      body: ScrollEdgeLayout(
        header: const CustomAppBar(label: '독서 기록'),
        footer: usesUIKit
            ? ReadingActionBar(title: '독서 시작', onPressed: _start)
            : null,
        overlay: startingRecord ? const Loader(loadingTxt: '기록 준비중...') : null,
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
                        isBookSelected ? '읽을 책이 정해졌어요 📘' : '읽을 책을 선택해주세요 📕',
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
                          ReadingFilters(state: state, onChanged: _loadBooks),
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
                                                onTap: () => _selectBook(
                                                    bookInfoList[index]
                                                        .bookUuid,
                                                    bookInfoList[index]),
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
                            const SelectedBook(
                              reserveCloseButton: true,
                              isLoading: false,
                            ),
                            Container(
                              padding: EdgeInsets.all(usesUIKit ? 2 : 8),
                              child: InkWell(
                                onTap: () {
                                  setState(() {
                                    isBookSelected = false;
                                    _selectedUuid = null;
                                    lastPage = 0;
                                    context
                                        .read<SelectedBookInfoState>()
                                        .removeSelectedBookUuid();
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
                const SizedBox(
                  height: 23,
                ),
                SizedBox(
                  width: Scaler.width(0.85, context),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Text(
                        '목표 독서량을 설정해주세요 🌟',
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
                      goalPage = 0;
                      goalTime = 0;
                      startPage = 0;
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
                      goalPage = 0;
                      goalTime = 0;
                      startPage = 0;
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
                if (usesUIKit)
                  _goalCard()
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
                                    width: Scaler.width(0.8, context) - 16 * 9,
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
                                        fontSize: 18,
                                      ),
                                      onChanged: (value) => setState(() {
                                        if (value == '') {
                                          goalPage = 0;
                                          return;
                                        }
                                        goalPage = int.parse(value);
                                      }),
                                      decoration: InputDecoration(
                                        hintText: '페이지 수 입력',
                                        hintStyle:
                                            TextStyles.textFieldStyle.copyWith(
                                          color:
                                              ColorSet.secondary(ColorSet.grey),
                                          fontSize: 16,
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
                                        contentPadding:
                                            const EdgeInsets.all(10),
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
                                    ),
                                  ),
                                  const Text(
                                    '페이지 만큼 읽을게요',
                                    style: TextStyles.readBookSettingMentStyle,
                                  ),
                                ],
                              ),
                              const SizedBox(
                                height: 15,
                              ),
                              Text(
                                '몇 쪽부터 읽기 시작하는지 알려주세요',
                                style: TextStyles.readBookSettingMentStyle
                                    .copyWith(
                                  color:
                                      ColorSet.secondary(ColorSet.semiDarkGrey),
                                ),
                              ),
                              const SizedBox(
                                height: 5,
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    width: 130,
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
                                        if (value == '') {
                                          startPage = 0;
                                          return;
                                        }
                                        startPage = int.parse(value);
                                      }),
                                      decoration: InputDecoration(
                                        hintText: '시작 페이지 번호',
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
                                    ),
                                  ),
                                  const SizedBox(
                                    width: 5,
                                  ),
                                  Text(
                                    '쪽',
                                    style: TextStyles.readBookSettingMentStyle
                                        .copyWith(
                                      color: ColorSet.secondary(
                                          ColorSet.semiDarkGrey),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(
                                height: 6,
                              ),
                              (lastPage != 0 &&
                                      lastPage > startPage &&
                                      startPage != 0)
                                  ? Text(
                                      '저번에 $lastPage쪽까지 읽지 않으셨나요?',
                                      style: TextStyles
                                          .endReadingPageValidationStyle,
                                    )
                                  : Container(),
                              const SizedBox(
                                height: 6,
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
                                    '독서가 끝나면 독서 타이머를 멈추는 것을 잊지 마세요',
                                    style:
                                        TextStyles.readBookSettingWarningStyle,
                                  ),
                                ],
                              ),
                              const SizedBox(
                                height: 12,
                              ),
                              _inlineStart(),
                            ],
                          ),
                        )
                      : Container(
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
                                    width:
                                        Scaler.width(0.8, context) - 16 * 6.5,
                                    child: DropdownButtonFormField2(
                                      isExpanded: true,
                                      decoration: const InputDecoration(
                                        contentPadding:
                                            EdgeInsetsDirectional.symmetric(
                                          vertical: 5,
                                          horizontal: 10,
                                        ),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.all(
                                            Radius.circular(8),
                                          ),
                                          borderSide: BorderSide(
                                            color: ColorSet.border,
                                            width: 1.0,
                                          ),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.all(
                                            Radius.circular(8),
                                          ),
                                          borderSide: BorderSide(
                                            color: ColorSet.border,
                                            width: 1.0,
                                          ),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.all(
                                            Radius.circular(8),
                                          ),
                                          borderSide: BorderSide(
                                            color: ColorSet.primary,
                                            width: 2.0,
                                          ),
                                        ),
                                      ),
                                      hint: Text(
                                        '목표 시간 선택',
                                        style:
                                            TextStyles.textFieldStyle.copyWith(
                                          color:
                                              ColorSet.secondary(ColorSet.grey),
                                          fontSize: 16,
                                        ),
                                      ),
                                      items: [
                                        DropdownMenuItem(
                                          value: 10,
                                          child: Text(
                                            '10분',
                                            style: TextStyles.textFieldStyle
                                                .copyWith(
                                              color: ColorSet.darkGrey,
                                              fontSize: 16,
                                            ),
                                          ),
                                        ),
                                        DropdownMenuItem(
                                          value: 30,
                                          child: Text(
                                            '30분',
                                            style: TextStyles.textFieldStyle
                                                .copyWith(
                                              color: ColorSet.darkGrey,
                                              fontSize: 16,
                                            ),
                                          ),
                                        ),
                                        DropdownMenuItem(
                                          value: 60,
                                          child: Text(
                                            '1시간',
                                            style: TextStyles.textFieldStyle
                                                .copyWith(
                                              color: ColorSet.darkGrey,
                                              fontSize: 16,
                                            ),
                                          ),
                                        ),
                                        DropdownMenuItem(
                                          value: 90,
                                          child: Text(
                                            '1시간 30분',
                                            style: TextStyles.textFieldStyle
                                                .copyWith(
                                              color: ColorSet.darkGrey,
                                              fontSize: 16,
                                            ),
                                          ),
                                        ),
                                        DropdownMenuItem(
                                          value: 120,
                                          child: Text(
                                            '2시간',
                                            style: TextStyles.textFieldStyle
                                                .copyWith(
                                              color: ColorSet.darkGrey,
                                              fontSize: 16,
                                            ),
                                          ),
                                        ),
                                        DropdownMenuItem(
                                          value: 150,
                                          child: Text(
                                            '2시간 30분',
                                            style: TextStyles.textFieldStyle
                                                .copyWith(
                                              color: ColorSet.darkGrey,
                                              fontSize: 16,
                                            ),
                                          ),
                                        ),
                                      ],
                                      validator: (value) {
                                        if (value == null) {
                                          return '이유를 선택해주세요';
                                        }
                                        return null;
                                      },
                                      onChanged: (value) {
                                        setState(() {
                                          goalTime = value as int;
                                        });
                                      },
                                      buttonStyleData: ButtonStyleData(
                                        padding:
                                            const EdgeInsets.only(right: 8),
                                        overlayColor: WidgetStateProperty
                                            .resolveWith<Color?>(
                                          (Set<WidgetState> states) {
                                            if (states.contains(
                                                WidgetState.pressed)) {
                                              return Colors.transparent;
                                            }
                                            return Colors.transparent;
                                          },
                                        ),
                                      ),
                                      iconStyleData: const IconStyleData(
                                        icon: Icon(
                                          Icons.arrow_drop_down,
                                          color: ColorSet.grey,
                                        ),
                                        iconSize: 24,
                                      ),
                                      dropdownStyleData: DropdownStyleData(
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                      ),
                                      menuItemStyleData: MenuItemStyleData(
                                        overlayColor: WidgetStateProperty
                                            .resolveWith<Color?>(
                                          (Set<WidgetState> states) {
                                            if (states.contains(
                                                WidgetState.pressed)) {
                                              return Colors.transparent;
                                            }
                                            return Colors.transparent;
                                          },
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const Text(
                                    '동안 읽을게요',
                                    style: TextStyles.readBookSettingMentStyle,
                                  ),
                                ],
                              ),
                              const SizedBox(
                                height: 12,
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
                                    '독서가 끝나면 독서 타이머를 멈추는 것을 잊지 마세요',
                                    style:
                                        TextStyles.readBookSettingWarningStyle,
                                  ),
                                ],
                              ),
                              const SizedBox(
                                height: 12,
                              ),
                              _inlineStart(),
                            ],
                          ),
                        ),
                const SizedBox(
                  height: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
