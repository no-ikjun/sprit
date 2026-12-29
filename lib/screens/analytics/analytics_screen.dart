import 'package:flutter/material.dart';
import 'package:sprit/common/util/platform.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter_swipe_detector/flutter_swipe_detector.dart';
import 'package:provider/provider.dart';
import 'package:scaler/scaler.dart';
import 'package:sprit/widgets/tab_scroll_layout.dart';
import 'package:sprit/amplitude_service.dart';
import 'package:sprit/apis/services/record.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/common/util/functions.dart';
import 'package:sprit/common/value/amplitude_events.dart';
import 'package:sprit/providers/analytics_index.dart';
import 'package:sprit/providers/user_info.dart';
import 'package:sprit/screens/analytics/widgets/graph_book_record.dart';
import 'package:sprit/screens/analytics/widgets/graph_slider.dart';
import 'package:sprit/screens/analytics/widgets/grass_widget.dart';
import 'package:sprit/widgets/toggle_button.dart';
import 'package:sprit/widgets/ios/native_components.dart';
import 'package:sprit/widgets/ios/window_layout.dart';

Future<List<List<BookRecordHistory>>> _getBookRecordHistory(
  int backWeek,
  int weekday,
) async {
  try {
    return await RecordService.getWeeklyRecord(backWeek, weekday);
  } catch (e) {
    return [];
  }
}

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  final ScrollController _scrollController = ScrollController();

  String toggleValue = 'week';

  // 하루 단위 독서 기록(리스트)이 담긴 리스트
  List<List<BookRecordHistory>> bookRecordHistory = [];
  // 하루 단위 독서 기록의 총 시간 (최대 7일)
  List<int> dailyTotalTimes = [];

  // backWeek가 0이면 이번주, 1이면 지난주, 2이면 그 전주 ...
  int backWeek = 0;

  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // The chart starts on Sunday, while DateTime.weekday starts on Monday.
  void _selectToday(int days) {
    final today = DateTime.now().weekday % 7;
    context.read<AnalyticsIndex>().updateIndex(today < days ? today : 0);
  }

  int _request = 0;

  Future<void> _loadData({int? week}) async {
    final requestedWeek = week ?? backWeek;
    final request = ++_request;
    if (week == null) setState(() => isLoading = true);
    final data = await _getBookRecordHistory(
        requestedWeek, requestedWeek == 0 ? DateTime.now().weekday : 6);
    if (!mounted || request != _request) return;
    final selection = context.read<AnalyticsIndex>();
    if (usesUIKit &&
        requestedWeek == 0 &&
        (backWeek != 0 || (toggleValue == 'day' && dailyTotalTimes.isEmpty))) {
      _selectToday(data.length);
    } else if (requestedWeek != backWeek || selection.index >= data.length) {
      selection.reset();
    }
    setState(() {
      backWeek = requestedWeek;
      bookRecordHistory = data;
      dailyTotalTimes = data.map((dayRecords) {
        return dayRecords.fold(0, (int sum, record) => sum + record.totalTime);
      }).toList();
      isLoading = false;
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final weekly = toggleValue == 'week';
    final index = context.watch<AnalyticsIndex>().index;
    final day = index < dailyTotalTimes.length ? index : 0;
    final records = weekly
        ? bookRecordHistory.expand((items) => items).toList()
        : (bookRecordHistory.isEmpty
            ? const <BookRecordHistory>[]
            : bookRecordHistory[day]);
    final seconds = weekly
        ? dailyTotalTimes.fold<int>(0, (a, b) => a + b)
        : (dailyTotalTimes.isEmpty ? 0 : dailyTotalTimes[day]);
    return TabScrollLayout(
      controller: _scrollController,
      onRefresh: _loadData,
      child: TabSections(
        leading: [
          const SizedBox(
            height: 15,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: Scaler.width(0.85, context),
                child: const Text(
                  '기록',
                  style: TextStyles.analyticsTitleStyle,
                ),
              ),
            ],
          ),
          const SizedBox(
            height: 25,
          ),
          const GrassWidget(),
        ],
        trailing: [
          const SizedBox(
            height: 30,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: Scaler.width(0.85, context),
                child: const Text(
                  '독서량 추세',
                  style: TextStyles.analyticsSubTitleStyle,
                ),
              ),
            ],
          ),
          const SizedBox(
            height: 10,
          ),
          CustomToggleButton(
            width: Scaler.width(0.85, context),
            height: 40,
            padding: 3,
            radius: 8,
            onLeftTap: () {
              AmplitudeService().logEvent(
                AmplitudeEvent.analyticsToggleValue,
                properties: {
                  'userUuid': context.read<UserInfoState>().userInfo.userUuid,
                  'value': 'week',
                },
              );
              setState(() {
                toggleValue = 'week';
              });
            },
            onRightTap: () {
              if (usesUIKit && backWeek == 0 && toggleValue == 'week') {
                _selectToday(dailyTotalTimes.length);
              }
              AmplitudeService().logEvent(
                AmplitudeEvent.analyticsToggleValue,
                properties: {
                  'userUuid': context.read<UserInfoState>().userInfo.userUuid,
                  'value': 'day',
                },
              );
              setState(() {
                toggleValue = 'day';
              });
            },
            leftText: const Text(
              '일주일',
              style: TextStyles.toggleButtonLabelStyle,
            ),
            rightText: const Text(
              '하루',
              style: TextStyles.toggleButtonLabelStyle,
            ),
          ),
          const SizedBox(
            height: 10,
          ),
          Container(
            width: Scaler.width(0.85, context),
            padding: const EdgeInsets.symmetric(
              vertical: 17,
              horizontal: 15,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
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
            child: isLoading
                ? const SizedBox(
                    height: 90,
                    child: Center(
                      child: PlatformSpinner(radius: 12),
                    ),
                  )
                : bookRecordHistory.isEmpty
                    ? SizedBox(
                        width: Scaler.width(0.85, context) - 30,
                        height: 90,
                      )
                    : Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                    Text(
                                        weekly
                                            ? getWeekFormat(backWeek)
                                            : getSelectedDayFormat(
                                                backWeek, day),
                                        style:
                                            TextStyles.analyticsGraphDateStyle),
                                    FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                            getFormattedTimeWithUnit(seconds),
                                            style: TextStyles
                                                .analyticsGraphTimeStyle)),
                                  ])),
                              const SizedBox(width: 6),
                              Column(
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 6,
                                        height: 6,
                                        decoration: BoxDecoration(
                                          color: usesUIKit
                                              ? ColorSet.chartAchieved
                                              : ColorSet.green,
                                          borderRadius:
                                              BorderRadius.circular(3),
                                        ),
                                      ),
                                      const SizedBox(
                                        width: 4,
                                      ),
                                      const Text(
                                        '목표 달성 성공',
                                        style: TextStyles
                                            .analyticsGraphIndicatorStyle,
                                      ),
                                    ],
                                  ),
                                  Row(
                                    children: [
                                      Container(
                                        width: 6,
                                        height: 6,
                                        decoration: BoxDecoration(
                                          color: usesUIKit
                                              ? ColorSet.chartMissed
                                              : ColorSet.red,
                                          borderRadius:
                                              BorderRadius.circular(3),
                                        ),
                                      ),
                                      const SizedBox(
                                        width: 4,
                                      ),
                                      const Text(
                                        '목표 달성 실패',
                                        style: TextStyles
                                            .analyticsGraphIndicatorStyle,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          SwipeDetector(
                              onSwipeRight: (offset) {
                                HapticFeedback.lightImpact();
                                _loadData(week: backWeek + 1);
                              },
                              onSwipeLeft: (offset) {
                                HapticFeedback.lightImpact();
                                if (backWeek == 0) return;
                                _loadData(week: backWeek - 1);
                              },
                              child: GraphSliderWidget(
                                  dailyTotalTimes: dailyTotalTimes,
                                  bookRecordHistory: bookRecordHistory,
                                  toggleValue: toggleValue)),
                          const SizedBox(height: 12),
                          if (records.isNotEmpty) ...[
                            Align(
                                alignment: Alignment.centerLeft,
                                child: Text('독서 기록',
                                    style: TextStyles
                                        .analyticsGraphRecordMentStyle)),
                            const SizedBox(height: 12),
                            for (final (i, record) in records.indexed)
                              GraphBookRecord(
                                  key: ValueKey((record.bookUuid, i)),
                                  bookUuid: record.bookUuid,
                                  totalTime: record.totalTime,
                                  goalAchieved: record.goalAchieved,
                                  dailyTotalTime: seconds)
                          ] else if (usesUIKit)
                            Text(weekly ? '이 주에는 독서 기록이 없어요' : '이날은 독서 기록이 없어요',
                                style:
                                    TextStyles.analyticsGraphRecordMentStyle),
                        ],
                      ),
          ),
          const SizedBox(
            height: 5,
          ),
          SizedBox(
            width: Scaler.width(0.85, context),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                SvgPicture.asset(
                  'assets/images/information_grey_icon.svg',
                  width: 12,
                ),
                const SizedBox(
                  width: 3,
                ),
                Flexible(
                    child: Text(
                        usesUIKit
                            ? '그래프를 옆으로 밀어 다른 주의 기록을 확인하세요.'
                            : '그래프 옆으로 스와이프하여 지난주/다음주로 이동',
                        style: TextStyles
                            .notificationTimeSettingInformationStyle
                            .copyWith(fontSize: usesUIKit ? 13 : null))),
              ],
            ),
          ),
          const SizedBox(
            height: 30,
          ),
        ],
      ),
    );
  }
}
